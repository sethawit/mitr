"""Database tables.

Display text that staff enter for shops, therapists, areas and hospitals is
stored as `{"th": ..., "en": ...}` (`Bilingual`); the API returns the
caller's language, falling back to Thai.
"""

import secrets
from datetime import UTC, datetime
from typing import Any

from sqlalchemy import Boolean, DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .db import Base, Json

Bilingual = dict[str, str]


def now() -> datetime:
    return datetime.now(UTC)


def new_id(prefix: str) -> str:
    return f"{prefix}_{secrets.token_hex(8)}"


class Patient(Base):
    """The person a plan belongs to. Family accounts point at one."""

    __tablename__ = "patients"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[str] = mapped_column(String(200))
    age: Mapped[int | None] = mapped_column(Integer)
    passing_reported_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # none | reported | verified. Only staff verify; nothing irreversible
    # starts on a report alone.
    passing_status: Mapped[str] = mapped_column(String(20), default="none")
    passing_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The case after a verified passing: step key -> ISO time it was done.
    case_steps: Mapped[dict[str, str]] = mapped_column(Json, default=dict)
    care_manager_id: Mapped[str | None] = mapped_column(String(40))
    urgent: Mapped[bool] = mapped_column(Boolean, default=False)
    org_id: Mapped[str | None] = mapped_column(String(40), index=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Account(Base):
    __tablename__ = "accounts"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(200))
    role: Mapped[str] = mapped_column(String(20))  # patient | family
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    password_hash: Mapped[str] = mapped_column(String(200))
    security_question: Mapped[str] = mapped_column(String(40))
    answer_hash: Mapped[str] = mapped_column(String(200))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    org_id: Mapped[str | None] = mapped_column(String(40), index=True)

    patient: Mapped[Patient] = relationship()

    @property
    def is_patient(self) -> bool:
        return self.role == "patient"


class FamilyMember(Base):
    """An invitation from a patient; `joined` once someone signs up with it."""

    __tablename__ = "family_members"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    name: Mapped[str] = mapped_column(String(200))
    relation: Mapped[str] = mapped_column(String(100))
    code: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    account_id: Mapped[str | None] = mapped_column(ForeignKey("accounts.id"))
    # coordinator | member. One coordinator leads the family's work.
    role: Mapped[str] = mapped_column(String(20), default="member")
    # What this person may see: plan, documents, vault, funeral, therapy,
    # tasks, legacy. A coordinator sees everything.
    permissions: Mapped[list[str]] = mapped_column(Json, default=lambda: ["funeral", "tasks"])
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)

    @property
    def joined(self) -> bool:
        return self.account_id is not None


class Plan(Base):
    """The answers a plan is built from; items are rebuilt per language."""

    __tablename__ = "plans"

    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), primary_key=True)
    answers: Mapped[list[dict[str, Any]]] = mapped_column(Json)
    done: Mapped[list[str]] = mapped_column(Json, default=list)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    # Wishes in the patient's own terms, drafted by the coordinator AI and
    # approved by the patient: {"care": [...], "funeral": [...], ...}.
    wishes: Mapped[dict[str, list[str]] | None] = mapped_column(Json)
    wishes_approved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class Area(Base):
    __tablename__ = "areas"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[Bilingual] = mapped_column(Json)
    lat: Mapped[float] = mapped_column(Float)
    lng: Mapped[float] = mapped_column(Float)
    active: Mapped[bool] = mapped_column(Boolean, default=True)


class Hospital(Base):
    __tablename__ = "hospitals"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[Bilingual] = mapped_column(Json)
    lat: Mapped[float] = mapped_column(Float)
    lng: Mapped[float] = mapped_column(Float)
    active: Mapped[bool] = mapped_column(Boolean, default=True)


class Vendor(Base):
    """A funeral shop: place of worship, coffin and body care, flowers, food."""

    __tablename__ = "vendors"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    kind: Mapped[str] = mapped_column(String(20), index=True)  # temple|coffin|flower|food
    name: Mapped[Bilingual] = mapped_column(Json)
    area: Mapped[Bilingual] = mapped_column(Json)
    detail: Mapped[Bilingual] = mapped_column(Json, default=dict)
    price: Mapped[float] = mapped_column(Float)
    phone: Mapped[str] = mapped_column(String(40), default="")
    lat: Mapped[float] = mapped_column(Float)
    lng: Mapped[float] = mapped_column(Float)
    tags: Mapped[list[str]] = mapped_column(Json, default=list)
    # What the package includes: [{"name", "price"}], kept by the shop.
    items: Mapped[list[dict[str, Any]]] = mapped_column(Json, default=list)
    availability: Mapped[str] = mapped_column(Text, default="")
    verified: Mapped[bool] = mapped_column(Boolean, default=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True)


