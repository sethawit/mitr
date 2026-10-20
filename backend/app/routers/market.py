"""The marketplace: learn about a product, then ask the insurer to get in
touch, for yourself or for someone you love. Contact details reach the
insurer only with the insured person's consent. Mitr never says a policy
will be approved."""

from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from .. import consent as consents
from ..db import get_db
from ..i18n import lang_of
from ..insurers import BY_ID as INSURERS
from ..journal import audit
from ..models import Account, ConsentRecord, FamilyMember, Inquiry, Person, new_id, now
from ..notify import notify
from ..products import BY_ID as PRODUCTS
from ..products import PRODUCTS as CATALOGUE
from ..products import localized
from ..schemas import CamelModel
from ..security import current_account
from ..serialize import iso

router = APIRouter(tags=["marketplace"])

# Mock link to the insurer's own application until a partner provides one.
CONTINUE_URL = "https://insurer.example/apply?ref={id}"


class InquiryBody(CamelModel):
    product_id: str
    kind: str = "consultation"
    # A loved one's person id; empty for yourself.
    for_person_id: str | None = None
    # For yourself: you agree to share your contact details with the insurer.
    consent: bool = False
    message: str = Field(default="", max_length=2000)


class ConsentAnswer(CamelModel):
    agree: bool


def _people_i_can_ask_for(db: Session, me: str) -> set[str]:
    """Joined members of my circle, and people whose circle I belong to."""
    mine = db.scalars(
        select(FamilyMember.person_id).where(
            FamilyMember.patient_id == me, FamilyMember.person_id.is_not(None)
        )
    )
    theirs = db.scalars(select(FamilyMember.patient_id).where(FamilyMember.person_id == me))
    return set(mine) | set(theirs)


def _grant_partner_sharing(db: Session, account: Account) -> None:
    active = db.scalar(
        select(ConsentRecord.id).where(
            ConsentRecord.account_id == account.id,
            ConsentRecord.kind == "partner_sharing",
            ConsentRecord.withdrawn_at.is_(None),
        )
    )
    if active is None:
        db.add(
            ConsentRecord(
                id=new_id("cons"),
                account_id=account.id,
                kind="partner_sharing",
                version=consents.CURRENT["partner_sharing"],
            )
        )


def _send(db: Session, i: Inquiry, account: Account) -> None:
    """The insured person agreed: freeze what the insurer may see and send."""
    _grant_partner_sharing(db, account)
    i.contact = {"name": account.name, "email": account.email}
    i.consented_at = now()
    i.status = "sent"
    i.updated_at = now()
    audit(db, account.id, "inquiry_consented", i.subject_id, i.id)


def inquiry_json(db: Session, i: Inquiry, me: str, lang: str) -> dict[str, Any]:
    product = PRODUCTS.get(i.product_id)
    return {
        "id": i.id,
        "product": localized(product, lang) if product else None,
        "insurerName": INSURERS.get(i.insurer_id, {}).get("name", ""),
        "kind": i.kind,
        "status": i.status,
        "forSelf": i.subject_id == i.requester_id,
        "requesterName": db.get(Person, i.requester_id).name,
        "subjectName": db.get(Person, i.subject_id).name,
        # The insured person decides; the requester waits.
        "awaitingMyConsent": i.status == "awaiting_consent" and i.subject_id == me,
        "insurerNote": i.insurer_note,
        "policyId": i.policy_id if i.subject_id == me else None,
        "continueUrl": CONTINUE_URL.format(id=i.id)
        if i.status in ("contacted", "applying")
        else None,
        "createdAt": iso(i.created_at),
        "updatedAt": iso(i.updated_at),
    }


def _mine(db: Session, inquiry_id: str, me: str) -> Inquiry:
    i = db.get(Inquiry, inquiry_id)
    if i is None or me not in (i.requester_id, i.subject_id):
        raise HTTPException(404, "inquiry_not_found")
    return i


@router.get("/products")
def products(lang=Depends(lang_of)):
    return [localized(p, lang) for p in CATALOGUE]


@router.get("/me/inquiries")
def list_inquiries(
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    me = account.person_id
    rows = db.scalars(
        select(Inquiry)
        .where(or_(Inquiry.requester_id == me, Inquiry.subject_id == me))
        .order_by(Inquiry.created_at.desc())
    )
    return [inquiry_json(db, i, me, lang) for i in rows]


@router.post("/me/inquiries", status_code=201)
def ask(
    body: InquiryBody,
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    product = PRODUCTS.get(body.product_id)
    if product is None:
        raise HTTPException(404, "unknown_product")
    if body.kind not in ("consultation", "quote"):
        raise HTTPException(422, "unknown_kind")
    me = account.person_id
    subject = body.for_person_id or me
    if subject != me and subject not in _people_i_can_ask_for(db, me):
        raise HTTPException(403, "not_in_your_family")
    if subject == me and not body.consent:
        raise HTTPException(422, "consent_required")
    i = Inquiry(
        id=new_id("inq"),
        product_id=product["id"],
        insurer_id=product["insurerId"],
        requester_id=me,
        subject_id=subject,
        kind=body.kind,
        status="awaiting_consent",
        insurer_note="",
    )
    db.add(i)
    if subject == me:
        _send(db, i, account)
    else:
        notify(db, subject, "consent_needed", {"name": account.name}, "/market/requests")
    db.commit()
    return inquiry_json(db, i, me, lang)


@router.post("/me/inquiries/{inquiry_id}/consent")
def answer_consent(
    inquiry_id: str,
    body: ConsentAnswer,
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    me = account.person_id
    i = _mine(db, inquiry_id, me)
    if i.subject_id != me:
        raise HTTPException(403, "only_the_insured_person_consents")
    if i.status != "awaiting_consent":
        raise HTTPException(409, "already_answered")
    if body.agree:
        _send(db, i, account)
    else:
        i.status = "withdrawn"
        i.updated_at = now()
    product = PRODUCTS[i.product_id]
    notify(
        db,
        i.requester_id,
        "inquiry_status",
        {"product": product["name"].get(lang, product["name"]["th"]), "status": i.status},
        "/market/requests",
    )
    db.commit()
    return inquiry_json(db, i, me, lang)


@router.post("/me/inquiries/{inquiry_id}/withdraw")
def withdraw(
    inquiry_id: str,
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    i = _mine(db, inquiry_id, account.person_id)
    if i.status in ("issued", "declined", "withdrawn"):
        raise HTTPException(409, "already_closed")
    i.status = "withdrawn"
    i.updated_at = now()
    db.commit()
    return inquiry_json(db, i, account.person_id, lang)
