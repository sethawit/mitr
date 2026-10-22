"""Database rows to the JSON shapes the Flutter app reads (camelCase)."""

from datetime import datetime
from typing import Any

from .crypto import decrypt_text
from .engine.after_loss import STEPS
from .engine.claims import ALL_STEPS as CLAIM_STEPS
from .geo import distance_km
from .i18n import pick
from .models import (
    Account,
    Activity,
    FamilyMember,
    FuneralOrder,
    LastMessage,
    ServiceRequest,
    Task,
    Therapist,
    TherapyPlan,
    VaultFile,
    VaultItem,
    Vendor,
)

_STEPS = {s.key: s for s in (*STEPS, *CLAIM_STEPS)}


def iso(d: datetime | None) -> str | None:
    return d.isoformat() if d else None


def account(a: Account) -> dict[str, Any]:
    return {
        "id": a.id,
        "email": a.email,
        "name": a.name,
        "role": a.role,
        "personId": a.person_id,
        "emailVerified": a.email_verified_at is not None,
        "patientId": a.patient_id,
        "patientName": None,
    }


def place(row: Any, lang: str) -> dict[str, Any]:
    """An area or a hospital."""
    return {"id": row.id, "name": pick(row.name, lang), "lat": row.lat, "lng": row.lng}


def vendor(v: Vendor, lang: str, origin: tuple[float, float] | None = None) -> dict[str, Any]:
    return {
        "id": v.id,
        "kind": v.kind,
        "name": pick(v.name, lang),
        "area": pick(v.area, lang),
        "price": v.price,
        "lat": v.lat,
        "lng": v.lng,
        "detail": pick(v.detail, lang) or None,
        "phone": v.phone or None,
        "distanceKm": round(distance_km(*origin, v.lat, v.lng), 2) if origin else None,
        "tags": list(v.tags),
    }


def therapist(t: Therapist, lang: str, origin: tuple[float, float] | None = None):
    ratings = [r.rating for r in t.reviews]
    return {
        "id": t.id,
        "name": pick(t.name, lang),
        "title": pick(t.title, lang),
        "licenseNo": t.license_no,
        "photoUrl": t.photo_url,
        "yearsExperience": t.years_experience,
        "currentWork": pick(t.current_work, lang),
        "bio": pick(t.bio, lang),
        "education": [pick(x, lang) for x in t.education],
        "approaches": [pick(x, lang) for x in t.approaches],
        "availability": pick(t.availability, lang),
        "rating": round(sum(ratings) / len(ratings), 1) if ratings else 0,
        "reviewCount": len(ratings),
        "sessionsDone": 0,
        "reviews": [{"author": r.author, "rating": r.rating, "text": r.text} for r in t.reviews],
        "specialties": list(t.specialties),
        "languages": list(t.languages),
        "clinic": pick(t.clinic, lang),
        "phone": t.phone,
        "pricePerSession": t.price_per_session,
        "lat": t.lat,
        "lng": t.lng,
        "distanceKm": round(distance_km(*origin, t.lat, t.lng), 2) if origin else None,
    }


def therapy_plan(p: TherapyPlan, lang: str) -> dict[str, Any]:
    return {
        "id": p.id,
        "patientId": p.patient_id,
        "therapistId": p.therapist_id,
        "need": p.need,
        "sessions": p.sessions,
        "mode": p.mode,
        "status": p.status,
        "createdAt": iso(p.created_at),
        "dates": list(p.dates),
        "therapist": therapist(p.therapist, lang),
        "paymentRef": p.payment_ref,
        "partnerStatus": p.partner_status,
        "partnerNote": p.partner_note,
        "confirmedAt": iso(p.confirmed_at),
    }


def funeral_order(
    o: FuneralOrder | None,
    patient_id: str,
    vendors: dict[str, Vendor],
    lang: str,
    origin: tuple[float, float] | None,
) -> dict[str, Any]:
    picks = dict(o.picks) if o else {}
    return {
        "patientId": patient_id,
        "areaId": o.area_id if o else None,
        "picks": picks,
        "vendors": {
            kind: vendor(vendors[vid], lang, origin)
            for kind, vid in picks.items()
            if vid in vendors
        },
        "confirmedAt": iso(o.confirmed_at) if o else None,
        "paidAt": iso(o.paid_at) if o else None,
        "paymentMethod": o.payment_method if o else None,
        "paymentRef": o.payment_ref if o else None,
        "preferences": o.preferences if o else None,
    }


def member(m: FamilyMember, with_code: bool = True) -> dict[str, Any]:
    return {
        "id": m.id,
        "patientId": m.patient_id,
        "name": m.name,
        "relation": m.relation,
        # Only the patient sees invitation codes.
        "code": m.code if with_code else "",
        "codeExpiresAt": iso(m.code_expires_at) if with_code and not m.joined else None,
        # Who joined, for the owner (e.g. to ask an insurer for them).
        "personId": m.person_id if with_code else None,
        "joined": m.joined,
        "role": m.role,
        "permissions": list(m.permissions or []),
        "createdAt": iso(m.created_at),
    }


def vault_file(f: VaultFile, show_audience: bool) -> dict[str, Any]:
    """Only the owner learns who else may open a file."""
    return {
        "id": f.id,
        "name": f.name,
        "sizeBytes": f.size_bytes,
        "uploadedAt": iso(f.uploaded_at),
        "note": f.note,
        "category": f.category,
        "release": f.release,
        "audience": f.audience if show_audience else None,
        "sharedWith": list(f.shared_with) if show_audience else [],
    }


def vault_item(v: VaultItem, show_reference: bool) -> dict[str, Any]:
    return {
        "id": v.id,
        "kind": v.kind,
        "title": v.title,
        "provider": v.provider,
        "reference": decrypt_text(v.reference_enc) if show_reference else "",
        "instructions": v.instructions,
        "release": v.release,
        "updatedAt": iso(v.updated_at),
    }


def task(t: Task, lang: str, show_place: bool = False) -> dict[str, Any]:
    step = _STEPS.get(t.template_key or "")
    return {
        "id": t.id,
        "patientId": t.patient_id,
        "title": step.title.get(lang, step.title["th"]) if step else t.title,
        "detail": step.detail.get(lang, step.detail["th"]) if step else t.detail,
        "category": t.category,
        "place": t.place if show_place else None,
        "placeHidden": bool(t.place) and not show_place,
        "assignee": t.assignee,
        "helpersNeeded": t.helpers_needed,
        "helpers": list(t.helpers or []),
        "dueOn": iso(t.due_on),
        "status": t.status,
        "version": t.version,
        "fromChecklist": step is not None,
        "createdBy": t.created_by,
        "doneBy": t.done_by,
        "doneAt": iso(t.done_at),
        "createdAt": iso(t.created_at),
    }


def activity(a: Activity) -> dict[str, Any]:
    return {"id": a.id, "actor": a.actor, "kind": a.kind, "text": a.text, "at": iso(a.at)}


def last_message(m: LastMessage) -> dict[str, Any]:
    return {
        "id": m.id,
        "recipients": m.recipients,
        "body": m.body,
        "updatedAt": iso(m.updated_at),
        "recipientMemberIds": list(m.recipient_member_ids or []),
        "deliver": m.deliver,
        "deliverOn": iso(m.deliver_on),
        "releasedAt": iso(m.released_at),
    }


def service_request(r: ServiceRequest) -> dict[str, Any]:
    return {
        "id": r.id,
        "patientId": r.patient_id,
        "kind": r.kind,
        "createdAt": iso(r.created_at),
        "note": r.note,
    }
