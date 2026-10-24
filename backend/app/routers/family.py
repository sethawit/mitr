from datetime import timedelta

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .. import journal, serialize
from ..access import (
    CATEGORIES,
    Viewer,
    current_owner,
    current_viewer,
    grant,
    in_audience,
    may,
    refusal,
    require,
    shares_between,
)
from ..db import get_db
from ..i18n import lang_of
from ..journal import audit
from ..models import (
    Account,
    Area,
    FamilyMember,
    FuneralOrder,
    Person,
    Policy,
    ServiceRequest,
    Task,
    TherapyPlan,
    VaultFile,
    new_id,
    now,
)
from ..notify import notify, notify_circle
from ..schemas import CamelModel
from ..security import INVITE_DAYS, invite_code, require_step_up
from ..serialize import iso
from ..services import CASE_STEPS, _aware, dispute_passing, released, vendors_by_id
from .auth import caring_for

router = APIRouter(prefix="/me", tags=["family"])

# grief: someone in the family asks for support; anyone may send it.
KINDS = {"lawyer", "cleaning", "organize", "passing", "grief", "concierge", "insurance"}
FAMILY_KINDS = {"passing", "grief", "concierge"}


class Invite(CamelModel):
    name: str = Field(min_length=1, max_length=200)
    relation: str = Field(min_length=1, max_length=100)
    role: str = "member"
    permissions: list[str] | None = None


class MemberPatch(CamelModel):
    role: str | None = None
    permissions: list[str] | None = None


class RequestBody(CamelModel):
    kind: str
    note: str | None = Field(default=None, max_length=2000)
    urgent: bool = False


# What an invitation gives when the owner picks nothing; anything more asks
# for the password again.
DEFAULT_PERMISSIONS = ("funeral", "tasks")


def _access(role: str, permissions: list[str] | None) -> set[str]:
    return set(CATEGORIES) if role == "coordinator" else set(permissions or ())


def _check(role: str | None, permissions: list[str] | None) -> None:
    if role is not None and role not in ("coordinator", "member"):
        raise HTTPException(422, "unknown_role")
    if permissions is not None and set(permissions) - set(CATEGORIES):
        raise HTTPException(422, "unknown_permission")


def _one_coordinator(db: Session, patient_id: str, keep: str) -> None:
    """A family has one coordinator; naming a new one makes the old one a member."""
    for m in db.scalars(
        select(FamilyMember).where(
            FamilyMember.patient_id == patient_id,
            FamilyMember.role == "coordinator",
            FamilyMember.id != keep,
        )
    ):
        m.role = "member"
        # A former coordinator keeps only the shares they were given as a member.
        if m.person_id:
            grant(db, patient_id, m.person_id, set(m.permissions or []))


