"""The Mitr team's console (`web/`). Every route needs an admin token."""

import asyncio
from datetime import datetime, timedelta
from typing import Any, Literal

from fastapi import APIRouter, Depends, HTTPException, Query, WebSocket, WebSocketDisconnect
from pydantic import EmailStr, Field
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from ..db import SessionLocal, get_db
from ..engine import coordinator
from ..i18n import lang_of
from ..insurers import BY_ID as INSURERS
from ..journal import audit, log
from ..metrics import weekly_help
from ..models import (
    AdminUser,
    AuditEvent,
    ClaimCase,
    Enrollment,
    FamilyMember,
    FuneralOrder,
    Organization,
    PartnerUser,
    Payment,
    Person,
    ServiceRequest,
    ShopMessage,
    Task,
    Therapist,
    TherapyPlan,
    Vendor,
    new_id,
    now,
)
from ..notify import notify_circle
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import admin_token, current_admin, hash_secret, token_subject, verify_secret
from ..serialize import iso
from ..services import (
    CASE_STEPS,
    _aware,
    clear_passing,
    payments_needing_staff,
    resolve_payment,
    reverse_passing,
    review_passing,
    tell_appointment,
    verify_passing,
)

router = APIRouter(prefix="/admin", tags=["admin"])
guarded = APIRouter(dependencies=[Depends(current_admin)])

STATUSES = {"new", "in_progress", "done"}


class SignIn(CamelModel):
    email: str
    password: str


class RequestPatch(CamelModel):
    status: str | None = None
    note: str | None = Field(default=None, max_length=5000)
    # A staff id, or "" to unassign.
    assignee: str | None = None


class StaffBody(CamelModel):
    email: EmailStr
    name: str = Field(min_length=1, max_length=200)
    password: str = Field(min_length=10, max_length=200)
    role: str = "agent"


def admin_only(admin: AdminUser = Depends(current_admin)) -> AdminUser:
    if admin.role != "admin":
        raise HTTPException(403, "admins_only")
    return admin


class SendMessage(CamelModel):
    text: str = Field(min_length=1, max_length=5000)
    request_id: str | None = None


