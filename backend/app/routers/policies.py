"""The insurance vault: policies, beneficiaries and renewal dates."""

from datetime import datetime
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field, model_validator
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..access import Viewer, can_see, current_owner
from ..crypto import decrypt_text, encrypt_text
from ..db import get_db
from ..insurers import BY_ID, INSURERS
from ..journal import audit
from ..models import Account, Beneficiary, Policy, VaultFile, new_id, now
from ..schemas import CamelModel
from ..serialize import iso

router = APIRouter(tags=["policies"])

KINDS = {"life", "health", "critical_illness", "accident", "other"}
FREQUENCIES = {"monthly", "quarterly", "yearly", "single"}


class BeneficiaryBody(CamelModel):
    name: str = Field(min_length=1, max_length=200)
    relationship: str = Field(default="", max_length=60)
    share: int = Field(ge=0, le=100)
    person_id: str | None = None


class PolicyBody(CamelModel):
    insurer_id: str | None = None
    insurer_name: str = Field(default="", max_length=200)
    product: str = Field(default="", max_length=200)
    kind: str
    number: str = Field(default="", max_length=100)
    insured_name: str = Field(default="", max_length=200)
    coverage: int = Field(default=0, ge=0)
    premium: int = Field(default=0, ge=0)
    frequency: str = "yearly"
    starts_on: datetime | None = None
    renews_on: datetime | None = None
    notes: str = Field(default="", max_length=5000)
    claim_instructions: str = Field(default="", max_length=5000)
    file_ids: list[str] = []
    beneficiaries: list[BeneficiaryBody] = []

    @model_validator(mode="after")
    def check(self):
        if self.kind not in KINDS or self.frequency not in FREQUENCIES:
            raise ValueError("unknown_kind_or_frequency")
        if self.insurer_id and self.insurer_id not in BY_ID:
            raise ValueError("unknown_insurer")
        if not (self.insurer_id or self.insurer_name.strip()):
            raise ValueError("insurer_required")
        if sum(b.share for b in self.beneficiaries) > 100:
            raise ValueError("shares_over_100")
        return self


def policy_json(p: Policy, show_number: bool) -> dict[str, Any]:
    insurer = BY_ID.get(p.insurer_id or "")
    return {
        "id": p.id,
        "ownerId": p.owner_id,
        "insurerId": p.insurer_id,
        "insurerName": p.insurer_name,
        "claimContact": {"phone": insurer["claimPhone"], "email": insurer["claimEmail"]}
        if insurer
        else None,
        "product": p.product,
        "kind": p.kind,
        "number": decrypt_text(p.number_enc) if show_number and p.number_enc else "",
        "insuredName": p.insured_name,
        "coverage": p.coverage,
        "premium": p.premium,
        "frequency": p.frequency,
        "startsOn": iso(p.starts_on),
        "renewsOn": iso(p.renews_on),
        "notes": p.notes,
        "claimInstructions": p.claim_instructions,
        "fileIds": p.file_ids,
        "needsReview": p.needs_review,
        "beneficiaries": [
            {
                "name": b.name,
                "relationship": b.relationship,
                "share": b.share,
                "personId": b.person_id,
            }
            for b in p.beneficiaries
        ],
        "updatedAt": iso(p.updated_at),
    }


def _apply(db: Session, p: Policy, body: PolicyBody) -> None:
    owned = set(db.scalars(select(VaultFile.id).where(VaultFile.patient_id == p.owner_id)))
    if not set(body.file_ids) <= owned:
        raise HTTPException(422, "unknown_file")
    p.insurer_id = body.insurer_id
    p.insurer_name = (
        BY_ID[body.insurer_id]["name"] if body.insurer_id else body.insurer_name.strip()
    )
    p.product = body.product
    p.kind = body.kind
    p.number_enc = encrypt_text(body.number) if body.number else ""
    p.insured_name = body.insured_name
    p.coverage = body.coverage
    p.premium = body.premium
    p.frequency = body.frequency
    p.starts_on = body.starts_on
    p.renews_on = body.renews_on
    p.notes = body.notes
    p.claim_instructions = body.claim_instructions
    p.file_ids = body.file_ids
    # Saving is the owner checking it.
    p.needs_review = False
    p.updated_at = now()
    p.beneficiaries = [
        Beneficiary(id=new_id("ben"), position=i, **b.model_dump())
        for i, b in enumerate(body.beneficiaries)
    ]


def _own(db: Session, policy_id: str, account: Account) -> Policy:
    p = db.get(Policy, policy_id)
    if p is None or p.owner_id != account.person_id:
        raise HTTPException(404, "policy_not_found")
    return p


@router.get("/insurers")
def insurers():
    return INSURERS


@router.get("/me/policies")
def list_policies(viewer: Viewer = Depends(can_see("policies")), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(Policy).where(Policy.owner_id == viewer.subject_id).order_by(Policy.renews_on)
    )
    return [policy_json(p, show_number=True) for p in rows]


@router.post("/me/policies", status_code=201)
def add_policy(
    body: PolicyBody, account: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    p = Policy(id=new_id("pol"), owner_id=account.person_id, insurer_name="", kind=body.kind)
    _apply(db, p, body)
    db.add(p)
    audit(db, account.id, "policy_added", p.id)
    db.commit()
    return policy_json(p, show_number=True)


@router.put("/me/policies/{policy_id}")
def update_policy(
    policy_id: str,
    body: PolicyBody,
    account: Account = Depends(current_owner),
    db: Session = Depends(get_db),
):
    p = _own(db, policy_id, account)
    _apply(db, p, body)
    db.commit()
    return policy_json(p, show_number=True)


@router.delete("/me/policies/{policy_id}", status_code=204)
def delete_policy(
    policy_id: str, account: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    db.delete(_own(db, policy_id, account))
    audit(db, account.id, "policy_deleted", policy_id)
    db.commit()