class Therapist(Base):
    __tablename__ = "therapists"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[Bilingual] = mapped_column(Json)
    title: Mapped[Bilingual] = mapped_column(Json, default=dict)
    license_no: Mapped[str] = mapped_column(String(60))
    photo_url: Mapped[str | None] = mapped_column(String(500))
    years_experience: Mapped[int] = mapped_column(Integer, default=0)
    current_work: Mapped[Bilingual] = mapped_column(Json, default=dict)
    bio: Mapped[Bilingual] = mapped_column(Json, default=dict)
    education: Mapped[list[Bilingual]] = mapped_column(Json, default=list)
    approaches: Mapped[list[Bilingual]] = mapped_column(Json, default=list)
    availability: Mapped[Bilingual] = mapped_column(Json, default=dict)
    specialties: Mapped[list[str]] = mapped_column(Json, default=list)
    languages: Mapped[list[str]] = mapped_column(Json, default=list)
    clinic: Mapped[Bilingual] = mapped_column(Json, default=dict)
    area: Mapped[Bilingual] = mapped_column(Json, default=dict)
    phone: Mapped[str] = mapped_column(String(40), default="")
    price_per_session: Mapped[float] = mapped_column(Float)
    lat: Mapped[float] = mapped_column(Float)
    lng: Mapped[float] = mapped_column(Float)
    verified: Mapped[bool] = mapped_column(Boolean, default=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True)

    reviews: Mapped[list["TherapistReview"]] = relationship(
        order_by="TherapistReview.created_at.desc()", cascade="all, delete-orphan"
    )


class TherapistReview(Base):
    __tablename__ = "therapist_reviews"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    therapist_id: Mapped[str] = mapped_column(ForeignKey("therapists.id"), index=True)
    author: Mapped[str] = mapped_column(String(200))
    rating: Mapped[int] = mapped_column(Integer)
    text: Mapped[str] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class FuneralOrder(Base):
    __tablename__ = "funeral_orders"

    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), primary_key=True)
    area_id: Mapped[str | None] = mapped_column(ForeignKey("areas.id"))
    picks: Mapped[dict[str, str]] = mapped_column(Json, default=dict)
    # Each shop's answer: kind -> {"status": pending|accepted|declined, "note", "at"}.
    confirmations: Mapped[dict[str, dict[str, Any]]] = mapped_column(Json, default=dict)
    preferences: Mapped[dict[str, Any] | None] = mapped_column(Json)
    # Set when the patient confirms (or pays); the order is locked from then.
    confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    paid_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    payment_method: Mapped[str | None] = mapped_column(String(20))
    payment_ref: Mapped[str | None] = mapped_column(String(40))
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class TherapyPlan(Base):
    __tablename__ = "therapy_plans"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    therapist_id: Mapped[str] = mapped_column(ForeignKey("therapists.id"))
    need: Mapped[dict[str, Any]] = mapped_column(Json)
    sessions: Mapped[int] = mapped_column(Integer)
    mode: Mapped[str] = mapped_column(String(20))  # now | after_passing
    # draft | scheduled | waiting_activation | active
    status: Mapped[str] = mapped_column(String(30), default="draft")
    dates: Mapped[list[str]] = mapped_column(Json, default=list)
    payment_ref: Mapped[str | None] = mapped_column(String(40))
    # The therapist's answer: pending | accepted | declined.
    partner_status: Mapped[str] = mapped_column(String(20), default="pending")
    partner_note: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)

    therapist: Mapped[Therapist] = relationship()


