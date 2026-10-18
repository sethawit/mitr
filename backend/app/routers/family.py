from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .. import serialize
from ..db import get_db
from ..i18n import lang_of
from ..models import (
    Account,
    Area,
    FamilyMember,
    FuneralOrder,
    Patient,
    ServiceRequest,
    TherapyPlan,
    new_id,
    now,
)
from ..schemas import CamelModel
from ..security import current_account, current_patient, invite_code
from ..services import activate_therapy, vendors_by_id

router = APIRouter(prefix="/me", tags=["family"])

PATIENT_KINDS = {"lawyer", "cleaning", "organize", "passing"}


class Invite(CamelModel):
    name: str = Field(min_length=1, max_length=200)
    relation: str = Field(min_length=1, max_length=100)


class RequestBody(CamelModel):
    kind: str
    note: str | None = Field(default=None, max_length=2000)


@router.get("/family")
def list_members(me: Account = Depends(current_patient), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(FamilyMember)
        .where(FamilyMember.patient_id == me.patient_id)
        .order_by(FamilyMember.created_at)
    )
    return [serialize.member(m) for m in rows]


@router.post("/family")
def invite(body: Invite, me: Account = Depends(current_patient), db: Session = Depends(get_db)):
    for _ in range(5):
        m = FamilyMember(
            id=new_id("fm"),
            patient_id=me.patient_id,
            name=body.name.strip(),
            relation=body.relation.strip(),
            code=invite_code(),
        )
        db.add(m)
        try:
            db.commit()
            return serialize.member(m)
        except IntegrityError:
            db.rollback()
    raise HTTPException(500, "could_not_issue_code")


@router.get("/family-view")
def family_view(
    me: Account = Depends(current_account), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """Only what a family member needs on the day."""
    if me.is_patient:
        raise HTTPException(403, "family_only")
    patient = db.get(Patient, me.patient_id)
    order = db.get(FuneralOrder, me.patient_id)
    area = db.get(Area, order.area_id) if order and order.area_id else None
    origin = (area.lat, area.lng) if area else None
    picks = order.picks if order else {}
    vendors = vendors_by_id(db, list(picks.values()))

    def pick(kind: str):
        v = vendors.get(picks.get(kind, ""))
        return serialize.vendor(v, lang, origin) if v else None

    therapy = db.scalars(
        select(TherapyPlan).where(
            TherapyPlan.patient_id == me.patient_id, TherapyPlan.status != "draft"
        )
    )
    return {
        "patientName": patient.name,
        "temple": pick("temple"),
        "bodyCare": pick("coffin"),
        "paid": bool(order and order.paid_at),
        "confirmed": bool(order and order.confirmed_at),
        "passingReportedAt": serialize.iso(patient.passing_reported_at),
        "therapy": [serialize.therapy_plan(p, lang) for p in therapy],
    }


@router.post("/service-requests")
def create_request(
    body: RequestBody, me: Account = Depends(current_account), db: Session = Depends(get_db)
):
    if body.kind not in PATIENT_KINDS:
        raise HTTPException(422, "unknown_kind")
    if not me.is_patient and body.kind != "passing":
        raise HTTPException(403, "family_may_only_report_passing")
    r = ServiceRequest(
        id=new_id("req"),
        patient_id=me.patient_id,
        kind=body.kind,
        from_name=None if me.is_patient else me.name,
        note=body.note,
    )
    db.add(r)
    if body.kind == "passing":
        patient = db.get(Patient, me.patient_id)
        if patient.passing_reported_at is None:
            patient.passing_reported_at = now()
        activate_therapy(db, me.patient_id)
    db.commit()
    return serialize.service_request(r)
