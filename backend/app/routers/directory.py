"""Staff keep the shop and therapist directory: areas, hospitals, funeral
shops, therapists and their reviews. Removing hides a record (`active`
false) so past orders still show it."""

from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..db import get_db
from ..engine.funeral import KINDS
from ..models import Area, Hospital, Therapist, TherapistReview, Vendor, new_id
from ..schemas import CamelModel
from ..security import current_admin

router = APIRouter(prefix="/admin", tags=["admin directory"], dependencies=[Depends(current_admin)])

SPECIALTIES = {"child", "teen", "adult", "elderly", "grief", "family"}


class Bilingual(CamelModel):
    th: str = Field(min_length=1)
    en: str | None = None

    def raw(self) -> dict[str, str]:
        return {k: v for k, v in (("th", self.th), ("en", self.en)) if v}


class OptionalBilingual(CamelModel):
    th: str = ""
    en: str | None = None

    def raw(self) -> dict[str, str]:
        return {k: v for k, v in (("th", self.th), ("en", self.en)) if v}


class PlaceBody(CamelModel):
    name: Bilingual
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)


class VendorBody(CamelModel):
    kind: str
    name: Bilingual
    area: Bilingual
    detail: OptionalBilingual = OptionalBilingual()
    price: float = Field(ge=0)
    phone: str = ""
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)
    tags: list[str] = []


class TherapistBody(CamelModel):
    name: Bilingual
    title: OptionalBilingual = OptionalBilingual()
    license_no: str = Field(min_length=1)
    photo_url: str | None = None
    years_experience: int = Field(default=0, ge=0)
    current_work: OptionalBilingual = OptionalBilingual()
    bio: OptionalBilingual = OptionalBilingual()
    education: list[Bilingual] = []
    approaches: list[Bilingual] = []
    availability: OptionalBilingual = OptionalBilingual()
    specialties: list[str]
    languages: list[str] = ["th"]
    clinic: OptionalBilingual = OptionalBilingual()
    area: OptionalBilingual = OptionalBilingual()
    phone: str = ""
    price_per_session: float = Field(ge=0)
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)


class ReviewBody(CamelModel):
    author: str = Field(min_length=1, max_length=200)
    rating: int = Field(ge=1, le=5)
    text: str = Field(min_length=1, max_length=5000)


def _place_json(row: Area | Hospital) -> dict[str, Any]:
    return {"id": row.id, "name": row.name, "lat": row.lat, "lng": row.lng, "active": row.active}


def _vendor_json(v: Vendor) -> dict[str, Any]:
    return {
        "id": v.id,
        "kind": v.kind,
        "name": v.name,
        "area": v.area,
        "detail": v.detail,
        "price": v.price,
        "phone": v.phone,
        "lat": v.lat,
        "lng": v.lng,
        "tags": v.tags,
        "active": v.active,
    }


def _therapist_json(t: Therapist) -> dict[str, Any]:
    return {
        "id": t.id,
        "name": t.name,
        "title": t.title,
        "licenseNo": t.license_no,
        "photoUrl": t.photo_url,
        "yearsExperience": t.years_experience,
        "currentWork": t.current_work,
        "bio": t.bio,
        "education": t.education,
        "approaches": t.approaches,
        "availability": t.availability,
        "specialties": t.specialties,
        "languages": t.languages,
        "clinic": t.clinic,
        "area": t.area,
        "phone": t.phone,
        "pricePerSession": t.price_per_session,
        "lat": t.lat,
        "lng": t.lng,
        "active": t.active,
        "reviews": [
            {"id": r.id, "author": r.author, "rating": r.rating, "text": r.text} for r in t.reviews
        ],
    }


def _get(db: Session, model, row_id: str):
    row = db.get(model, row_id)
    if row is None:
        raise HTTPException(404, "not_found")
    return row


def _place_routes(path: str, model, prefix: str) -> None:
    @router.get(f"/{path}", name=f"list_{path}")
    def list_rows(db: Session = Depends(get_db)):
        return [_place_json(r) for r in db.scalars(select(model).order_by(model.id))]

    @router.post(f"/{path}", name=f"create_{path}", status_code=201)
    def create(body: PlaceBody, db: Session = Depends(get_db)):
        row = model(id=new_id(prefix), name=body.name.raw(), lat=body.lat, lng=body.lng)
        db.add(row)
        db.commit()
        return _place_json(row)

    @router.put(f"/{path}/{{row_id}}", name=f"update_{path}")
    def update(row_id: str, body: PlaceBody, db: Session = Depends(get_db)):
        row = _get(db, model, row_id)
        row.name, row.lat, row.lng, row.active = body.name.raw(), body.lat, body.lng, True
        db.commit()
        return _place_json(row)

    @router.delete(f"/{path}/{{row_id}}", name=f"remove_{path}", status_code=204)
    def remove(row_id: str, db: Session = Depends(get_db)):
        _get(db, model, row_id).active = False
        db.commit()


