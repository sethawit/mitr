"""The Mitr team's console (`web/`). Every route needs an admin token."""

import asyncio
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, WebSocket, WebSocketDisconnect
from pydantic import Field
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from ..db import SessionLocal, get_db
from ..models import (
    AdminUser,
    FamilyMember,
    FuneralOrder,
    Patient,
    ServiceRequest,
    ShopMessage,
    Therapist,
    Vendor,
    new_id,
)
from ..schemas import CamelModel
from ..security import admin_token, current_admin, token_subject, verify_secret
from ..serialize import iso

router = APIRouter(prefix="/admin", tags=["admin"])
guarded = APIRouter(dependencies=[Depends(current_admin)])

STATUSES = {"new", "in_progress", "done"}


class SignIn(CamelModel):
    email: str
    password: str


class RequestPatch(CamelModel):
    status: str | None = None
    note: str | None = Field(default=None, max_length=5000)


class SendMessage(CamelModel):
    text: str = Field(min_length=1, max_length=5000)
    request_id: str | None = None


@router.post("/auth/signin")
def sign_in(body: SignIn, db: Session = Depends(get_db)):
    a = db.scalar(select(AdminUser).where(AdminUser.email == body.email.strip().lower()))
    if a is None or not verify_secret(a.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return {"token": admin_token(a), "admin": {"id": a.id, "email": a.email, "name": a.name}}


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


def _notify(event: dict[str, Any]) -> None:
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


def _patient(db: Session, p: Patient) -> dict[str, Any]:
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
        "method": o.payment_method,
        "paymentRef": o.payment_ref,
    }


_THERAPY_STATUS = {"scheduled": "scheduled", "waiting_activation": "waiting", "active": "active"}


def request_view(db: Session, r: ServiceRequest) -> dict[str, Any]:
    view: dict[str, Any] = {
        "id": r.id,
        "patientId": r.patient_id,
        "kind": r.kind,
        "status": r.status,
        "createdAt": iso(r.created_at),
        "from": r.from_name,
        "note": r.note,
        "patient": _patient(db, r.patient),
        "order": _order(db.get(FuneralOrder, r.patient_id)),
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


def _message(m: ShopMessage) -> dict[str, Any]:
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


@guarded.get("/requests")
def list_requests(
    q: str | None = None,
    kind: str | None = None,
    status: str | None = None,
    db: Session = Depends(get_db),
):
    stmt = select(ServiceRequest)
    if kind:
        stmt = stmt.where(ServiceRequest.kind == kind)
    if status:
        stmt = stmt.where(ServiceRequest.status == status)
    rows = list(db.scalars(stmt))
    if q and q.strip():
        needle = normalize(q)
        rows = [r for r in rows if needle in normalize(r.patient.name)]
    return [request_view(db, r) for r in sorted(rows, key=_sort_key)]


def _request(db: Session, request_id: str) -> ServiceRequest:
    r = db.get(ServiceRequest, request_id)
    if r is None:
        raise HTTPException(404, "unknown_request")
    return r


@guarded.get("/requests/{request_id}")
def get_request(request_id: str, db: Session = Depends(get_db)):
    return request_view(db, _request(db, request_id))


@guarded.patch("/requests/{request_id}")
async def update_request(request_id: str, body: RequestPatch, db: Session = Depends(get_db)):
    r = _request(db, request_id)
    if body.status is not None:
        if body.status not in STATUSES:
            raise HTTPException(422, "unknown_status")
        r.status = body.status
    if body.note is not None:
        r.note = body.note
    db.commit()
    _notify({"requestId": r.id})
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
        threads.append({"shop": shop, "last": _message(msgs[-1]), "unread": unread})
    return sorted(threads, key=lambda t: t["last"]["at"], reverse=True)


@guarded.get("/shops/{shop_id}/messages")
def list_messages(shop_id: str, db: Session = Depends(get_db)):
    return [
        _message(m)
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
    event = {"shopId": shop_id, "message": _message(m)}
    _notify(event)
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


router.include_router(guarded)
