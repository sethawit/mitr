"""Claims assistance: the documents to gather, who does what, and where the
claim stands. The family submits to the insurer; Mitr keeps them organised."""

from datetime import timedelta
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import journal, serialize
from ..access import Viewer, can_see
from ..db import get_db
from ..engine.claims import CHECKLISTS
from ..i18n import lang_of
from ..insurers import BY_ID
from ..models import ClaimCase, Policy, Task, new_id, now
from ..notify import notify
from ..schemas import CamelModel
from ..serialize import iso

router = APIRouter(prefix="/me/claims", tags=["claims"])

STATUSES = {"preparing", "submitted", "more_documents", "paid", "declined", "closed"}


class ClaimStart(CamelModel):
    policy_id: str
    kind: str
    notes: str = Field(default="", max_length=5000)


class ClaimPatch(CamelModel):
    status: str | None = None
    notes: str | None = Field(default=None, max_length=5000)


def claim_json(db: Session, c: ClaimCase, lang: str) -> dict[str, Any]:
    policy = db.get(Policy, c.policy_id)
    insurer = BY_ID.get(policy.insurer_id or "")
    tasks = [t for t in (db.get(Task, i) for i in c.task_ids) if t is not None]
    return {
        "id": c.id,
        "policyId": c.policy_id,
        "policyName": policy.product or policy.insurer_name,
        "insurerName": policy.insurer_name,
        "claimContact": {"phone": insurer["claimPhone"], "email": insurer["claimEmail"]}
        if insurer
        else None,
        "claimInstructions": policy.claim_instructions,
        "claimantName": c.claimant_name,
        "kind": c.kind,
        "status": c.status,
        "notes": c.notes,
        "helpRequested": c.help_requested_at is not None,
        "tasks": [serialize.task(t, lang) for t in tasks],
        "createdAt": iso(c.created_at),
        "updatedAt": iso(c.updated_at),
    }


def _case(db: Session, claim_id: str, viewer: Viewer) -> ClaimCase:
    c = db.get(ClaimCase, claim_id)
    if c is None or c.owner_id != viewer.subject_id:
        raise HTTPException(404, "claim_not_found")
    return c


def _tell(db: Session, c: ClaimCase, viewer: Viewer, policy_name: str) -> None:
    """The owner and the claimant hear of changes they did not make."""
    for pid in {c.owner_id, c.claimant_id} - {viewer.person_id}:
        notify(db, pid, "claim_update", {"policy": policy_name, "status": c.status}, "/claims")


@router.get("")
def list_claims(
    viewer: Viewer = Depends(can_see("policies")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    rows = db.scalars(
        select(ClaimCase)
        .where(ClaimCase.owner_id == viewer.subject_id)
        .order_by(ClaimCase.created_at.desc())
    )
    return [claim_json(db, c, lang) for c in rows]


@router.post("", status_code=201)
def start_claim(
    body: ClaimStart,
    viewer: Viewer = Depends(can_see("policies")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """The owner or someone they share policies with (often a beneficiary,
    after a death) starts a claim; its checklist becomes family tasks."""
    if body.kind not in CHECKLISTS:
        raise HTTPException(422, "unknown_claim_kind")
    policy = db.get(Policy, body.policy_id)
    if policy is None or policy.owner_id != viewer.subject_id:
        raise HTTPException(404, "policy_not_found")
    assignee = "patient" if viewer.is_self else (viewer.member.id if viewer.member else None)
    tasks = []
    for step in CHECKLISTS[body.kind]:
        t = Task(
            id=new_id("task"),
            patient_id=policy.owner_id,
            title=step.title.get(lang, step.title["th"]),
            detail=step.detail.get(lang, step.detail["th"]),
            category="claim",
            assignee=assignee,
            due_on=now() + timedelta(days=step.due_days),
            template_key=step.key,
            created_by=viewer.name,
        )
        db.add(t)
        tasks.append(t)
    c = ClaimCase(
        id=new_id("clm"),
        policy_id=policy.id,
        owner_id=policy.owner_id,
        claimant_id=viewer.person_id,
        claimant_name=viewer.name,
        kind=body.kind,
        status="preparing",
        notes=body.notes,
        task_ids=[t.id for t in tasks],
    )
    db.add(c)
    name = policy.product or policy.insurer_name
    journal.log(db, policy.owner_id, viewer.name, "claim_started", name)
    _tell(db, c, viewer, name)
    db.commit()
    return claim_json(db, c, lang)


@router.patch("/{claim_id}")
def update_claim(
    claim_id: str,
    body: ClaimPatch,
    viewer: Viewer = Depends(can_see("policies")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    c = _case(db, claim_id, viewer)
    if not (viewer.is_self or viewer.person_id == c.claimant_id):
        raise HTTPException(403, "owner_or_claimant_only")
    if body.status is not None:
        if body.status not in STATUSES:
            raise HTTPException(422, "unknown_status")
        c.status = body.status
    if body.notes is not None:
        c.notes = body.notes
    c.updated_at = now()
    policy = db.get(Policy, c.policy_id)
    if body.status is not None:
        _tell(db, c, viewer, policy.product or policy.insurer_name)
    db.commit()
    return claim_json(db, c, lang)


@router.post("/{claim_id}/help")
def ask_for_help(
    claim_id: str,
    viewer: Viewer = Depends(can_see("policies")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """Puts the claim on the Mitr team's list in the console."""
    c = _case(db, claim_id, viewer)
    c.help_requested_at = c.help_requested_at or now()
    journal.log(db, c.owner_id, viewer.name, "claim_help", c.kind)
    db.commit()
    return claim_json(db, c, lang)
