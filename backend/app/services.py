"""Rules shared by several routers."""

import secrets
from datetime import UTC, timedelta
from typing import Any
from zoneinfo import ZoneInfo

from fastapi import HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from . import journal
from .config import get_settings
from .engine import after_loss
from .engine import preparation as prep
from .i18n import Text
from .models import (
    FamilyMember,
    FuneralOrder,
    LastMessage,
    Memorial,
    Payment,
    Person,
    Plan,
    ServiceRequest,
    Task,
    TherapyPlan,
    Vendor,
    new_id,
    now,
)
from .notify import notify, notify_circle
from .payments import twoc2p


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
    # Staff may call a payment expired that 2C2P later reports paid; the
    # money arrived, so it counts.
    if payment.status not in ("pending", "expired"):
        return
    payment.provider_code = code
    if code != "0000":
        # Anything else may still be in progress; a retry opens a new payment.
        return
    payment.paid_at = now()
    # Two open payments for one order can both be paid. The second keeps the
    # first confirmation and waits for staff to refund it.
    target = (
        db.get(TherapyPlan, payment.therapy_plan_id)
        if payment.purpose == "therapy"
        else db.get(FuneralOrder, payment.patient_id)
    )
    if target.payment_ref and target.payment_ref != payment.ref:
        payment.status = "refund_due"
        return
    payment.status = "paid"
    if payment.purpose == "therapy":
        plan = target
        plan.payment_ref = payment.ref
        confirm_therapy(db, plan)
    else:
        order = target
        order.paid_at = payment.paid_at
        order.payment_method = payment.method
        order.payment_ref = payment.ref
        confirm_funeral(db, order)


PAYMENT_CHECK_AFTER = timedelta(minutes=15)
PAYMENT_STALE_AFTER = timedelta(days=2)


def reconcile_payments(db: Session) -> dict[str, int]:
    """Asks 2C2P about payments still pending, so a missed notification and a
    closed app no longer leave a paid order unconfirmed. Older ones go to staff."""
    done = {"payments_settled": 0, "payments_unreachable": 0}
    if not get_settings().payments_enabled:
        return done
    t = now()
    refs = db.scalars(
        select(Payment.ref).where(
            Payment.status == "pending",
            Payment.created_at <= t - PAYMENT_CHECK_AFTER,
            Payment.created_at >= t - PAYMENT_STALE_AFTER,
        )
    ).all()
    for ref in refs:
        try:
            code = twoc2p.inquiry(ref, "en")
        except HTTPException:
            done["payments_unreachable"] += 1
            continue
        p = db.get(Payment, ref)
        settle(db, p, code)
        if p.status != "pending":
            done["payments_settled"] += 1
        db.commit()
    return done


# What staff may record, and from which states. Refunds and chargebacks
# happen in 2C2P's console; this keeps Mitr's record in step with it.
PAYMENT_MOVES = {
    "refunded": {"refund_due", "disputed"},
    "expired": {"pending"},
    "disputed": {"paid"},
    "paid": {"disputed"},
}


def resolve_payment(db: Session, payment: Payment, status: str, note: str) -> None:
    if payment.status == status:
        return
    if payment.status not in PAYMENT_MOVES.get(status, ()):
        raise HTTPException(409, f"cannot_mark_{status}")
    if status == "expired" and _aware(payment.created_at) > now() - PAYMENT_STALE_AFTER:
        raise HTTPException(409, "still_checking")
    payment.status = status
    payment.staff_note = note
    payment.resolved_at = now()


def payments_needing_staff(db: Session) -> list[Payment]:
    """Paid twice, disputed, or pending past the point the job keeps asking."""
    return list(
        db.scalars(
            select(Payment)
            .where(
                Payment.status.in_(("refund_due", "disputed"))
                | (
                    (Payment.status == "pending")
                    & (Payment.created_at < now() - PAYMENT_STALE_AFTER)
                )
            )
            .order_by(Payment.created_at)
        )
    )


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


# ------------------------------------------------------------ after a passing

