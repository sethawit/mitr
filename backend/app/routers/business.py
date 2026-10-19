"""Mitr for Business: an API for insurers, hospitals, employers and care
organisations. They enrol people, see aggregate outcomes for reporting and
billing, and never see any person's plan, documents or wishes.

Authenticate with `X-Api-Key: <key>` (issued once in the team console).
"""

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from ..db import get_db
from ..journal import audit
from ..models import Enrollment, Organization, new_id
from ..schemas import CamelModel
from ..security import hash_api_key, invite_code
from ..serialize import iso
from .admin import org_stats

router = APIRouter(prefix="/business/v1", tags=["business"])


def current_org(
    x_api_key: str | None = Header(default=None), db: Session = Depends(get_db)
) -> Organization:
    if not x_api_key:
        raise HTTPException(401, "api_key_required")
    org = db.scalar(
        select(Organization).where(Organization.api_key_hash == hash_api_key(x_api_key))
    )
    if org is None:
        raise HTTPException(401, "invalid_api_key")
    return org


class EnrollBody(CamelModel):
    external_ref: str = Field(default="", max_length=200)


def _enrollment(e: Enrollment) -> dict:
    return {
        "id": e.id,
        "code": e.code,
        "externalRef": e.external_ref,
        "joined": e.account_id is not None,
        "createdAt": iso(e.created_at),
    }


@router.get("/organization")
def organization(org: Organization = Depends(current_org)):
    return {"id": org.id, "name": org.name, "kind": org.kind, "joinCode": org.join_code}


@router.post("/enrollments", status_code=201)
def enroll(
    body: EnrollBody, org: Organization = Depends(current_org), db: Session = Depends(get_db)
):
    """A personal code to hand to one person (by letter, SMS or the partner's own app).
    `externalRef` is the organisation's own id for them; Mitr does not need a name."""
    for _ in range(5):
        e = Enrollment(
            id=new_id("enr"),
            org_id=org.id,
            code=invite_code().replace("MITR-", "CARE-"),
            external_ref=body.external_ref.strip(),
        )
        db.add(e)
        try:
            db.flush()
        except IntegrityError:
            db.rollback()
            continue
        audit(db, f"org:{org.id}", "enrollment_created", target=e.id)
        db.commit()
        return _enrollment(e)
    raise HTTPException(500, "could_not_issue_code")


@router.get("/enrollments")
def enrollments(org: Organization = Depends(current_org), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(Enrollment).where(Enrollment.org_id == org.id).order_by(Enrollment.created_at)
    )
    return [_enrollment(e) for e in rows]


@router.get("/report")
def report(org: Organization = Depends(current_org), db: Session = Depends(get_db)):
    """Aggregate outcomes for the organisation's covered members."""
    return {"organization": org.name, **org_stats(db, org.id)}