@router.get("/family")
def list_members(viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    """The owner and the coordinator manage the list; family members see who
    else is in it. The owner also sees what each joined member shares back."""
    rows = db.scalars(
        select(FamilyMember)
        .where(FamilyMember.patient_id == viewer.subject_id, FamilyMember.revoked_at.is_(None))
        .order_by(FamilyMember.created_at)
    )
    out = []
    for m in rows:
        data = serialize.member(m, with_code=refusal(viewer, "members") is None)
        if viewer.is_self:
            data["sharesWithMe"] = (
                sorted(shares_between(db, m.person_id, viewer.person_id)) if m.person_id else []
            )
        out.append(data)
    return out


@router.get("/family/protection")
def family_protection(account: Account = Depends(current_owner), db: Session = Depends(get_db)):
    """For everyone who shares with me: their recorded policies, if they
    share them. Absent policies read as "none recorded", never "uninsured"."""
    today = now()
    out = []
    for c in caring_for(db, account):
        shared = "policies" in shares_between(db, c["personId"], account.person_id)
        policies = (
            list(db.scalars(select(Policy).where(Policy.owner_id == c["personId"])))
            if shared
            else []
        )
        renewals = sorted(
            (p for p in policies if p.renews_on and _aware(p.renews_on) >= today),
            key=lambda p: p.renews_on,
        )
        out.append(
            {
                **c,
                "status": "not_shared"
                if not shared
                else "recorded"
                if policies
                else "none_recorded",
                "policyCount": len(policies),
                "lifeCover": sum(p.coverage for p in policies if p.kind == "life"),
                "nextRenewal": {
                    "policyId": renewals[0].id,
                    "name": renewals[0].product or renewals[0].insurer_name,
                    "on": iso(renewals[0].renews_on),
                }
                if renewals
                else None,
            }
        )
    return out


@router.post("/family")
def invite(
    body: Invite,
    viewer: Viewer = Depends(may("invite")),
    reauth: str | None = Header(default=None, alias="X-Reauth"),
    db: Session = Depends(get_db),
):
    """The coordinator may invite family with the default shares; naming a
    coordinator or giving more stays the patient's."""
    _check(body.role, body.permissions)
    if body.role == "coordinator":
        require(viewer, "roles")
    if body.permissions is not None and set(body.permissions) != set(DEFAULT_PERMISSIONS):
        require(viewer, "sharing")
    if _access(body.role, body.permissions) - set(DEFAULT_PERMISSIONS):
        require_step_up(viewer.account, reauth)
    for _ in range(5):
        m = FamilyMember(
            id=new_id("fm"),
            patient_id=viewer.subject_id,
            name=body.name.strip(),
            relation=body.relation.strip(),
            code=invite_code(),
            code_expires_at=now() + timedelta(days=INVITE_DAYS),
            role=body.role,
            permissions=sorted(set(body.permissions))
            if body.permissions is not None
            else list(DEFAULT_PERMISSIONS),
        )
        db.add(m)
        try:
            db.flush()
        except IntegrityError:
            db.rollback()
            continue
        if m.role == "coordinator":
            _one_coordinator(db, viewer.subject_id, m.id)
        journal.log(db, viewer.subject_id, viewer.name, "member_invited", m.name)
        db.commit()
        return serialize.member(m)
    raise HTTPException(500, "could_not_issue_code")


@router.post("/family/{member_id}/code")
def new_invite_code(
    member_id: str, viewer: Viewer = Depends(may("invite")), db: Session = Depends(get_db)
):
    """A fresh code for someone who has not joined yet; the old one stops working."""
    m = _pending(db, viewer.subject_id, member_id)
    for _ in range(5):
        m.code = invite_code()
        m.code_expires_at = now() + timedelta(days=INVITE_DAYS)
        try:
            db.commit()
        except IntegrityError:
            db.rollback()
            m = db.get(FamilyMember, member_id)
            continue
        return serialize.member(m)
    raise HTTPException(500, "could_not_issue_code")


def _pending(db: Session, patient_id: str, member_id: str) -> FamilyMember:
    m = db.get(FamilyMember, member_id)
    if m is None or m.patient_id != patient_id or m.revoked_at is not None:
        raise HTTPException(404, "unknown_member")
    if m.joined:
        raise HTTPException(409, "already_joined")
    return m


@router.delete("/family/{member_id}/invite", status_code=204)
def revoke_invite(
    member_id: str, viewer: Viewer = Depends(may("members")), db: Session = Depends(get_db)
):
    """Withdraws an invitation nobody has used yet. Revoking it again is
    harmless. Someone who already joined is removed another way."""
    m = db.get(FamilyMember, member_id)
    if m is not None and m.patient_id == viewer.subject_id and m.revoked_at is not None:
        return
    m = _pending(db, viewer.subject_id, member_id)
    if m.role == "coordinator":
        require(viewer, "roles")
    m.revoked_at = now()
    m.role = "member"
    journal.log(db, viewer.subject_id, viewer.name, "invite_revoked", m.name)
    audit(db, viewer.account.id, "revoke_invite", m.id)
    db.commit()


@router.patch("/family/{member_id}")
def update_member(
    member_id: str,
    body: MemberPatch,
    viewer: Viewer = Depends(may("sharing")),
    reauth: str | None = Header(default=None, alias="X-Reauth"),
    db: Session = Depends(get_db),
):
    """The patient decides who coordinates and who sees what. Giving more
    asks for the password again; taking away never does."""
    if body.role is not None:
        require(viewer, "roles")
    me = viewer.account
    _check(body.role, body.permissions)
    m = db.get(FamilyMember, member_id)
    if m is None or m.patient_id != me.patient_id or m.revoked_at is not None:
        raise HTTPException(404, "unknown_member")
    after = _access(
        body.role or m.role, m.permissions if body.permissions is None else body.permissions
    )
    if after - _access(m.role, m.permissions):
        require_step_up(me, reauth)
    if body.role is not None:
        m.role = body.role
        if m.role == "coordinator":
            _one_coordinator(db, me.patient_id, m.id)
            journal.log(db, me.patient_id, me.name, "coordinator_named", m.name)
    if body.permissions is not None:
        m.permissions = sorted(set(body.permissions))
    if m.person_id and (body.permissions is not None or body.role is not None):
        cats = set(CATEGORIES) if m.role == "coordinator" else set(m.permissions or [])
        before = shares_between(db, me.patient_id, m.person_id)
        grant(db, me.patient_id, m.person_id, cats)
        if cats - before:
            notify(db, m.person_id, "share_granted", {"owner": me.name}, "/family")
    db.commit()
    return serialize.member(m)


@router.get("/family-view")
def family_view(
    viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """A family member's home: what they may see, the case and their tasks."""
    if viewer.is_self:
        raise HTTPException(403, "family_only")
    pid = viewer.subject_id
    patient = db.get(Person, pid)
    order = db.get(FuneralOrder, pid)
    area = db.get(Area, order.area_id) if order and order.area_id else None
    origin = (area.lat, area.lng) if area else None
    picks = order.picks if order else {}
    vendors = vendors_by_id(db, list(picks.values()))

    def pick(kind: str):
        v = vendors.get(picks.get(kind, ""))
        return serialize.vendor(v, lang, origin) if v else None

    therapy = (
        db.scalars(
            select(TherapyPlan).where(TherapyPlan.patient_id == pid, TherapyPlan.status != "draft")
        )
        if viewer.can("therapy")
        else []
    )
    mine = 0
    if viewer.member:
        me = viewer.member.id
        mine = sum(
            1
            for t in db.scalars(select(Task).where(Task.patient_id == pid, Task.status == "todo"))
            if t.assignee == me or me in (t.helpers or [])
        )
    return {
        "patientName": patient.name,
        "temple": pick("temple"),
        "bodyCare": pick("coffin"),
        "paid": bool(order and order.paid_at),
        "confirmed": bool(order and order.confirmed_at),
        "passingReportedAt": serialize.iso(patient.passing_reported_at),
        "passingStatus": patient.passing_status,
        "caseSteps": [{"key": k, "doneAt": (patient.case_steps or {}).get(k)} for k in CASE_STEPS],
        "therapy": [serialize.therapy_plan(p, lang) for p in therapy],
        "memberId": viewer.member.id if viewer.member else None,
        "role": viewer.member.role if viewer.member else "member",
        "permissions": sorted(viewer.shares),
        "myOpenTasks": mine,
        # Documents chosen for this member, so the app can link to them even
        # without access to every document.
        "openFiles": sum(
            1
            for f in db.scalars(select(VaultFile).where(VaultFile.patient_id == pid))
            if in_audience(viewer, f) and released(patient, f.release)
        ),
    }


@router.post("/service-requests")
def create_request(
    body: RequestBody, viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)
):
    if body.kind not in KINDS:
        raise HTTPException(422, "unknown_kind")
    if not viewer.is_self and body.kind not in FAMILY_KINDS:
        raise HTTPException(403, "family_may_not_send_this")
    r = ServiceRequest(
        id=new_id("req"),
        patient_id=viewer.subject_id,
        kind=body.kind,
        from_name=None if viewer.is_self else viewer.name,
        note=body.note,
        urgent=body.urgent,
    )
    db.add(r)
    if body.kind == "passing":
        # A report only: staff verify it before anything irreversible starts.
        patient = db.get(Person, viewer.subject_id)
        if patient.passing_status == "none":
            patient.passing_status = "reported"
            patient.passing_reported_at = now()
            patient.urgent = patient.urgent or body.urgent
        journal.log(db, viewer.subject_id, viewer.name, "passing_reported", body.note or "")
        notify_circle(db, viewer.subject_id, "passing_reported", {"name": patient.name}, "/family")
        # If they are alive, they are the quickest to say so.
        if not viewer.is_self:
            notify(db, patient.id, "passing_reported_to_you", {}, "/home")
    else:
        journal.log(db, viewer.subject_id, viewer.name, f"request_{body.kind}", body.note or "")
    db.commit()
    return serialize.service_request(r)


@router.get("/passing-report")
def passing_report(account: Account = Depends(current_owner), db: Session = Depends(get_db)):
    p = db.get(Person, account.person_id)
    return {"status": p.passing_status, "reportedAt": iso(p.passing_reported_at)}


@router.post("/passing-report/withdraw")
def withdraw_passing_report(
    account: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    """The person said to have passed away says they have not. Only while staff
    have not verified it: after that, messages and documents are already out."""
    p = db.get(Person, account.person_id)
    if p.passing_status == "none":
        raise HTTPException(409, "nothing_reported")
    if p.passing_status not in ("reported", "under_review"):
        raise HTTPException(409, "already_verified")
    p.passing_status = "none"
    p.passing_reported_at = None
    journal.log(db, p.id, account.name, "passing_report_withdrawn", "")
    audit(db, account.id, "withdraw_passing_report", p.id)
    notify_circle(db, p.id, "passing_withdrawn", {"name": p.name}, "/family")
    db.commit()
    return passing_report(account, db)


class Dispute(CamelModel):
    note: str | None = Field(default=None, max_length=1000)


@router.post("/passing-report/dispute")
def dispute(body: Dispute, viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    """Anyone in the circle, or the person themselves, says a verified passing
    is wrong. Staff decide; until then nothing more is released."""
    if not viewer.is_self and viewer.member is None:
        raise HTTPException(403, "no_access")
    p = db.get(Person, viewer.subject_id)
    dispute_passing(db, p, viewer.name, (body.note or "").strip())
    audit(db, viewer.account.id, "dispute_passing", p.id)
    db.commit()
    return {"status": p.passing_status}
