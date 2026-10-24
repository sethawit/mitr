"""Database tables.

Display text that staff enter for shops, therapists, areas and hospitals is
stored as `{"th": ..., "en": ...}` (`Bilingual`); the API returns the
caller's language, falling back to Thai.
"""

import secrets
from datetime import UTC, datetime
from typing import Any

from sqlalchemy import (
    Boolean,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    String,
    Text,
    UniqueConstraint,
    false,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .db import Base, Json

Bilingual = dict[str, str]


def now() -> datetime:
    return datetime.now(UTC)


def new_id(prefix: str) -> str:
    return f"{prefix}_{secrets.token_hex(8)}"


class Person(Base):
    """Someone Mitr knows about, with or without an account. Every record
    (plan, documents, policies, orders) belongs to a person; the column that
    points here is called `patient_id` for historical reasons."""

    __tablename__ = "patients"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    name: Mapped[str] = mapped_column(String(200))
    age: Mapped[int | None] = mapped_column(Integer)
    passing_reported_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # none | reported | under_review | verified | disputed. Only staff
    # verify; nothing irreversible starts on a report alone, and everything
    # that waits for "verified" pauses again while it is disputed.
    passing_status: Mapped[str] = mapped_column(String(20), default="none")
    passing_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The case after a verified passing: step key -> ISO time it was done.
    case_steps: Mapped[dict[str, str]] = mapped_column(Json, default=dict)
    # When the person last went to the official e-Living Will site from Mitr.
    # Mitr cannot see what they did there.
    living_will_opened_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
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
    # Kept for accounts made before email codes; new accounts leave them empty.
    security_question: Mapped[str] = mapped_column(String(40), default="")
    answer_hash: Mapped[str] = mapped_column(String(200), default="")
    email_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # Bumped by "sign out everywhere"; tokens carry it and older ones stop working.
    token_version: Mapped[int] = mapped_column(Integer, default=0)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    org_id: Mapped[str | None] = mapped_column(String(40), index=True)

    patient: Mapped[Person] = relationship()

    @property
    def is_patient(self) -> bool:
        return self.role == "patient"

    @property
    def person_id(self) -> str:
        """The person this account is; their own records hang off it."""
        return self.patient_id


class FamilyMember(Base):
    """A member of someone's family circle (`patient_id` is the circle's owner).
    Starts as an invitation; `person_id` is set once someone joins with the code."""

    __tablename__ = "family_members"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    patient_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    name: Mapped[str] = mapped_column(String(200))
    relation: Mapped[str] = mapped_column(String(100))
    code: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    # A code stops working after this; the owner can issue a new one.
    code_expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The owner withdrew the invitation before anyone joined. The row stays
    # for the journal; the code never works again.
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    account_id: Mapped[str | None] = mapped_column(ForeignKey("accounts.id"))
    person_id: Mapped[str | None] = mapped_column(ForeignKey("patients.id"), index=True)
    # coordinator | member. One coordinator leads the family's work.
    role: Mapped[str] = mapped_column(String(20), default="member")
    # The shares granted when they join (plan, documents, vault, funeral,
    # therapy, tasks, legacy); after that the `shares` table is the truth.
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
    # A saved draft, by the patient or their coordinator, that only the
    # patient's approval turns into `wishes`. Partners never read it.
    wishes_draft: Mapped[dict[str, list[str]] | None] = mapped_column(Json)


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
    # The first appointment, confirmed by the therapist or the Mitr team.
    confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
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
    # pending | paid | refund_due (paid twice), then what staff recorded after
    # checking 2C2P: refunded | expired (never charged) | disputed (chargeback).
    status: Mapped[str] = mapped_column(String(20), default="pending")
    web_payment_url: Mapped[str | None] = mapped_column(String(1000))
    provider_code: Mapped[str | None] = mapped_column(String(20))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    paid_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The last staff change: why, and when.
    staff_note: Mapped[str | None] = mapped_column(String(2000))
    resolved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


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
    # Who besides the owner may open it: nobody (private), the members named
    # in shared_with (selected), or everyone given "documents" access (circle).
    audience: Mapped[str] = mapped_column(String(20), default="private", server_default="private")
    shared_with: Mapped[list[str]] = mapped_column(Json, default=list)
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
    # The staff member handling it.
    assigned_to: Mapped[str | None] = mapped_column(ForeignKey("admin_users.id"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    updated_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    patient: Mapped[Person] = relationship()
    therapy_plan: Mapped[TherapyPlan | None] = relationship()


class AdminUser(Base):
    __tablename__ = "admin_users"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(200))
    password_hash: Mapped[str] = mapped_column(String(200))
    # admin: everything. agent: requests and chats, only their own or
    # unassigned work.
    role: Mapped[str] = mapped_column(String(10), default="admin", server_default="admin")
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
    # Help requests: transport | meals | errands | visiting | paperwork | other.
    # Older tasks: care | funeral | admin | legacy | claim.
    category: Mapped[str] = mapped_column(String(20), default="other")
    # Where, if anywhere. Shown only to whoever takes it on and to managers.
    place: Mapped[str] = mapped_column(String(300), default="", server_default="")
    # A family member id, "patient", or None for unassigned.
    assignee: Mapped[str | None] = mapped_column(String(40))
    # A request that needs several people (a meal rota, moving house) has
    # more than one place to fill; then `helpers` holds who took one, and
    # `assignee` stays None.
    helpers_needed: Mapped[int] = mapped_column(Integer, default=1, server_default="1")
    helpers: Mapped[list[str]] = mapped_column(Json, default=list)
    due_on: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(String(10), default="todo")  # todo | done | cancelled
    # Bumped on every change, so an edit made from a stale copy is refused.
    version: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    # The after-loss template it came from, so it is created once.
    template_key: Mapped[str | None] = mapped_column(String(60))
    created_by: Mapped[str] = mapped_column(String(200), default="")
    # Who asked, so they hear when someone takes it on.
    created_by_person: Mapped[str | None] = mapped_column(ForeignKey("patients.id"))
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


class MetricEvent(Base):
    """A step in the help loop, for the pilot's numbers. Ids and a time
    only: no names, titles, places or text."""

    __tablename__ = "metric_events"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    # help_request_created | help_request_claimed | help_request_completed
    name: Mapped[str] = mapped_column(String(40))
    patient_id: Mapped[str] = mapped_column(String(40), index=True)
    ref: Mapped[str] = mapped_column(String(40))
    # Done by someone other than the person who asked.
    by_other: Mapped[bool] = mapped_column(Boolean, default=False)
    # Demo or test data, left out of every number.
    demo: Mapped[bool] = mapped_column(Boolean, default=False)
    at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now, index=True)


class Share(Base):
    """The owner lets one viewer see one category of their records. Nothing
    else grants access: not a relationship, not being a beneficiary."""

    __tablename__ = "shares"
    __table_args__ = (UniqueConstraint("owner_id", "viewer_id", "category"),)

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    owner_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    viewer_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    category: Mapped[str] = mapped_column(String(20))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class EmailCode(Base):
    """A one-time code sent by email (to verify an address or reset a password)."""

    __tablename__ = "email_codes"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    email: Mapped[str] = mapped_column(String(320), index=True)
    purpose: Mapped[str] = mapped_column(String(20))  # verify | reset
    code_hash: Mapped[str] = mapped_column(String(100))
    attempts: Mapped[int] = mapped_column(Integer, default=0)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    used_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class OutboxEmail(Base):
    """Every email Mitr sends, and whether SMTP has delivered it (see
    `mailer`). Without SMTP this is the only delivery."""

    __tablename__ = "outbox"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    to: Mapped[str] = mapped_column(String(320), index=True)
    subject: Mapped[str] = mapped_column(String(300))
    body: Mapped[str] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now, index=True)
    sent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    claimed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    attempts: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    last_error: Mapped[str | None] = mapped_column(String(500))


