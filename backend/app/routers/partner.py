"""Partner Network: funeral shops and therapists see the jobs that picked them,
accept or decline, keep their profile and price list, and talk to the team.

Partners see only what a job needs: a first name, dates and the wishes that
concern their service; never documents, plans or contact details.
"""

from datetime import datetime
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import journal
from ..db import get_db
from ..insurers import BY_ID as INSURERS
from ..models import (
    FuneralOrder,
    PartnerUser,
    Person,
    ShopMessage,
    Therapist,
    TherapyPlan,
    Vendor,
    new_id,
    now,
)
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import current_partner, partner_token, verify_secret
from ..serialize import iso
from ..services import tell_appointment
from .admin import message_json, notify

router = APIRouter(prefix="/partner", tags=["partner"])


class SignIn(CamelModel):
    email: str
    password: str


class Item(CamelModel):
    name: str = Field(min_length=1, max_length=200)
    price: float = Field(ge=0)


class Profile(CamelModel):
    detail_th: str = Field(default="", max_length=5000)
    detail_en: str = Field(default="", max_length=5000)
    price: float = Field(ge=0)
    phone: str = Field(default="", max_length=40)
    availability: str = Field(default="", max_length=1000)
    items: list[Item] = []


class Answer(CamelModel):
    status: str
    note: str = Field(default="", max_length=2000)
    # A therapist accepting confirms the first appointment.
    confirmed_at: datetime | None = None


class Message(CamelModel):
    text: str = Field(min_length=1, max_length=5000)


def _first_name(full: str) -> str:
    parts = full.replace("คุณ", "").split()
    return parts[0] if parts else ""


