"""The insurer's side of the partner portal: leads that consented to be
contacted, their status, and pilot counts. Insurers see only the contact
details the insured person agreed to share; never plans or documents."""

from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..db import get_db
from ..insurers import BY_ID as INSURERS
from ..journal import audit
from ..models import Inquiry, PartnerUser, Policy, new_id, now
from ..notify import notify
from ..products import BY_ID as PRODUCTS
from ..schemas import CamelModel
from ..security import current_partner
from ..serialize import iso

router = APIRouter(prefix="/partner/insurer", tags=["insurer"])

LEAD_STATUSES = {"contacted", "applying", "issued", "declined", "withdrawn"}


class LeadUpdate(CamelModel):
    status: str
    note: str = Field(default="", max_length=2000)
    # When issued: what the insurer issued, for the owner to check.
    policy_number: str = Field(default="", max_length=100)
    coverage: int = Field(default=0, ge=0)
    premium: int = Field(default=0, ge=0)


def insurer_partner(p: PartnerUser = Depends(current_partner)) -> PartnerUser:
    if p.shop_id not in INSURERS:
        raise HTTPException(403, "insurers_only")
    return p


def lead_json(i: Inquiry) -> dict[str, Any]:
    product = PRODUCTS.get(i.product_id, {})
    return {
        "id": i.id,
        "productId": i.product_id,
        "productName": product.get("name", {}),
        "category": product.get("category"),
        "kind": i.kind,
        "forSelf": i.subject_id == i.requester_id,
        "contact": i.contact,
        "status": i.status,
        "note": i.insurer_note,
        "consentedAt": iso(i.consented_at),
        "updatedAt": iso(i.updated_at),
    }


def _leads(db: Session, insurer_id: str):
    # Nothing reaches the insurer before consent.
    return db.scalars(
        select(Inquiry)
        .where(Inquiry.insurer_id == insurer_id, Inquiry.consented_at.is_not(None))
        .order_by(Inquiry.consented_at.desc())
    )


@router.get("/leads")
def leads(p: PartnerUser = Depends(insurer_partner), db: Session = Depends(get_db)):
    return [lead_json(i) for i in _leads(db, p.shop_id)]


@router.patch("/leads/{lead_id}")
def update_lead(
    lead_id: str,
    body: LeadUpdate,
    p: PartnerUser = Depends(insurer_partner),
    db: Session = Depends(get_db),
):
    i = db.get(Inquiry, lead_id)
    if i is None or i.insurer_id != p.shop_id or i.consented_at is None:
        raise HTTPException(404, "lead_not_found")
    if body.status not in LEAD_STATUSES:
        raise HTTPException(422, "unknown_status")
    if i.status in ("issued", "declined", "withdrawn"):
        raise HTTPException(409, "already_closed")
    product = PRODUCTS[i.product_id]
    i.status = body.status
    i.insurer_note = body.note
    i.updated_at = now()
    if body.status == "issued":
        from ..crypto import encrypt_text

        policy = Policy(
            id=new_id("pol"),
            owner_id=i.subject_id,
            insurer_id=i.insurer_id,
            insurer_name=INSURERS[i.insurer_id]["name"],
            product=product["name"]["en"],
            kind=product["category"],
            number_enc=encrypt_text(body.policy_number) if body.policy_number else "",
            coverage=body.coverage,
            premium=body.premium,
            frequency="yearly",
            needs_review=True,
            file_ids=[],
        )
        db.add(policy)
        # No relationship tells the session to insert the policy first.
        db.flush()
        i.policy_id = policy.id
    audit(db, p.id, f"lead_{body.status}", i.subject_id, i.id)
    params = {"product": product["name"]["th"], "status": body.status}
    for pid in {i.requester_id, i.subject_id}:
        notify(db, pid, "inquiry_status", params, "/market/requests")
    db.commit()
    return lead_json(i)


@router.get("/metrics")
def metrics(p: PartnerUser = Depends(insurer_partner), db: Session = Depends(get_db)):
    """Pilot counts only."""
    rows = list(_leads(db, p.shop_id))
    return {
        "inquiries": len(rows),
        "handoffs": sum(i.status in ("contacted", "applying", "issued") for i in rows),
        "issued": sum(i.status == "issued" for i in rows),
    }