class ConsentRecord(Base):
    """What someone agreed to, which version, and when they withdrew."""

    __tablename__ = "consents"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    account_id: Mapped[str] = mapped_column(ForeignKey("accounts.id"), index=True)
    # terms | privacy | marketing | partner_sharing
    kind: Mapped[str] = mapped_column(String(30))
    version: Mapped[str] = mapped_column(String(20))
    granted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    withdrawn_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class Notification(Base):
    """Something a person should know. Stored as a kind and parameters so it
    reads in the language of whoever opens it."""

    __tablename__ = "notifications"
    __table_args__ = (UniqueConstraint("person_id", "dedupe_key"),)

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    person_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    kind: Mapped[str] = mapped_column(String(40))
    params: Mapped[dict[str, Any]] = mapped_column(Json, default=dict)
    # Where the app opens it, e.g. "/care/tasks" or "/insurance/pol_…".
    link: Mapped[str | None] = mapped_column(String(300))
    # Set for reminders a job may create again, so each is sent once.
    dedupe_key: Mapped[str | None] = mapped_column(String(120))
    read_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now, index=True)


class Policy(Base):
    """An insurance policy the person holds or pays for."""

    __tablename__ = "policies"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    owner_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    # Who is covered: the owner unless named otherwise (a child, a parent).
    insured_name: Mapped[str] = mapped_column(String(200), default="")
    insured_person_id: Mapped[str | None] = mapped_column(ForeignKey("patients.id"))
    insurer_id: Mapped[str | None] = mapped_column(String(40))
    insurer_name: Mapped[str] = mapped_column(String(200))
    product: Mapped[str] = mapped_column(String(200), default="")
    # life | health | critical_illness | accident | other
    kind: Mapped[str] = mapped_column(String(20))
    number_enc: Mapped[str] = mapped_column(Text, default="")
    coverage: Mapped[int] = mapped_column(Integer, default=0)
    premium: Mapped[int] = mapped_column(Integer, default=0)
    # monthly | quarterly | yearly | single
    frequency: Mapped[str] = mapped_column(String(12), default="yearly")
    starts_on: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    renews_on: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    notes: Mapped[str] = mapped_column(Text, default="")
    claim_instructions: Mapped[str] = mapped_column(Text, default="")
    file_ids: Mapped[list[str]] = mapped_column(Json, default=list)
    # Added by an insurer through Mitr; the owner checks and confirms it.
    needs_review: Mapped[bool] = mapped_column(Boolean, default=False, server_default=false())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)

    beneficiaries: Mapped[list["Beneficiary"]] = relationship(
        cascade="all, delete-orphan", order_by="Beneficiary.position"
    )