CASE_STEPS = ("verified", "transport", "venue", "services", "paperwork", "closed")


def released(patient: Person, release: str) -> bool:
    """Whether something kept for `release` may be opened by family now."""
    return release == "now" or patient.passing_status == "verified"


def create_after_loss_tasks(db: Session, patient_id: str, actor: str) -> int:
    """Adds the after-loss checklist once; returns how many tasks were new."""
    have = set(
        db.scalars(
            # A step cancelled when a wrong verification was reversed comes
            # back if the passing is verified for real.
            select(Task.template_key).where(
                Task.patient_id == patient_id,
                Task.template_key.is_not(None),
                Task.status != "cancelled",
            )
        )
    )
    coordinator = db.scalar(
        select(FamilyMember).where(
            FamilyMember.patient_id == patient_id, FamilyMember.role == "coordinator"
        )
    )
    start = now()
    added = 0
    for step in after_loss.STEPS:
        if step.key in have:
            continue
        db.add(
            Task(
                id=new_id("task"),
                patient_id=patient_id,
                title=step.title["th"],
                detail=step.detail["th"],
                category=step.category,
                template_key=step.key,
                assignee=coordinator.id if coordinator else None,
                due_on=start + timedelta(days=step.due_days),
                created_by=actor,
            )
        )
        added += 1
    return added


def release_messages(db: Session, patient_id: str) -> int:
    """Releases last messages that are due; only ever after a verified passing."""
    patient = db.get(Person, patient_id)
    if patient is None or patient.passing_status != "verified":
        return 0
    count = 0
    for m in db.scalars(
        select(LastMessage).where(
            LastMessage.patient_id == patient_id, LastMessage.released_at.is_(None)
        )
    ):
        due = m.deliver != "date" or (m.deliver_on is not None and _aware(m.deliver_on) <= now())
        if due and m.recipient_member_ids:
            m.released_at = now()
            count += 1
            for member_id in m.recipient_member_ids:
                member = db.get(FamilyMember, member_id)
                if member is not None and member.person_id:
                    notify(
                        db,
                        member.person_id,
                        "message_released",
                        {"name": patient.name},
                        "/care/for-you",
                    )
    return count


def _aware(d):
    return d if d.tzinfo else d.replace(tzinfo=UTC)


def review_passing(db: Session, patient: Person, staff_name: str) -> None:
    """A staff member has started checking the report with the family."""
    if patient.passing_status == "under_review":
        return
    if patient.passing_status != "reported":
        raise HTTPException(409, "not_reported")
    patient.passing_status = "under_review"
    journal.log(db, patient.id, staff_name, "passing_under_review", "")
    notify_circle(db, patient.id, "passing_under_review", {"name": patient.name}, "/family")


def clear_passing(db: Session, patient: Person, staff_name: str, note: str) -> None:
    """Staff could not confirm the report. It stays in the journal."""
    if patient.passing_status not in ("reported", "under_review"):
        raise HTTPException(409, "already_verified")
    patient.passing_status = "none"
    patient.passing_reported_at = None
    journal.log(db, patient.id, staff_name, "passing_report_cleared", note)
    notify_circle(db, patient.id, "passing_not_confirmed", {"name": patient.name}, "/family")


def dispute_passing(db: Session, patient: Person, by_name: str, note: str) -> None:
    """Someone in the circle, or the person themselves, says a verified
    passing is wrong. Everything waiting for "verified" pauses until staff
    either reverse it or confirm it again."""
    if patient.passing_status == "disputed":
        return
    if patient.passing_status != "verified":
        raise HTTPException(409, "not_verified")
    patient.passing_status = "disputed"
    db.add(
        ServiceRequest(
            id=new_id("req"),
            patient_id=patient.id,
            kind="passing_dispute",
            from_name=by_name,
            note=note,
            urgent=True,
        )
    )
    journal.log(db, patient.id, by_name, "passing_disputed", note)
    notify_circle(db, patient.id, "passing_disputed", {"name": patient.name}, "/family")