class Payment(Base):
    """One 2C2P payment; `ref` is the invoice number sent to 2C2P."""

    __tablename__ = "payments"

    ref: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    purpose: Mapped[str] = mapped_column(String(20))  # funeral | therapy
    therapy_plan_id: Mapped[str | None] = mapped_column(ForeignKey("therapy_plans.id"))
    method: Mapped[str] = mapped_column(String(20))  # card | promptpay
    amount: Mapped[float] = mapped_column(Float)
    status: Mapped[str] = mapped_column(String(20), default="pending")  # pending|paid|failed
    web_payment_url: Mapped[str | None] = mapped_column(String(1000))
    provider_code: Mapped[str | None] = mapped_column(String(20))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    paid_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class VaultFile(Base):
    __tablename__ = "vault_files"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    name: Mapped[str] = mapped_column(String(300))
    size_bytes: Mapped[int] = mapped_column(Integer)
    storage_key: Mapped[str] = mapped_column(String(300))
    note: Mapped[str | None] = mapped_column(Text)
    # identity | insurance | property | bank | medical | other
    category: Mapped[str] = mapped_column(String(20), default="other")
    # now | after_passing: when family members with access may open it.
    release: Mapped[str] = mapped_column(String(20), default="after_passing")
    content_type: Mapped[str] = mapped_column(String(120), default="application/octet-stream")
    uploaded_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class LastMessage(Base):
    __tablename__ = "last_messages"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    recipients: Mapped[str] = mapped_column(Text)
    body: Mapped[str] = mapped_column(Text)
    # Family members (ids) who receive it once the passing is verified.
    recipient_member_ids: Mapped[list[str]] = mapped_column(Json, default=list)
    # after_passing | date (deliver_on, but never before the passing is verified)
    deliver: Mapped[str] = mapped_column(String(20), default="after_passing")
    deliver_on: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    released_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class ServiceRequest(Base):
    """Something the team acts on. Patients and families create `passing`,
    `lawyer`, `cleaning` and `organize`; paid orders create `funeral_order`
    and `therapy`."""

    __tablename__ = "service_requests"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    kind: Mapped[str] = mapped_column(String(20), index=True)
    status: Mapped[str] = mapped_column(String(20), default="new")  # new|in_progress|done
    from_name: Mapped[str | None] = mapped_column(String(200))
    urgent: Mapped[bool] = mapped_column(Boolean, default=False)
    note: Mapped[str | None] = mapped_column(Text)
    therapy_plan_id: Mapped[str | None] = mapped_column(ForeignKey("therapy_plans.id"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)

    patient: Mapped[Patient] = relationship()
    therapy_plan: Mapped[TherapyPlan | None] = relationship()


class AdminUser(Base):
    __tablename__ = "admin_users"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(200))
    password_hash: Mapped[str] = mapped_column(String(200))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class ShopMessage(Base):
    """Staff chat with a shop or therapist (`shop_id` is a vendor or therapist id)."""

    __tablename__ = "shop_messages"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    shop_id: Mapped[str] = mapped_column(String(40), index=True)
    sender: Mapped[str] = mapped_column(String(10))  # admin | shop
    text: Mapped[str] = mapped_column(Text)
    request_id: Mapped[str | None] = mapped_column(ForeignKey("service_requests.id"))
    read: Mapped[bool] = mapped_column(Boolean, default=False)
    at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Task(Base):
    """Work the family shares: from the plan, the after-loss checklist, or added by hand."""

    __tablename__ = "tasks"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    title: Mapped[str] = mapped_column(String(300))
    detail: Mapped[str] = mapped_column(Text, default="")
    # care | funeral | admin | legacy | other
    category: Mapped[str] = mapped_column(String(20), default="other")
    # A family member id, "patient", or None for unassigned.
    assignee: Mapped[str | None] = mapped_column(String(40))
    due_on: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(String(10), default="todo")  # todo | done
    # The after-loss template it came from, so it is created once.
    template_key: Mapped[str | None] = mapped_column(String(60))
    created_by: Mapped[str] = mapped_column(String(200), default="")
    done_by: Mapped[str | None] = mapped_column(String(200))
    done_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Activity(Base):
    """What happened on a family's plan, newest first in the feed."""

    __tablename__ = "activity"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    actor: Mapped[str] = mapped_column(String(200))
    kind: Mapped[str] = mapped_column(String(40))
    text: Mapped[str] = mapped_column(Text)
    at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now, index=True)


class VaultItem(Base):
    """An entry in LifeVault: a policy, an account, an asset, with instructions."""

    __tablename__ = "vault_items"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    # insurance | bank | property | vehicle | investment | digital | other
    kind: Mapped[str] = mapped_column(String(20))
    title: Mapped[str] = mapped_column(String(300))
    provider: Mapped[str] = mapped_column(String(300), default="")
    # Policy or account number; stored encrypted.
    reference_enc: Mapped[str] = mapped_column(Text, default="")
    instructions: Mapped[str] = mapped_column(Text, default="")
    release: Mapped[str] = mapped_column(String(20), default="after_passing")
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Memorial(Base):
    """A private remembrance page; public only when the family publishes it."""

    __tablename__ = "memorials"

    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), primary_key=True)
    slug: Mapped[str] = mapped_column(String(40), unique=True, index=True)
    title: Mapped[str] = mapped_column(String(300), default="")
    story: Mapped[str] = mapped_column(Text, default="")
    published: Mapped[bool] = mapped_column(Boolean, default=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Memory(Base):
    __tablename__ = "memories"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    author: Mapped[str] = mapped_column(String(200))
    text: Mapped[str] = mapped_column(Text)
    at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class PartnerUser(Base):
    """A login for a funeral shop or a therapist (`shop_id` = vendor or therapist id)."""

    __tablename__ = "partner_users"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(200))
    shop_id: Mapped[str] = mapped_column(String(40), index=True)
    password_hash: Mapped[str] = mapped_column(String(200))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Organization(Base):
    """An insurer, hospital, employer or care organisation offering Mitr to its people."""

    __tablename__ = "organizations"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[str] = mapped_column(String(300))
    kind: Mapped[str] = mapped_column(String(20))  # insurer|hospital|employer|care
    # Shown once; only a hash is kept.
    api_key_hash: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    # Anyone with this code joins as a covered member.
    join_code: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Enrollment(Base):
    """A personal invitation an organisation issued through the API."""

    __tablename__ = "enrollments"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    org_id: Mapped[str] = mapped_column(ForeignKey("organizations.id"), index=True)
    code: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    external_ref: Mapped[str] = mapped_column(String(200), default="")
    account_id: Mapped[str | None] = mapped_column(ForeignKey("accounts.id"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class AuditEvent(Base):
    """Who read or changed sensitive records."""

    __tablename__ = "audit_events"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    actor: Mapped[str] = mapped_column(String(100))  # acc_… | adm_… | partner_… | org_…
    action: Mapped[str] = mapped_column(String(60))
    patient_id: Mapped[str | None] = mapped_column(String(40), index=True)
    target: Mapped[str | None] = mapped_column(String(100))
    at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now, index=True)
