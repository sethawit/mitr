from datetime import datetime
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import serialize
from ..access import Viewer, can_see
from ..db import get_db
from ..i18n import lang_of
from ..models import Account, Hospital, Payment, Therapist, TherapyPlan, new_id
from ..payments import twoc2p
from ..schemas import CamelModel
from ..security import current_patient
from ..services import confirm_therapy, own_payment, payment_ref, require_payments, settle

router = APIRouter(tags=["therapy"])


def age_group(age: int) -> str:
    if age <= 12:
        return "child"
    if age <= 19:
        return "teen"
    return "adult" if age < 60 else "elderly"


class Need(CamelModel):
    recipient_name: str = Field(min_length=1, max_length=200)
    relation: str = "other"
    recipient_age: int = Field(ge=0, le=120)
    hospital_id: str
    grief: bool = True
    max_km: float = Field(default=5, gt=0, le=100)
    language: str = "th"


class CreatePlan(CamelModel):
    therapist_id: str
    need: Need
    sessions: int = Field(ge=1, le=52)
    mode: str
    dates: list[datetime] = []


class StartPayment(CamelModel):
    method: str


@router.get("/hospitals")
def list_hospitals(db: Session = Depends(get_db), lang=Depends(lang_of)):
    return [serialize.place(h, lang) for h in db.scalars(select(Hospital).where(Hospital.active))]


@router.get("/therapists")
def search_therapists(
    hospital: str,
    age: int,
    maxKm: float = 5,  # noqa: N803 - query name the app sends
    language: str = "th",
    grief: bool = True,
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    h = db.get(Hospital, hospital)
    if h is None:
        raise HTTPException(404, "unknown_hospital")
    group = age_group(age)
    found = [
        serialize.therapist(t, lang, (h.lat, h.lng))
        for t in db.scalars(select(Therapist).where(Therapist.active))
        if group in t.specialties and language in t.languages
    ]
    found = [t for t in found if t["distanceKm"] <= maxKm]
    return sorted(
        found,
        key=lambda t: (0 if grief and "grief" in t["specialties"] else 1, t["distanceKm"]),
    )


@router.get("/therapists/{therapist_id}")
def get_therapist(therapist_id: str, db: Session = Depends(get_db), lang=Depends(lang_of)):
    t = db.get(Therapist, therapist_id)
    if t is None or not t.active:
        raise HTTPException(404, "unknown_therapist")
    return serialize.therapist(t, lang)


def _own_plan(db: Session, plan_id: str, patient_id: str) -> TherapyPlan:
    p = db.get(TherapyPlan, plan_id)
    if p is None or p.patient_id != patient_id:
        raise HTTPException(404, "unknown_plan")
    return p


@router.get("/me/therapy-plans")
def list_plans(
    viewer: Viewer = Depends(can_see("therapy")), db=Depends(get_db), lang=Depends(lang_of)
):
    plans = db.scalars(
        select(TherapyPlan)
        .where(TherapyPlan.patient_id == viewer.patient_id)
        .order_by(TherapyPlan.created_at.desc())
    )
    return [serialize.therapy_plan(p, lang) for p in plans]


@router.post("/me/therapy-plans")
def create_plan(
    body: CreatePlan,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    if body.mode not in ("now", "after_passing"):
        raise HTTPException(422, "unknown_mode")
    t = db.get(Therapist, body.therapist_id)
    if t is None or not t.active:
        raise HTTPException(404, "unknown_therapist")
    if body.mode == "now" and not body.dates:
        raise HTTPException(422, "dates_required")
    need: dict[str, Any] = body.need.model_dump(by_alias=True)
    plan = TherapyPlan(
        id=new_id("tp"),
        patient_id=me.patient_id,
        therapist_id=t.id,
        need=need,
        sessions=body.sessions,
        mode=body.mode,
        status="draft",
        dates=[d.isoformat() for d in body.dates] if body.mode == "now" else [],
    )
    db.add(plan)
    db.commit()
    db.refresh(plan)
    return serialize.therapy_plan(plan, lang)


@router.post("/me/therapy-plans/{plan_id}/confirm")
def confirm_plan(
    plan_id: str,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """With payments off: book the sessions; the team calls about payment."""
    require_payments(False)
    plan = _own_plan(db, plan_id, me.patient_id)
    if plan.status != "draft":
        raise HTTPException(409, "already_confirmed")
    confirm_therapy(db, plan)
    db.commit()
    return serialize.therapy_plan(plan, lang)


@router.post("/me/therapy-plans/{plan_id}/payments")
def start_payment(
    plan_id: str,
    body: StartPayment,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    require_payments(True)
    if body.method not in twoc2p.CHANNELS:
        raise HTTPException(422, "unknown_method")
    plan = _own_plan(db, plan_id, me.patient_id)
    if plan.status != "draft":
        raise HTTPException(409, "already_paid")
    amount = plan.therapist.price_per_session * plan.sessions
    ref = payment_ref()
    url = twoc2p.create_token(ref, amount, body.method, "Mitr therapy sessions", lang)
    db.add(
        Payment(
            ref=ref,
            patient_id=me.patient_id,
            purpose="therapy",
            therapy_plan_id=plan.id,
            method=body.method,
            amount=amount,
            web_payment_url=url,
        )
    )
    db.commit()
    return {"ref": ref, "method": body.method, "amount": amount, "webPaymentUrl": url}


@router.get("/me/therapy-plans/payments/{ref}")
def refresh_payment(
    ref: str, me: Account = Depends(current_patient), db=Depends(get_db), lang=Depends(lang_of)
):
    p: Payment = own_payment(db, ref, me.patient_id, "therapy")
    if p.status == "pending":
        settle(db, p, twoc2p.inquiry(ref, lang))
        db.commit()
    return serialize.therapy_plan(_own_plan(db, p.therapy_plan_id, me.patient_id), lang)
