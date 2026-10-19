from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .. import journal, serialize
from ..access import CATEGORIES, Viewer, current_viewer
from ..db import get_db
from ..i18n import lang_of
from ..models import (
    Account,
    Area,
    FamilyMember,
    FuneralOrder,
    Patient,
    ServiceRequest,
    Task,
    TherapyPlan,
    new_id,
    now,
)
from ..schemas import CamelModel
from ..security import current_patient, invite_code
from ..services import CASE_STEPS, vendors_by_id

router = APIRouter(prefix="/me", tags=["family"])

# grief: someone in the family asks for support; anyone may send it.
KINDS = {"lawyer", "cleaning", "organize", "passing", "grief", "concierge"}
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


@router.get("/family")
def list_members(viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    """The patient manages the list; family members see who else is in it."""
    rows = db.scalars(
        select(FamilyMember)
        .where(FamilyMember.patient_id == viewer.patient_id)
        .order_by(FamilyMember.created_at)
    )
    return [serialize.member(m, with_code=viewer.is_patient) for m in rows]


@router.post("/family")
def invite(body: Invite, me: Account = Depends(current_patient), db: Session = Depends(get_db)):
    _check(body.role, body.permissions)
    for _ in range(5):
        m = FamilyMember(
            id=new_id("fm"),
            patient_id=me.patient_id,
            name=body.name.strip(),
            relation=body.relation.strip(),
            code=invite_code(),
            role=body.role,
            permissions=sorted(set(body.permissions))
            if body.permissions is not None
            else ["funeral", "tasks"],
        )
        db.add(m)
        try:
            db.flush()
        except IntegrityError:
            db.rollback()
            continue
        if m.role == "coordinator":
            _one_coordinator(db, me.patient_id, m.id)
        journal.log(db, me.patient_id, me.name, "member_invited", m.name)
        db.commit()
        return serialize.member(m)
    raise HTTPException(500, "could_not_issue_code")


@router.patch("/family/{member_id}")
def update_member(
    member_id: str,
    body: MemberPatch,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
):
    """The patient decides who coordinates and who sees what."""
    _check(body.role, body.permissions)
    m = db.get(FamilyMember, member_id)
    if m is None or m.patient_id != me.patient_id:
        raise HTTPException(404, "unknown_member")
    if body.role is not None:
        m.role = body.role
        if m.role == "coordinator":
            _one_coordinator(db, me.patient_id, m.id)
            journal.log(db, me.patient_id, me.name, "coordinator_named", m.name)
    if body.permissions is not None:
        m.permissions = sorted(set(body.permissions))
    db.commit()
    return serialize.member(m)


@router.get("/family-view")
def family_view(
    viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """A family member's home: what they may see, the case and their tasks."""
    if viewer.is_patient:
        raise HTTPException(403, "family_only")
    pid = viewer.patient_id
    patient = db.get(Patient, pid)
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
        mine = len(
            list(
                db.scalars(
                    select(Task.id).where(
                        Task.patient_id == pid,
                        Task.assignee == viewer.member.id,
                        Task.status == "todo",
                    )
                )
            )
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
        "permissions": sorted(CATEGORIES)
        if viewer.manages
        else sorted(viewer.member.permissions or []),
        "myOpenTasks": mine,
    }


@router.post("/service-requests")
def create_request(
    body: RequestBody, viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)
):
    if body.kind not in KINDS:
        raise HTTPException(422, "unknown_kind")
    if not viewer.is_patient and body.kind not in FAMILY_KINDS:
        raise HTTPException(403, "family_may_not_send_this")
    r = ServiceRequest(
        id=new_id("req"),
        patient_id=viewer.patient_id,
        kind=body.kind,
        from_name=None if viewer.is_patient else viewer.name,
        note=body.note,
        urgent=body.urgent,
    )
    db.add(r)
    if body.kind == "passing":
        # A report only: staff verify it before anything irreversible starts.
        patient = db.get(Patient, viewer.patient_id)
        if patient.passing_status == "none":
            patient.passing_status = "reported"
            patient.passing_reported_at = now()
            patient.urgent = patient.urgent or body.urgent
        journal.log(db, viewer.patient_id, viewer.name, "passing_reported", body.note or "")
    else:
        journal.log(db, viewer.patient_id, viewer.name, f"request_{body.kind}", body.note or "")
    db.commit()
    return serialize.service_request(r)