def verify_passing(db: Session, patient: Person, staff_name: str) -> None:
    """Staff confirmed the report: start everything that waited for it."""
    if patient.passing_status == "verified":
        return
    if patient.passing_status == "disputed":
        # Already started once; staff checked the dispute and stand by it.
        patient.passing_status = "verified"
        journal.log(db, patient.id, staff_name, "passing_dispute_rejected", "")
        notify_circle(db, patient.id, "passing_upheld", {"name": patient.name}, "/family")
        return
    patient.passing_status = "verified"
    patient.passing_verified_at = now()
    patient.case_steps = {**(patient.case_steps or {}), "verified": now().isoformat()}
    activate_therapy(db, patient.id)
    create_after_loss_tasks(db, patient.id, staff_name)
    db.flush()
    release_messages(db, patient.id)
    journal.log(db, patient.id, staff_name, "passing_verified", "verified")
    notify_circle(db, patient.id, "passing_verified", {"name": patient.name}, "/family")


def reverse_passing(db: Session, patient: Person, staff_name: str, note: str) -> dict[str, int]:
    """Staff verified a passing that did not happen. Locks again what waited
    for it; what people already saw or were sent cannot be taken back, so the
    counts say how much went out."""
    relocked = 0
    for m in db.scalars(
        select(LastMessage).where(
            LastMessage.patient_id == patient.id, LastMessage.released_at.is_not(None)
        )
    ):
        m.released_at = None
        relocked += 1
    cancelled = 0
    for t in db.scalars(
        select(Task).where(
            Task.patient_id == patient.id,
            Task.template_key.is_not(None),
            Task.status == "todo",
        )
    ):
        t.status = "cancelled"
        t.version += 1
        cancelled += 1
    for p in db.scalars(
        select(TherapyPlan).where(
            TherapyPlan.patient_id == patient.id,
            TherapyPlan.mode == "after_passing",
            TherapyPlan.status == "active",
        )
    ):
        p.status = "waiting_activation"
    memorial = db.get(Memorial, patient.id)
    unpublished = int(bool(memorial and memorial.published))
    if memorial is not None:
        memorial.published = False
    patient.passing_status = "none"
    patient.passing_reported_at = None
    patient.passing_verified_at = None
    patient.case_steps = {}
    journal.log(db, patient.id, staff_name, "passing_reversed", note)
    notify_circle(db, patient.id, "passing_reversed", {"name": patient.name}, "/family")
    notify(db, patient.id, "passing_reversed_to_you", {}, "/home")
    return {
        "messagesRelocked": relocked,
        "tasksCancelled": cancelled,
        "memorialUnpublished": unpublished,
    }


def renewal_reminders(db: Session) -> int:
    """Tells owners 30 and 7 days before a policy renews; each once."""
    from .models import Policy

    sent = 0
    today = now()
    for p in db.scalars(select(Policy).where(Policy.renews_on.is_not(None))):
        days = (_aware(p.renews_on) - today).days
        for mark in (30, 7):
            if 0 <= days <= mark:
                key = f"renew:{p.id}:{_aware(p.renews_on).date()}:{mark}"
                params = {"policy": p.product or p.insurer_name, "days": days}
                sent += notify(db, p.owner_id, "renewal_due", params, f"/protection/{p.id}", key)
                break
    return sent


BANGKOK = ZoneInfo("Asia/Bangkok")


def tell_appointment(db: Session, tp: TherapyPlan, lang: str) -> None:
    """The person who booked hears the therapist's answer and the date."""
    name = tp.therapist.name.get(lang, tp.therapist.name.get("th", ""))
    if tp.partner_status == "declined":
        kind, params = "appointment_declined", {"therapist": name}
    elif tp.confirmed_at is not None:
        when = f"{_aware(tp.confirmed_at).astimezone(BANGKOK):%d/%m/%Y %H:%M}"
        kind, params = "appointment_confirmed", {"therapist": name, "when": when}
    else:
        kind, params = "appointment_accepted", {"therapist": name}
    notify(db, tp.patient_id, kind, params, "/plan/therapy")