class Beneficiary(Base):
    """Who receives a policy's benefit. Naming someone never gives them access."""

    __tablename__ = "beneficiaries"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    policy_id: Mapped[str] = mapped_column(ForeignKey("policies.id"), index=True)
    position: Mapped[int] = mapped_column(Integer, default=0)
    name: Mapped[str] = mapped_column(String(200))
    relationship: Mapped[str] = mapped_column(String(60), default="")
    share: Mapped[int] = mapped_column(Integer, default=0)
    person_id: Mapped[str | None] = mapped_column(ForeignKey("patients.id"))


class ClaimCase(Base):
    """A claim the family is preparing on one policy. The status is what the
    family records; Mitr never submits to the insurer."""

    __tablename__ = "claim_cases"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    policy_id: Mapped[str] = mapped_column(ForeignKey("policies.id"), index=True)
    # The policy owner: the claim lives with their records.
    owner_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    claimant_id: Mapped[str] = mapped_column(ForeignKey("patients.id"))
    claimant_name: Mapped[str] = mapped_column(String(200))
    # death | illness | accident | hospital
    kind: Mapped[str] = mapped_column(String(20))
    # preparing | submitted | more_documents | paid | declined | closed
    status: Mapped[str] = mapped_column(String(20), default="preparing")
    notes: Mapped[str] = mapped_column(Text, default="")
    task_ids: Mapped[list[str]] = mapped_column(Json, default=list)
    # The family asked the Mitr team for help with it.
    help_requested_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class Inquiry(Base):
    """Someone asked an insurer about a product, for themselves or for a
    loved one. It reaches the insurer only once the insured person consents."""

    __tablename__ = "inquiries"

    id: Mapped[str] = mapped_column(String(40), primary_key=True)
    product_id: Mapped[str] = mapped_column(String(40))
    insurer_id: Mapped[str] = mapped_column(String(40), index=True)
    requester_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    # Who would be insured: the requester, or a loved one.
    subject_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), index=True)
    # consultation | quote
    kind: Mapped[str] = mapped_column(String(20), default="consultation")
    # awaiting_consent | sent | contacted | applying | issued | declined | withdrawn
    status: Mapped[str] = mapped_column(String(20), default="sent")
    # What the insured person agreed the insurer may see, frozen at consent.
    contact: Mapped[dict[str, Any]] = mapped_column(Json, default=dict)
    consented_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    insurer_note: Mapped[str] = mapped_column(Text, default="")
    policy_id: Mapped[str | None] = mapped_column(ForeignKey("policies.id"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)


class ProtectionGoals(Base):
    """What the person would want to protect if something unexpected
    happened, with the amounts they entered themselves."""

    __tablename__ = "protection_goals"

    person_id: Mapped[str] = mapped_column(ForeignKey("patients.id"), primary_key=True)
    # [{"kind": debts|income|education|funeral|medical|other, "amount": int, "note": str}]
    goals: Mapped[list[dict[str, Any]]] = mapped_column(Json, default=list)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now)