@router.post("/auth/signin", dependencies=[Depends(limit("admin_signin"))])
def sign_in(body: SignIn, db: Session = Depends(get_db)):
    a = db.scalar(select(AdminUser).where(AdminUser.email == body.email.strip().lower()))
    if a is None or not verify_secret(a.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return {
        "token": admin_token(a),
        "admin": {"id": a.id, "email": a.email, "name": a.name, "role": a.role},
    }


@router.get("/auth/me")
def who_am_i(admin: AdminUser = Depends(current_admin)):
    return {"id": admin.id, "email": admin.email, "name": admin.name, "role": admin.role}


# ------------------------------------------------------------------ live push


class Hub:
    """Open console sockets in this process. Run one API process, or put a
    pub/sub (Postgres LISTEN/NOTIFY, Redis) behind this before scaling out."""

    def __init__(self) -> None:
        self.sockets: set[WebSocket] = set()

    async def push(self, event: dict[str, Any]) -> None:
        for ws in list(self.sockets):
            try:
                await ws.send_json(event)
            except Exception:  # noqa: BLE001 - a closed socket just leaves the set
                self.sockets.discard(ws)


hub = Hub()


@router.websocket("/chat")
async def chat_socket(ws: WebSocket, token: str | None = None):
    with SessionLocal() as db:
        try:
            if db.get(AdminUser, token_subject(token, "admin")) is None:
                raise HTTPException(401)
        except HTTPException:
            await ws.close(code=4401)
            return
    await ws.accept()
    hub.sockets.add(ws)
    try:
        while True:
            await ws.receive_text()
    except WebSocketDisconnect:
        hub.sockets.discard(ws)


def notify(event: dict[str, Any]) -> None:
    try:
        asyncio.get_running_loop().create_task(hub.push(event))
    except RuntimeError:
        pass


# ---------------------------------------------------------------- shapes


def bilingual(text: str) -> dict[str, str]:
    return {"th": text}


def normalize(s: str) -> str:
    """Lower-case, no spaces, no "คุณ" honorific, so "สมศรี" or "somsri jai"
    both find "คุณสมศรี ใจดี"."""
    out = s.lower().replace("คุณ", "")
    return "".join(ch for ch in out if ch not in " \t.()-")


def _patient(db: Session, p: Person) -> dict[str, Any]:
    members = db.scalars(
        select(FamilyMember).where(
            FamilyMember.patient_id == p.id, FamilyMember.account_id.is_not(None)
        )
    )
    return {
        "id": p.id,
        "name": bilingual(p.name),
        "age": p.age,
        "family": [
            {"name": m.name, "relation": bilingual(m.relation), "phone": ""} for m in members
        ],
    }


def _order(o: FuneralOrder | None) -> dict[str, Any] | None:
    if o is None:
        return None
    return {
        "patientId": o.patient_id,
        "picks": o.picks,
        "preferences": o.preferences,
        "confirmedAt": iso(o.confirmed_at),
        "paidAt": iso(o.paid_at),
        "confirmations": o.confirmations or {},
        "method": o.payment_method,
        "paymentRef": o.payment_ref,
    }


_THERAPY_STATUS = {"scheduled": "scheduled", "waiting_activation": "waiting", "active": "active"}


def _staff(db: Session, admin_id: str | None) -> dict[str, str] | None:
    a = db.get(AdminUser, admin_id) if admin_id else None
    return {"id": a.id, "name": a.name} if a else None


def request_view(db: Session, r: ServiceRequest) -> dict[str, Any]:
    view: dict[str, Any] = {
        "id": r.id,
        "patientId": r.patient_id,
        "kind": r.kind,
        "status": r.status,
        "createdAt": iso(r.created_at),
        "from": r.from_name,
        "note": r.note,
        "urgent": r.urgent,
        "assignedTo": _staff(db, r.assigned_to),
        "patient": _patient(db, r.patient),
        "order": _order(db.get(FuneralOrder, r.patient_id)),
        "case": {
            "passingStatus": r.patient.passing_status,
            "reportedAt": iso(r.patient.passing_reported_at),
            "verifiedAt": iso(r.patient.passing_verified_at),
            "steps": [
                {"key": k, "doneAt": (r.patient.case_steps or {}).get(k)} for k in CASE_STEPS
            ],
            "careManagerId": r.patient.care_manager_id,
        },
    }
    if (tp := r.therapy_plan) is not None:
        view["therapy"] = {
            "recipient": tp.need.get("recipientName", ""),
            "relation": bilingual(tp.need.get("relation", "")),
            "age": tp.need.get("recipientAge", 0),
            "therapistId": tp.therapist_id,
            "sessions": tp.sessions,
            "mode": tp.mode,
            "status": _THERAPY_STATUS.get(tp.status, "scheduled"),
            "dates": tp.dates,
            "partnerStatus": tp.partner_status,
            "planId": tp.id,
            "confirmedAt": iso(tp.confirmed_at),
        }
    return view


def shop_from_vendor(v: Vendor) -> dict[str, Any]:
    return {
        "id": v.id,
        "kind": v.kind,
        "name": v.name,
        "area": v.area,
        "detail": v.detail or {"th": ""},
        "price": v.price,
        "phone": v.phone,
        "lat": v.lat,
        "lng": v.lng,
    }


def shop_from_therapist(t: Therapist) -> dict[str, Any]:
    return {
        "id": t.id,
        "kind": "therapist",
        "name": t.name,
        "area": t.area or t.clinic or {"th": ""},
        "detail": t.title or {"th": ""},
        "price": t.price_per_session,
        "phone": t.phone,
        "lat": t.lat,
        "lng": t.lng,
        "license": t.license_no,
    }


def _shop(db: Session, shop_id: str) -> dict[str, Any] | None:
    if (v := db.get(Vendor, shop_id)) is not None:
        return shop_from_vendor(v)
    if (t := db.get(Therapist, shop_id)) is not None:
        return shop_from_therapist(t)
    return None


def message_json(m: ShopMessage) -> dict[str, Any]:
    return {
        "id": m.id,
        "shopId": m.shop_id,
        "from": m.sender,
        "text": m.text,
        "at": iso(m.at),
        "requestId": m.request_id,
    }


# ------------------------------------------------------------------- requests


def _sort_key(r: ServiceRequest):
    # Open passing notices first, then open requests, newest first.
    open_ = r.status != "done"
    return (not (open_ and r.kind == "passing"), not open_, -r.created_at.timestamp())


@guarded.get("/payments/attention")
def payments_attention(db: Session = Depends(get_db)):
    """Payments a person may have been charged for that need a human: paid
    twice (refund one), or still pending after the job stopped asking 2C2P."""
    return [
        {
            "ref": p.ref,
            "patientId": p.patient_id,
            "patientName": db.get(Person, p.patient_id).name,
            "purpose": p.purpose,
            "method": p.method,
            "amount": p.amount,
            "status": p.status,
            "providerCode": p.provider_code,
            "createdAt": iso(p.created_at),
            "paidAt": iso(p.paid_at),
        }
        for p in payments_needing_staff(db)
    ]


class PaymentChange(CamelModel):
    status: Literal["refunded", "expired", "disputed", "paid"]
    # What was checked in 2C2P, in words another staff member can follow.
    note: str = Field(min_length=10, max_length=2000)


@guarded.post("/payments/{ref}/status")
def change_payment(
    ref: str,
    body: PaymentChange,
    admin: AdminUser = Depends(admin_only),
    db: Session = Depends(get_db),
):
    """Records what staff did in 2C2P's console. Admins only, with a reason."""
    p = db.get(Payment, ref)
    if p is None:
        raise HTTPException(404, "unknown_payment")
    before = p.status
    resolve_payment(db, p, body.status, body.note.strip())
    if p.status != before:
        audit(db, admin.id, f"payment_{p.status}", p.patient_id, p.ref)
    db.commit()
    return {"ref": p.ref, "status": p.status, "staffNote": p.staff_note}


@guarded.get("/requests")
def list_requests(
    q: str | None = None,
    kind: str | None = None,
    status: str | None = None,
    mine: bool = False,
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    stmt = select(ServiceRequest)
    if mine:
        stmt = stmt.where(ServiceRequest.assigned_to == admin.id)
    elif admin.role == "agent":
        stmt = stmt.where(
            (ServiceRequest.assigned_to == admin.id) | ServiceRequest.assigned_to.is_(None)
        )
    if kind:
        stmt = stmt.where(ServiceRequest.kind == kind)
    if status:
        stmt = stmt.where(ServiceRequest.status == status)
    rows = list(db.scalars(stmt))
    if q and q.strip():
        needle = normalize(q)
        rows = [r for r in rows if needle in normalize(r.patient.name)]
    return [request_view(db, r) for r in sorted(rows, key=_sort_key)]


def _request(db: Session, request_id: str, admin: AdminUser) -> ServiceRequest:
    r = db.get(ServiceRequest, request_id)
    # Agents work on their own or unassigned requests only.
    if r is None or (admin.role == "agent" and r.assigned_to not in (None, admin.id)):
        raise HTTPException(404, "unknown_request")
    return r


@guarded.get("/requests/{request_id}")
def get_request(
    request_id: str, admin: AdminUser = Depends(current_admin), db: Session = Depends(get_db)
):
    return request_view(db, _request(db, request_id, admin))


@guarded.patch("/requests/{request_id}")
async def update_request(
    request_id: str,
    body: RequestPatch,
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    r = _request(db, request_id, admin)
    if body.assignee is not None:
        target = body.assignee or None
        if admin.role == "agent" and target not in (None, admin.id):
            raise HTTPException(403, "agents_assign_themselves")
        if target and db.get(AdminUser, target) is None:
            raise HTTPException(422, "unknown_staff")
        r.assigned_to = target
        audit(db, admin.id, "request_assigned", r.patient_id, target or "")
    r.updated_at = now()
    if body.status is not None:
        if body.status not in STATUSES:
            raise HTTPException(422, "unknown_status")
        r.status = body.status
    if body.note is not None:
        r.note = body.note
    db.commit()
    notify({"requestId": r.id})
    return {k: v for k, v in request_view(db, r).items() if k not in ("patient", "order")}


# ---------------------------------------------------------------------- shops


@guarded.get("/shops")
def list_shops(q: str | None = None, kind: str | None = None, db: Session = Depends(get_db)):
    shops: list[dict[str, Any]] = []
    if kind != "therapist":
        stmt = select(Vendor).where(Vendor.active)
        if kind:
            stmt = stmt.where(Vendor.kind == kind)
        shops += [shop_from_vendor(v) for v in db.scalars(stmt)]
    if kind in (None, "therapist"):
        shops += [
            shop_from_therapist(t) for t in db.scalars(select(Therapist).where(Therapist.active))
        ]
    if q and q.strip():
        needle = normalize(q)
        shops = [
            s
            for s in shops
            if any(
                needle in normalize(text)
                for field in ("name", "area")
                for text in s[field].values()
            )
        ]
    return sorted(shops, key=lambda s: (s["kind"], s["name"].get("th", "")))


@guarded.get("/shops/{shop_id}")
def get_shop(shop_id: str, db: Session = Depends(get_db)):
    shop = _shop(db, shop_id)
    if shop is None:
        raise HTTPException(404, "unknown_shop")
    return shop


@guarded.get("/shops/{shop_id}/requests")
def requests_for_shop(shop_id: str, db: Session = Depends(get_db)):
    """Funerals whose order picked this shop, or bookings with this therapist."""
    rows = []
    for r in db.scalars(
        select(ServiceRequest).where(ServiceRequest.kind.in_(("funeral_order", "therapy")))
    ):
        if r.kind == "therapy":
            if r.therapy_plan and r.therapy_plan.therapist_id == shop_id:
                rows.append(r)
            continue
        o = db.get(FuneralOrder, r.patient_id)
        if o and shop_id in o.picks.values():
            rows.append(r)
    return [request_view(db, r) for r in sorted(rows, key=_sort_key)]


# ----------------------------------------------------------------------- chat


@guarded.get("/chats")
def list_threads(db: Session = Depends(get_db)):
    threads = []
    shop_ids = db.scalars(select(ShopMessage.shop_id).distinct())
    for shop_id in shop_ids:
        shop = _shop(db, shop_id)
        if shop is None:
            continue
        msgs = list(
            db.scalars(
                select(ShopMessage).where(ShopMessage.shop_id == shop_id).order_by(ShopMessage.at)
            )
        )
        unread = sum(1 for m in msgs if m.sender == "shop" and not m.read)
        threads.append({"shop": shop, "last": message_json(msgs[-1]), "unread": unread})
    return sorted(threads, key=lambda t: t["last"]["at"], reverse=True)


@guarded.get("/shops/{shop_id}/messages")
def list_messages(shop_id: str, db: Session = Depends(get_db)):
    return [
        message_json(m)
        for m in db.scalars(
            select(ShopMessage).where(ShopMessage.shop_id == shop_id).order_by(ShopMessage.at)
        )
    ]


@guarded.post("/shops/{shop_id}/messages")
async def send_message(shop_id: str, body: SendMessage, db: Session = Depends(get_db)):
    if _shop(db, shop_id) is None:
        raise HTTPException(404, "unknown_shop")
    if body.request_id and db.get(ServiceRequest, body.request_id) is None:
        raise HTTPException(422, "unknown_request")
    m = ShopMessage(
        id=new_id("cm"),
        shop_id=shop_id,
        sender="admin",
        text=body.text.strip(),
        request_id=body.request_id,
        read=True,
    )
    db.add(m)
    db.commit()
    event = {"shopId": shop_id, "message": message_json(m)}
    notify(event)
    return event["message"]


@guarded.post("/shops/{shop_id}/messages/read", status_code=204)
def mark_read(shop_id: str, db: Session = Depends(get_db)):
    for m in db.scalars(
        select(ShopMessage).where(
            ShopMessage.shop_id == shop_id,
            or_(ShopMessage.read.is_(False), ShopMessage.read.is_(None)),
        )
    ):
        m.read = True
    db.commit()


# ----------------------------------------------------------------- the case


class Verify(CamelModel):
    verified: bool
    note: str | None = Field(default=None, max_length=2000)


class Reverse(CamelModel):
    # Why, in words another staff member can check later.
    note: str = Field(min_length=10, max_length=2000)


class StepPatch(CamelModel):
    step: str
    done: bool


@guarded.post("/patients/{patient_id}/verify-passing")
async def verify(
    patient_id: str,
    body: Verify,
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    """Confirms (or clears) a reported passing after staff checked it with the family."""
    p = db.get(Person, patient_id)
    if p is None:
        raise HTTPException(404, "unknown_patient")
    if p.passing_status == "none":
        raise HTTPException(409, "nothing_reported")
    if body.verified:
        verify_passing(db, p, admin.name)
        p.care_manager_id = p.care_manager_id or admin.id
    else:
        clear_passing(db, p, admin.name, body.note or "")
    audit(db, admin.id, "verify_passing" if body.verified else "clear_passing", p.id)
    db.commit()
    notify({"patientId": p.id})
    return {"passingStatus": p.passing_status}


@guarded.post("/patients/{patient_id}/review-passing")
async def review(
    patient_id: str, admin: AdminUser = Depends(current_admin), db: Session = Depends(get_db)
):
    """Tells the family a person is now checking the report."""
    p = db.get(Person, patient_id)
    if p is None:
        raise HTTPException(404, "unknown_patient")
    review_passing(db, p, admin.name)
    p.care_manager_id = p.care_manager_id or admin.id
    audit(db, admin.id, "review_passing", p.id)
    db.commit()
    notify({"patientId": p.id})
    return {"passingStatus": p.passing_status}


@guarded.post("/patients/{patient_id}/reverse-passing")
async def reverse(
    patient_id: str,
    body: Reverse,
    admin: AdminUser = Depends(admin_only),
    db: Session = Depends(get_db),
):
    """Undoes a verification that was wrong. Admins only, with a reason."""
    p = db.get(Person, patient_id)
    if p is None:
        raise HTTPException(404, "unknown_patient")
    if p.passing_status not in ("verified", "disputed"):
        raise HTTPException(409, "not_verified")
    counts = reverse_passing(db, p, admin.name, body.note.strip())
    audit(db, admin.id, "reverse_passing", p.id)
    db.commit()
    notify({"patientId": p.id})
    return {"passingStatus": p.passing_status, **counts}


@guarded.patch("/patients/{patient_id}/case")
async def update_case(
    patient_id: str,
    body: StepPatch,
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    p = db.get(Person, patient_id)
    if p is None:
        raise HTTPException(404, "unknown_patient")
    if body.step not in CASE_STEPS or body.step == "verified":
        raise HTTPException(422, "unknown_step")
    if p.passing_status != "verified":
        raise HTTPException(409, "verify_first")
    steps = dict(p.case_steps or {})
    if body.done:
        steps[body.step] = steps.get(body.step) or now().isoformat()
    else:
        steps.pop(body.step, None)
    p.case_steps = steps
    log(db, p.id, admin.name, f"case_{body.step}", "done" if body.done else "reopened")
    if body.done:
        notify_circle(db, p.id, "case_step", {"step": body.step}, "/family")
    db.commit()
    notify({"patientId": p.id})
    return {"steps": [{"key": k, "doneAt": steps.get(k)} for k in CASE_STEPS]}


@guarded.get("/requests/{request_id}/summary")
def summary(
    request_id: str,
    lang: str = "th",
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    """A draft for staff to read before acting; it changes nothing."""
    r = _request(db, request_id, admin)
    o = db.get(FuneralOrder, r.patient_id)
    vendors = []
    if o:
        vendors = [
            (v.name.get("th", ""), (o.confirmations or {}).get(k, {}).get("status", "pending"))
            for k, vid in o.picks.items()
            if (v := db.get(Vendor, vid))
        ]
    open_tasks = db.scalars(
        select(Task.title).where(Task.patient_id == r.patient_id, Task.status == "todo")
    )
    ctx = {
        "kind": r.kind,
        "status": r.status,
        "urgent": r.urgent,
        "patient": r.patient.name,
        "passing_status": r.patient.passing_status,
        "case_steps_done": sorted((r.patient.case_steps or {}).keys()),
        "order": ", ".join(f"{n} ({s})" for n, s in vendors) if vendors else None,
        "order_confirmed": bool(o and o.confirmed_at),
        "open_tasks": list(open_tasks)[:8],
        "note": r.note,
    }
    audit(db, admin.id, "case_summary", r.patient_id, r.id)
    db.commit()
    text, source = coordinator.case_summary(ctx, "en" if lang == "en" else "th")
    return {"summary": text, "source": source}


# ------------------------------------------------------------------ partners


class PartnerBody(CamelModel):
    email: str = Field(min_length=3, max_length=320)
    name: str = Field(min_length=1, max_length=200)
    shop_id: str
    password: str = Field(min_length=10, max_length=200)


@guarded.get("/partners", dependencies=[Depends(admin_only)])
def list_partners(db: Session = Depends(get_db)):
    return [
        {
            "id": p.id,
            "email": p.email,
            "name": p.name,
            "shopId": p.shop_id,
            "createdAt": iso(p.created_at),
        }
        for p in db.scalars(select(PartnerUser).order_by(PartnerUser.created_at))
    ]


@guarded.post("/partners", status_code=201, dependencies=[Depends(admin_only)])
def create_partner(body: PartnerBody, db: Session = Depends(get_db)):
    from ..security import hash_secret

    insurer = body.shop_id in INSURERS
    if not insurer and _shop(db, body.shop_id) is None:
        raise HTTPException(404, "unknown_shop")
    email = body.email.strip().lower()
    if db.scalar(select(PartnerUser).where(PartnerUser.email == email)):
        raise HTTPException(409, "email_taken")
    p = PartnerUser(
        id=new_id("partner"),
        email=email,
        name=body.name.strip(),
        shop_id=body.shop_id,
        password_hash=hash_secret(body.password),
    )
    db.add(p)
    if not insurer:
        shop = db.get(Vendor, body.shop_id) or db.get(Therapist, body.shop_id)
        shop.verified = True
    db.commit()
    return {
        "id": p.id,
        "email": p.email,
        "name": p.name,
        "shopId": p.shop_id,
        "createdAt": iso(p.created_at),
    }


# ------------------------------------------------------------- organisations


class OrgBody(CamelModel):
    name: str = Field(min_length=1, max_length=300)
    kind: str


def org_stats(db: Session, org_id: str) -> dict[str, int]:
    """Aggregate counts only; never who."""
    from ..models import Account, Plan, TherapyPlan

    patient_ids = list(
        db.scalars(select(Account.patient_id).where(Account.org_id == org_id).distinct())
    )
    plans = (
        list(db.scalars(select(Plan).where(Plan.patient_id.in_(patient_ids))))
        if patient_ids
        else []
    )
    return {
        "members": len(patient_ids),
        "issuedInvitations": len(
            list(db.scalars(select(Enrollment.id).where(Enrollment.org_id == org_id)))
        ),
        "plans": len(plans),
        "livingWillsDone": sum(1 for p in plans if "living_will" in (p.done or [])),
        "funeralsArranged": sum(
            1
            for pid in patient_ids
            if (o := db.get(FuneralOrder, pid)) is not None and o.confirmed_at is not None
        ),
        "therapyBookings": len(
            list(
                db.scalars(
                    select(TherapyPlan.id).where(
                        TherapyPlan.patient_id.in_(patient_ids), TherapyPlan.status != "draft"
                    )
                )
            )
        )
        if patient_ids
        else 0,
        "casesSupported": sum(
            1
            for pid in patient_ids
            if (pt := db.get(Person, pid)) and pt.passing_status == "verified"
        ),
    }


def _org_json(db: Session, o: Organization) -> dict[str, Any]:
    return {
        "id": o.id,
        "name": o.name,
        "kind": o.kind,
        "joinCode": o.join_code,
        "createdAt": iso(o.created_at),
        "stats": org_stats(db, o.id),
    }


@guarded.get("/organizations", dependencies=[Depends(admin_only)])
def list_orgs(db: Session = Depends(get_db)):
    return [
        _org_json(db, o) for o in db.scalars(select(Organization).order_by(Organization.created_at))
    ]


@guarded.post("/organizations", status_code=201, dependencies=[Depends(admin_only)])
def create_org(
    body: OrgBody, admin: AdminUser = Depends(current_admin), db: Session = Depends(get_db)
):
    from ..security import api_key, hash_api_key, invite_code

    if body.kind not in ("insurer", "hospital", "employer", "care"):
        raise HTTPException(422, "unknown_kind")
    key = api_key()
    o = Organization(
        id=new_id("org"),
        name=body.name.strip(),
        kind=body.kind,
        api_key_hash=hash_api_key(key),
        join_code=invite_code().replace("MITR-", "ORG-"),
    )
    db.add(o)
    audit(db, admin.id, "org_created", target=o.id)
    db.commit()
    # The key is shown once; only its hash is kept.
    return {**_org_json(db, o), "apiKey": key}


@guarded.post("/organizations/{org_id}/rotate-key", dependencies=[Depends(admin_only)])
def rotate_key(
    org_id: str, admin: AdminUser = Depends(current_admin), db: Session = Depends(get_db)
):
    from ..security import api_key, hash_api_key

    o = db.get(Organization, org_id)
    if o is None:
        raise HTTPException(404, "unknown_org")
    key = api_key()
    o.api_key_hash = hash_api_key(key)
    audit(db, admin.id, "org_key_rotated", target=o.id)
    db.commit()
    return {"apiKey": key}


@guarded.get("/outbox", dependencies=[Depends(admin_only)])
def outbox(db: Session = Depends(get_db)):
    """Emails Mitr sent and whether SMTP delivered them; newest first."""
    from ..models import OutboxEmail

    rows = db.scalars(select(OutboxEmail).order_by(OutboxEmail.created_at.desc()).limit(200))
    return [
        {
            "id": m.id,
            "to": m.to,
            "subject": m.subject,
            "body": m.body,
            "at": iso(m.created_at),
            "sentAt": iso(m.sent_at) if m.sent_at else None,
            "attempts": m.attempts,
            "lastError": m.last_error,
        }
        for m in rows
    ]


@guarded.get("/claims")
def claims_asking_for_help(db: Session = Depends(get_db), lang=Depends(lang_of)):
    """Claims whose family asked the team for help, oldest request first."""
    from .claims import claim_json

    rows = db.scalars(
        select(ClaimCase)
        .where(
            ClaimCase.help_requested_at.is_not(None),
            ClaimCase.status.not_in(("paid", "declined", "closed")),
        )
        .order_by(ClaimCase.help_requested_at)
    )
    return [
        {
            **claim_json(db, c, lang),
            "ownerId": c.owner_id,
            "ownerName": db.get(Person, c.owner_id).name,
        }
        for c in rows
    ]


# ---------------------------------------------------------------- operations

FUNERAL_KINDS = ("passing", "funeral_order", "organize")


@guarded.get("/dashboard")
def dashboard(admin: AdminUser = Depends(current_admin), db: Session = Depends(get_db)):
    """Counts for the console's first screen. Follow-up: open and untouched
    for three days or more."""
    rows = list(db.scalars(select(ServiceRequest)))
    if admin.role == "agent":
        rows = [r for r in rows if r.assigned_to in (None, admin.id)]
    open_ = [r for r in rows if r.status != "done"]
    stale = now() - timedelta(days=3)
    month = now() - timedelta(days=30)
    return {
        "new": sum(r.status == "new" for r in rows),
        "insuranceInquiries": sum(r.kind == "insurance" for r in open_),
        "consultations": sum(r.kind in ("lawyer", "concierge") for r in open_),
        "funeral": sum(r.kind in FUNERAL_KINDS for r in open_),
        "grief": sum(r.kind in ("therapy", "grief") for r in open_),
        "followUp": sum(_aware(r.updated_at or r.created_at) < stale for r in open_),
        "completed": sum(
            r.status == "done" and _aware(r.updated_at or r.created_at) >= month for r in rows
        ),
        "mine": sum(r.assigned_to == admin.id for r in open_),
        "unassigned": sum(r.assigned_to is None for r in open_),
        "claimsNeedingHelp": db.scalar(
            select(func.count(ClaimCase.id)).where(
                ClaimCase.help_requested_at.is_not(None),
                ClaimCase.status.not_in(("paid", "declined", "closed")),
            )
        ),
    }


@guarded.get("/metrics/help")
def help_metrics(weeks: int = Query(8, ge=1, le=52), db: Session = Depends(get_db)):
    """Circles where someone other than the asker took on or finished a help
    request, week by week. Demo and test data are left out."""
    return weekly_help(db, weeks)


@guarded.get("/staff")
def list_staff(db: Session = Depends(get_db)):
    rows = db.scalars(select(AdminUser).order_by(AdminUser.created_at))
    return [{"id": a.id, "name": a.name, "email": a.email, "role": a.role} for a in rows]


@guarded.post("/staff", status_code=201)
def add_staff(
    body: StaffBody, admin: AdminUser = Depends(admin_only), db: Session = Depends(get_db)
):
    if body.role not in ("admin", "agent"):
        raise HTTPException(422, "unknown_role")
    email = body.email.lower()
    if db.scalar(select(AdminUser.id).where(AdminUser.email == email)):
        raise HTTPException(409, "email_taken")
    a = AdminUser(
        id=new_id("adm"),
        email=email,
        name=body.name,
        password_hash=hash_secret(body.password),
        role=body.role,
    )
    db.add(a)
    audit(db, admin.id, "staff_added", target=a.id)
    db.commit()
    return {"id": a.id, "name": a.name, "email": a.email, "role": a.role}


@guarded.get("/audit", dependencies=[Depends(admin_only)])
def audit_log(
    actor: str | None = None,
    patient_id: str | None = Query(default=None, alias="patientId"),
    limit_: int = Query(default=200, alias="limit", le=1000),
    db: Session = Depends(get_db),
):
    stmt = select(AuditEvent).order_by(AuditEvent.at.desc()).limit(limit_)
    if actor:
        stmt = stmt.where(AuditEvent.actor == actor)
    if patient_id:
        stmt = stmt.where(AuditEvent.patient_id == patient_id)
    return [
        {
            "id": e.id,
            "actor": e.actor,
            "action": e.action,
            "patientId": e.patient_id,
            "target": e.target,
            "at": iso(e.at),
        }
        for e in db.scalars(stmt)
    ]


class AppointmentBody(CamelModel):
    confirmed_at: datetime
    note: str = Field(default="", max_length=2000)


@guarded.post("/therapy-plans/{plan_id}/confirm")
def confirm_appointment(
    plan_id: str,
    body: AppointmentBody,
    admin: AdminUser = Depends(current_admin),
    db: Session = Depends(get_db),
):
    """Staff confirm the date when the therapist has no portal login."""
    tp = db.get(TherapyPlan, plan_id)
    if tp is None:
        raise HTTPException(404, "unknown_plan")
    tp.partner_status = "accepted"
    tp.confirmed_at = body.confirmed_at
    tp.partner_note = body.note.strip() or tp.partner_note
    tell_appointment(db, tp, lang="th")
    audit(db, admin.id, "appointment_confirmed", tp.patient_id, tp.id)
    db.commit()
    notify({"patientId": tp.patient_id})
    return {"confirmedAt": iso(tp.confirmed_at)}


router.include_router(guarded)