_place_routes("areas", Area, "area")
_place_routes("hospitals", Hospital, "hosp")


def _apply_vendor(v: Vendor, body: VendorBody) -> None:
    if body.kind not in KINDS:
        raise HTTPException(422, "unknown_kind")
    v.kind = body.kind
    v.name = body.name.raw()
    v.area = body.area.raw()
    v.detail = body.detail.raw()
    v.price = body.price
    v.phone = body.phone.strip()
    v.lat, v.lng = body.lat, body.lng
    v.tags = sorted({t.strip().lower() for t in body.tags if t.strip()})
    v.active = True


@router.get("/vendors")
def list_vendors(db: Session = Depends(get_db)):
    return [_vendor_json(v) for v in db.scalars(select(Vendor).order_by(Vendor.kind, Vendor.id))]


@router.post("/vendors", status_code=201)
def create_vendor(body: VendorBody, db: Session = Depends(get_db)):
    v = Vendor(id=new_id("v"))
    _apply_vendor(v, body)
    db.add(v)
    db.commit()
    return _vendor_json(v)


@router.put("/vendors/{vendor_id}")
def update_vendor(vendor_id: str, body: VendorBody, db: Session = Depends(get_db)):
    v = _get(db, Vendor, vendor_id)
    _apply_vendor(v, body)
    db.commit()
    return _vendor_json(v)


@router.delete("/vendors/{vendor_id}", status_code=204)
def remove_vendor(vendor_id: str, db: Session = Depends(get_db)):
    _get(db, Vendor, vendor_id).active = False
    db.commit()


def _apply_therapist(t: Therapist, body: TherapistBody) -> None:
    unknown = set(body.specialties) - SPECIALTIES
    if unknown or not body.specialties:
        raise HTTPException(422, "unknown_specialty")
    t.name = body.name.raw()
    t.title = body.title.raw()
    t.license_no = body.license_no.strip()
    t.photo_url = body.photo_url
    t.years_experience = body.years_experience
    t.current_work = body.current_work.raw()
    t.bio = body.bio.raw()
    t.education = [e.raw() for e in body.education]
    t.approaches = [a.raw() for a in body.approaches]
    t.availability = body.availability.raw()
    t.specialties = sorted(set(body.specialties))
    t.languages = sorted(set(body.languages))
    t.clinic = body.clinic.raw()
    t.area = body.area.raw()
    t.phone = body.phone.strip()
    t.price_per_session = body.price_per_session
    t.lat, t.lng = body.lat, body.lng
    t.active = True


@router.get("/therapists")
def list_therapists(db: Session = Depends(get_db)):
    return [_therapist_json(t) for t in db.scalars(select(Therapist).order_by(Therapist.id))]


@router.post("/therapists", status_code=201)
def create_therapist(body: TherapistBody, db: Session = Depends(get_db)):
    t = Therapist(id=new_id("th"))
    _apply_therapist(t, body)
    db.add(t)
    db.commit()
    return _therapist_json(t)


@router.put("/therapists/{therapist_id}")
def update_therapist(therapist_id: str, body: TherapistBody, db: Session = Depends(get_db)):
    t = _get(db, Therapist, therapist_id)
    _apply_therapist(t, body)
    db.commit()
    return _therapist_json(t)


@router.delete("/therapists/{therapist_id}", status_code=204)
def remove_therapist(therapist_id: str, db: Session = Depends(get_db)):
    _get(db, Therapist, therapist_id).active = False
    db.commit()


@router.post("/therapists/{therapist_id}/reviews", status_code=201)
def add_review(therapist_id: str, body: ReviewBody, db: Session = Depends(get_db)):
    t = _get(db, Therapist, therapist_id)
    t.reviews.append(
        TherapistReview(id=new_id("rv"), author=body.author, rating=body.rating, text=body.text)
    )
    db.commit()
    return _therapist_json(t)


@router.delete("/therapists/{therapist_id}/reviews/{review_id}", status_code=204)
def remove_review(therapist_id: str, review_id: str, db: Session = Depends(get_db)):
    r = db.get(TherapistReview, review_id)
    if r is None or r.therapist_id != therapist_id:
        raise HTTPException(404, "not_found")
    db.delete(r)
    db.commit()