@router.post("/auth/signin", dependencies=[Depends(limit("partner_signin"))])
def sign_in(body: SignIn, db: Session = Depends(get_db)):
    p = db.scalar(select(PartnerUser).where(PartnerUser.email == body.email.strip().lower()))
    if p is None or not verify_secret(p.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return {"token": partner_token(p), "partner": {"name": p.name, "shopId": p.shop_id}}


def _shop(db: Session, p: PartnerUser) -> Vendor | Therapist:
    shop = db.get(Vendor, p.shop_id) or db.get(Therapist, p.shop_id)
    if shop is None:
        raise HTTPException(404, "unknown_shop")
    return shop


@router.get("/me")
def profile(p: PartnerUser = Depends(current_partner), db: Session = Depends(get_db)):
    if (insurer := INSURERS.get(p.shop_id)) is not None:
        return {
            "id": insurer["id"],
            "kind": "insurer",
            "name": {"th": insurer["name"], "en": insurer["name"]},
        }
    shop = _shop(db, p)
    therapist = isinstance(shop, Therapist)
    return {
        "id": shop.id,
        "kind": "therapist" if therapist else shop.kind,
        "name": shop.name,
        "detail": (shop.bio if therapist else shop.detail) or {},
        "price": shop.price_per_session if therapist else shop.price,
        "phone": shop.phone,
        "availability": (shop.availability or {}).get("th", "") if therapist else shop.availability,
        "items": [] if therapist else shop.items,
        "verified": shop.verified,
        "reviews": [{"author": r.author, "rating": r.rating, "text": r.text} for r in shop.reviews]
        if therapist
        else [],
    }


@router.put("/me")
def update_profile(
    body: Profile, p: PartnerUser = Depends(current_partner), db: Session = Depends(get_db)
):
    shop = _shop(db, p)
    detail = {
        k: v for k, v in (("th", body.detail_th.strip()), ("en", body.detail_en.strip())) if v
    }
    if isinstance(shop, Therapist):
        shop.bio = detail
        shop.price_per_session = body.price
        shop.availability = {"th": body.availability.strip()} if body.availability.strip() else {}
    else:
        shop.detail = detail
        shop.price = body.price
        shop.availability = body.availability.strip()
        shop.items = [i.model_dump() for i in body.items]
    shop.phone = body.phone.strip()
    db.commit()
    return profile(p, db)


def _jobs(db: Session, shop: Vendor | Therapist) -> list[dict[str, Any]]:
    jobs: list[dict[str, Any]] = []
    if isinstance(shop, Therapist):
        for tp in db.scalars(
            select(TherapyPlan).where(
                TherapyPlan.therapist_id == shop.id, TherapyPlan.status != "draft"
            )
        ):
            jobs.append(
                {
                    "id": f"tp:{tp.id}",
                    "kind": "therapy",
                    "who": _first_name(tp.need.get("recipientName", "")),
                    "age": tp.need.get("recipientAge"),
                    "sessions": tp.sessions,
                    "mode": tp.mode,
                    "dates": tp.dates,
                    "bookingStatus": tp.status,
                    "status": tp.partner_status,
                    "note": tp.partner_note,
                    "createdAt": iso(tp.created_at),
                }
            )
        return jobs
    for o in db.scalars(select(FuneralOrder).where(FuneralOrder.confirmed_at.is_not(None))):
        kind = next((k for k, v in o.picks.items() if v == shop.id), None)
        if kind is None:
            continue
        patient = db.get(Person, o.patient_id)
        prefs = o.preferences or {}
        answer = (o.confirmations or {}).get(kind, {})
        jobs.append(
            {
                "id": f"fo:{o.patient_id}:{kind}",
                "kind": kind,
                "who": _first_name(patient.name),
                "wishes": {
                    k: prefs.get(k)
                    for k in ("religion", "theme", "song", "food", "flowers", "coffin")
                    if prefs.get(k)
                },
                "price": shop.price,
                # The funeral is happening once staff verified the passing.
                "active": patient.passing_status == "verified",
                "status": answer.get("status", "pending"),
                "note": answer.get("note"),
                "createdAt": iso(o.confirmed_at),
            }
        )
    return jobs


@router.get("/jobs")
def jobs(p: PartnerUser = Depends(current_partner), db: Session = Depends(get_db)):
    return sorted(_jobs(db, _shop(db, p)), key=lambda j: j["createdAt"] or "", reverse=True)


@router.post("/jobs/{job_id}/respond")
async def respond(
    job_id: str,
    body: Answer,
    p: PartnerUser = Depends(current_partner),
    db: Session = Depends(get_db),
):
    if body.status not in ("accepted", "declined"):
        raise HTTPException(422, "unknown_status")
    shop = _shop(db, p)
    if job_id not in {j["id"] for j in _jobs(db, shop)}:
        raise HTTPException(404, "unknown_job")
    if job_id.startswith("tp:"):
        tp = db.get(TherapyPlan, job_id[3:])
        tp.partner_status = body.status
        tp.partner_note = body.note.strip() or None
        if body.status == "accepted" and body.confirmed_at is not None:
            tp.confirmed_at = body.confirmed_at
        patient_id = tp.patient_id
        tell_appointment(db, tp, lang="th")
    else:
        _, patient_id, kind = job_id.split(":", 2)
        o = db.get(FuneralOrder, patient_id)
        o.confirmations = {
            **(o.confirmations or {}),
            kind: {
                "status": body.status,
                "note": body.note.strip() or None,
                "at": now().isoformat(),
            },
        }
    name = shop.name.get("th", "")
    journal.log(db, patient_id, name, f"partner_{body.status}", body.note.strip())
    db.commit()
    notify({"partnerJob": job_id})
    return {"id": job_id, "status": body.status}


@router.get("/messages")
def messages(p: PartnerUser = Depends(current_partner), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(ShopMessage).where(ShopMessage.shop_id == p.shop_id).order_by(ShopMessage.at)
    )
    return [message_json(m) for m in rows]


@router.post("/messages")
async def send(
    body: Message, p: PartnerUser = Depends(current_partner), db: Session = Depends(get_db)
):
    m = ShopMessage(id=new_id("cm"), shop_id=p.shop_id, sender="shop", text=body.text.strip())
    db.add(m)
    db.commit()
    event = {"shopId": p.shop_id, "message": message_json(m)}
    notify(event)
    return event["message"]
