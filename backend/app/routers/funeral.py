from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Request
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import serialize
from ..access import Viewer, can_see
from ..db import get_db
from ..engine import funeral as match
from ..i18n import lang_of
from ..models import Account, Area, FuneralOrder, Payment, Vendor, now
from ..payments import twoc2p
from ..schemas import CamelModel
from ..security import current_patient
from ..services import (
    confirm_funeral,
    own_payment,
    payment_ref,
    require_payments,
    settle,
    vendors_by_id,
)

router = APIRouter(tags=["funeral"])

PREF_KEYS = ("religion", "theme", "song", "food", "flowers", "coffin", "hospitalId", "budget")


class PackageBody(CamelModel):
    area_id: str
    preferences: dict[str, Any]


class SaveOrder(CamelModel):
    area_id: str
    picks: dict[str, str]
    preferences: dict[str, Any] | None = None


class StartPayment(CamelModel):
    method: str


def _area(db: Session, area_id: str | None) -> Area | None:
    return db.get(Area, area_id) if area_id else None


def _near(db: Session, area: Area, lang: str) -> list[dict[str, Any]]:
    origin = (area.lat, area.lng)
    vendors = [
        serialize.vendor(v, lang, origin) for v in db.scalars(select(Vendor).where(Vendor.active))
    ]
    return sorted(vendors, key=lambda v: v["distanceKm"])


def order_json(db: Session, patient_id: str, lang: str) -> dict[str, Any]:
    o = db.get(FuneralOrder, patient_id)
    area = _area(db, o.area_id if o else None)
    return serialize.funeral_order(
        o,
        patient_id,
        vendors_by_id(db, list(o.picks.values()) if o else []),
        lang,
        (area.lat, area.lng) if area else None,
    )


@router.get("/funeral/areas")
def list_areas(db: Session = Depends(get_db), lang=Depends(lang_of)):
    return [serialize.place(a, lang) for a in db.scalars(select(Area).where(Area.active))]


@router.get("/funeral/vendors")
def list_vendors(request: Request, area: str, db: Session = Depends(get_db), lang=Depends(lang_of)):
    a = _area(db, area)
    if a is None:
        raise HTTPException(404, "unknown_area")
    prefs = {k: request.query_params[k] for k in PREF_KEYS if k in request.query_params}
    near = _near(db, a, lang)
    return match.rank(near, prefs) if prefs else near


@router.post("/funeral/package")
def suggest_package(body: PackageBody, db: Session = Depends(get_db), lang=Depends(lang_of)):
    a = _area(db, body.area_id)
    if a is None:
        raise HTTPException(404, "unknown_area")
    return match.package(_near(db, a, lang), body.preferences)


@router.get("/me/funeral-order")
def get_order(
    viewer: Viewer = Depends(can_see("funeral")), db=Depends(get_db), lang=Depends(lang_of)
):
    return order_json(db, viewer.patient_id, lang)


@router.put("/me/funeral-order")
def save_order(
    body: SaveOrder,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    if _area(db, body.area_id) is None:
        raise HTTPException(404, "unknown_area")
    picks = {k: v for k, v in body.picks.items() if k in match.KINDS}
    found = vendors_by_id(db, list(picks.values()))
    if any(found.get(vid) is None or found[vid].kind != k for k, vid in picks.items()):
        raise HTTPException(422, "unknown_vendor")
    o = db.get(FuneralOrder, me.patient_id)
    if o and o.confirmed_at:
        raise HTTPException(403, "order_confirmed")
    if o is None:
        o = FuneralOrder(patient_id=me.patient_id)
        db.add(o)
    o.area_id = body.area_id
    o.picks = picks
    if body.preferences is not None:
        o.preferences = body.preferences
    o.updated_at = now()
    db.commit()
    return order_json(db, me.patient_id, lang)


def _ready(db: Session, patient_id: str, lang: str) -> dict[str, Any]:
    order = order_json(db, patient_id, lang)
    if order["confirmedAt"] or set(order["vendors"]) != set(match.KINDS):
        raise HTTPException(409, "order_not_ready")
    return order


@router.post("/me/funeral-order/confirm")
def confirm_order(
    me: Account = Depends(current_patient), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """With payments off: lock the order; the team calls about payment."""
    require_payments(False)
    _ready(db, me.patient_id, lang)
    confirm_funeral(db, db.get(FuneralOrder, me.patient_id))
    db.commit()
    return order_json(db, me.patient_id, lang)


@router.post("/me/funeral-order/payments")
def start_payment(
    body: StartPayment,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    require_payments(True)
    if body.method not in twoc2p.CHANNELS:
        raise HTTPException(422, "unknown_method")
    order = _ready(db, me.patient_id, lang)
    amount = sum(v["price"] for v in order["vendors"].values())
    ref = payment_ref()
    url = twoc2p.create_token(ref, amount, body.method, "Mitr funeral", lang)
    db.add(
        Payment(
            ref=ref,
            patient_id=me.patient_id,
            purpose="funeral",
            method=body.method,
            amount=amount,
            web_payment_url=url,
        )
    )
    db.commit()
    return {"ref": ref, "method": body.method, "amount": amount, "webPaymentUrl": url}


@router.get("/me/funeral-order/payments/{ref}")
def refresh_payment(
    ref: str, me: Account = Depends(current_patient), db=Depends(get_db), lang=Depends(lang_of)
):
    p = own_payment(db, ref, me.patient_id, "funeral")
    if p.status == "pending":
        settle(db, p, twoc2p.inquiry(ref, lang))
        db.commit()
    return order_json(db, me.patient_id, lang)
