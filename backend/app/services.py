"""Rules shared by several routers."""

import secrets
from typing import Any

from fastapi import HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from .config import get_settings
from .engine import preparation as prep
from .i18n import Text
from .models import (
    FuneralOrder,
    Payment,
    Plan,
    ServiceRequest,
    TherapyPlan,
    Vendor,
    new_id,
    now,
)


def plan_json(p: Plan, lang: str) -> dict[str, Any]:
    """Items are rebuilt from the answers so they follow the caller's language."""
    s = prep.step(p.answers, Text(lang))
    return {
        "items": s["plan"],
        "answers": p.answers,
        "createdAt": p.created_at.isoformat(),
        "done": list(p.done),
        "summary": s["summary"],
    }


def store_plan(db: Session, patient_id: str, answers: list[dict[str, Any]]) -> Plan | None:
    """Replaces the plan; finished items stay finished if the new plan has
    them. None when the answers do not finish the questions."""
    s = prep.step(answers, Text("th"))
    if s["question"] is not None:
        return None
    ids = {i["id"] for i in s["plan"]}
    old = db.get(Plan, patient_id)
    done = {d for d in (old.done if old else []) if d in ids}
    order = db.get(FuneralOrder, patient_id)
    if order and order.paid_at:
        done.add("funeral")
    if old is None:
        old = Plan(patient_id=patient_id)
        db.add(old)
    old.answers = s["answers"]
    old.done = sorted(done)
    old.created_at = now()
    return old


def mark_done(db: Session, patient_id: str, item_id: str) -> None:
    p = db.get(Plan, patient_id)
    if p is not None and item_id not in p.done:
        p.done = [*p.done, item_id]


def vendors_by_id(db: Session, ids: list[str]) -> dict[str, Vendor]:
    if not ids:
        return {}
    return {v.id: v for v in db.scalars(select(Vendor).where(Vendor.id.in_(ids)))}


def confirm_funeral(db: Session, order: FuneralOrder) -> None:
    """Locks the order, ticks the plan and tells the team, once."""
    if order.confirmed_at is not None:
        return
    order.confirmed_at = now()
    mark_done(db, order.patient_id, "funeral")
    db.add(ServiceRequest(id=new_id("req"), patient_id=order.patient_id, kind="funeral_order"))


def confirm_therapy(db: Session, plan: TherapyPlan) -> None:
    """Books the sessions (now, or held for the passing) and tells the team, once."""
    if plan.status != "draft":
        return
    plan.status = "scheduled" if plan.mode == "now" else "waiting_activation"
    mark_done(db, plan.patient_id, "therapy")
    db.add(
        ServiceRequest(
            id=new_id("req"), patient_id=plan.patient_id, kind="therapy", therapy_plan_id=plan.id
        )
    )


def settle(db: Session, payment: Payment, code: str | None) -> None:
    """Applies 2C2P's result once; a paid order or booking is then confirmed."""
    if payment.status != "pending":
        return
    payment.provider_code = code
    if code != "0000":
        # Anything else may still be in progress; a retry opens a new payment.
        return
    payment.status = "paid"
    payment.paid_at = now()
    if payment.purpose == "therapy":
        plan = db.get(TherapyPlan, payment.therapy_plan_id)
        plan.payment_ref = payment.ref
        confirm_therapy(db, plan)
    else:
        order = db.get(FuneralOrder, payment.patient_id)
        order.paid_at = payment.paid_at
        order.payment_method = payment.method
        order.payment_ref = payment.ref
        confirm_funeral(db, order)


def require_payments(enabled: bool) -> None:
    """Paying needs payments on; confirming without paying needs them off."""
    if get_settings().payments_enabled != enabled:
        raise HTTPException(409, "payments_disabled" if enabled else "payment_required")


def activate_therapy(db: Session, patient_id: str) -> None:
    """The family reported the passing: sessions held for it start now."""
    for p in db.scalars(
        select(TherapyPlan).where(
            TherapyPlan.patient_id == patient_id, TherapyPlan.status == "waiting_activation"
        )
    ):
        p.status = "active"


def payment_ref() -> str:
    """2C2P invoice numbers are alphanumeric."""
    return "PAY" + secrets.token_hex(8).upper()


def own_payment(db: Session, ref: str, patient_id: str, purpose: str) -> Payment:
    p = db.get(Payment, ref)
    if p is None or p.patient_id != patient_id or p.purpose != purpose:
        raise HTTPException(404, "unknown_payment")
    return p
