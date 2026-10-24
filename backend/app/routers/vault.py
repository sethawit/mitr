"""LifeVault: documents (encrypted at rest), an inventory of policies,
accounts and assets with instructions, and last messages."""

from datetime import datetime

from fastapi import APIRouter, Depends, Form, Header, HTTPException, UploadFile
from fastapi.responses import Response
from pydantic import Field
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from .. import journal, scan, serialize, storage
from ..access import (
    Viewer,
    audience_of,
    can_see,
    current_viewer,
    in_audience,
    may,
    require,
    shares_between,
)
from ..config import get_settings
from ..crypto import decrypt, encrypt, encrypt_text
from ..db import get_db
from ..journal import audit
from ..models import FamilyMember, LastMessage, Person, VaultFile, VaultItem, new_id, now
from ..notify import notify
from ..schemas import CamelModel
from ..security import require_step_up
from ..services import released

router = APIRouter(prefix="/me", tags=["lifevault"])

FILE_CATEGORIES = {"identity", "insurance", "property", "bank", "medical", "other"}
ITEM_KINDS = {"insurance", "bank", "property", "vehicle", "investment", "digital", "other"}
RELEASES = {"now", "after_passing"}
AUDIENCES = {"private", "selected", "circle"}


class FilePatch(CamelModel):
    category: str | None = None
    release: str | None = None
    note: str | None = Field(default=None, max_length=2000)
    audience: str | None = None
    # Family member ids; required, and only used, when audience is "selected".
    shared_with: list[str] | None = None


class ItemBody(CamelModel):
    kind: str
    title: str = Field(min_length=1, max_length=300)
    provider: str = Field(default="", max_length=300)
    reference: str = Field(default="", max_length=300)
    instructions: str = Field(default="", max_length=5000)
    release: str = "after_passing"


class MessageBody(CamelModel):
    recipients: str = Field(min_length=1, max_length=500)
    body: str = Field(min_length=1, max_length=20000)
    recipient_member_ids: list[str] = []
    deliver: str = "after_passing"
    deliver_on: datetime | None = None


def _visible(viewer: Viewer, patient: Person, release: str) -> bool:
    return viewer.is_self or released(patient, release)


# ---------------------------------------------------------------- documents


@router.get("/files")
def list_files(viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    patient = db.get(Person, viewer.subject_id)
    files = db.scalars(
        select(VaultFile)
        .where(VaultFile.patient_id == viewer.subject_id)
        .order_by(VaultFile.uploaded_at)
    )
    return [
        serialize.vault_file(f, viewer.is_self)
        for f in files
        if in_audience(viewer, f) and _visible(viewer, patient, f.release)
    ]


@router.post("/files")
async def upload_file(
    file: UploadFile,
    category: str = Form("other"),
    release: str = Form("after_passing"),
    viewer: Viewer = Depends(may("documents")),
    db: Session = Depends(get_db),
):
    if category not in FILE_CATEGORIES or release not in RELEASES:
        raise HTTPException(422, "unknown_category_or_release")
    limit = get_settings().max_upload_mb * 1024 * 1024
    data = await file.read(limit + 1)
    if len(data) > limit:
        raise HTTPException(413, "file_too_large")
    kind = storage.sniff(data)
    if kind is None:
        raise HTTPException(415, "unsupported_file_type")
    try:
        if scan.is_infected(data):
            raise HTTPException(422, "file_infected")
    except scan.ScanUnavailable as e:
        raise HTTPException(503, "scan_unavailable") from e
    used = db.scalar(
        select(func.coalesce(func.sum(VaultFile.size_bytes), 0)).where(
            VaultFile.patient_id == viewer.subject_id
        )
    )
    if used + len(data) > get_settings().max_storage_mb * 1024 * 1024:
        raise HTTPException(413, "storage_full")
    f = VaultFile(
        id=new_id("file"),
        patient_id=viewer.subject_id,
        name=(file.filename or "file")[:300],
        size_bytes=len(data),
        storage_key="",
        category=category,
        release=release,
        content_type=kind,
    )
    # A coordinator adding a file for the owner can open it; nobody else can
    # until the owner says so.
    if viewer.member is not None:
        f.audience, f.shared_with = "selected", [viewer.member.id]
    f.storage_key = f"{viewer.subject_id}/{f.id}"
    storage.save(f.storage_key, encrypt(data))
    db.add(f)
    journal.log(db, viewer.subject_id, viewer.name, "file_added", f.name)
    db.commit()
    return serialize.vault_file(f, viewer.is_self)


def _file(db: Session, file_id: str, viewer: Viewer) -> VaultFile:
    """A file outside the caller's audience does not exist for them."""
    f = db.get(VaultFile, file_id)
    if f is None or f.patient_id != viewer.subject_id or not in_audience(viewer, f):
        raise HTTPException(404, "unknown_file")
    return f


@router.get("/files/{file_id}/content")
def download_file(
    file_id: str, viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)
):
    f = _file(db, file_id, viewer)
    if not _visible(viewer, db.get(Person, viewer.subject_id), f.release):
        raise HTTPException(403, "not_released_yet")
    audit(db, viewer.account.id, "file_download", viewer.subject_id, f.id)
    db.commit()
    return Response(
        decrypt(storage.load(f.storage_key)),
        media_type=f.content_type,
        headers={
            "Content-Disposition": f'attachment; filename="{f.id}"',
            "X-Content-Type-Options": "nosniff",
        },
    )


def _reach(db: Session, f: VaultFile) -> set[str]:
    """The family members who can open [f] now, invited or joined."""
    if f.audience == "selected":
        return set(f.shared_with)
    if f.audience == "circle":
        return {
            m.id
            for m in db.scalars(select(FamilyMember).where(FamilyMember.patient_id == f.patient_id))
            if m.person_id and "documents" in shares_between(db, f.patient_id, m.person_id)
        }
    return set()


@router.patch("/files/{file_id}")
def update_file(
    file_id: str,
    body: FilePatch,
    viewer: Viewer = Depends(may("documents")),
    reauth: str | None = Header(default=None, alias="X-Reauth"),
    db: Session = Depends(get_db),
):
    f = _file(db, file_id, viewer)
    patient = db.get(Person, f.patient_id)
    before = _reach(db, f) if released(patient, f.release) else set()
    if body.category is not None:
        if body.category not in FILE_CATEGORIES:
            raise HTTPException(422, "unknown_category")
        f.category = body.category
    if body.release is not None:
        if body.release not in RELEASES:
            raise HTTPException(422, "release")
        require(viewer, "sharing")
        f.release = body.release
    if body.note is not None:
        f.note = body.note.strip() or None
    if body.audience is not None or body.shared_with is not None:
        _set_audience(db, f, viewer, body)
    # Letting more people open it asks for the password again; the session
    # is rolled back if this refuses.
    if released(patient, f.release) and _reach(db, f) - before:
        require_step_up(viewer.account, reauth)
    db.commit()
    return serialize.vault_file(f, viewer.is_self)


def _set_audience(db: Session, f: VaultFile, viewer: Viewer, body: FilePatch) -> None:
    require(viewer, "sharing")
    audience = body.audience or f.audience
    if audience not in AUDIENCES:
        raise HTTPException(422, "unknown_audience")
    chosen: list[str] = []
    if audience == "selected":
        chosen = sorted(set(body.shared_with if body.shared_with is not None else f.shared_with))
        known = set(
            db.scalars(
                select(FamilyMember.id).where(
                    FamilyMember.patient_id == f.patient_id, FamilyMember.id.in_(chosen)
                )
            )
        )
        if not chosen or known != set(chosen):
            raise HTTPException(422, "choose_members")
    if (audience, chosen) != (f.audience, sorted(f.shared_with)):
        before = audience_of(db, f)
        f.audience, f.shared_with = audience, chosen
        audit(db, viewer.account.id, f"file_audience_{audience}", f.patient_id, f.id)
        # The notice names the owner, not the file: its title may be private.
        if released(db.get(Person, f.patient_id), f.release):
            for person in audience_of(db, f) - before:
                notify(
                    db,
                    person,
                    "file_shared",
                    {"owner": viewer.name},
                    f"/care/vault?for={f.patient_id}",
                )


@router.delete("/files/{file_id}", status_code=204)
def delete_file(
    file_id: str, viewer: Viewer = Depends(may("documents")), db: Session = Depends(get_db)
):
    f = _file(db, file_id, viewer)
    storage.delete(f.storage_key)
    db.delete(f)
    db.commit()


# ---------------------------------------------------------------- inventory


@router.get("/vault")
def list_items(viewer: Viewer = Depends(can_see("vault")), db: Session = Depends(get_db)):
    patient = db.get(Person, viewer.subject_id)
    rows = [
        v
        for v in db.scalars(
            select(VaultItem)
            .where(VaultItem.patient_id == viewer.subject_id)
            .order_by(VaultItem.kind, VaultItem.title)
        )
        if _visible(viewer, patient, v.release)
    ]
    if rows and not viewer.is_self:
        audit(db, viewer.account.id, "vault_read", viewer.subject_id)
        db.commit()
    return [serialize.vault_item(v, show_reference=True) for v in rows]


def _apply(v: VaultItem, body: ItemBody) -> None:
    if body.kind not in ITEM_KINDS or body.release not in RELEASES:
        raise HTTPException(422, "unknown_kind_or_release")
    v.kind = body.kind
    v.title = body.title.strip()
    v.provider = body.provider.strip()
    v.reference_enc = encrypt_text(body.reference.strip())
    v.instructions = body.instructions.strip()
    v.release = body.release
    v.updated_at = now()


@router.post("/vault")
def create_item(
    body: ItemBody, viewer: Viewer = Depends(may("vault")), db: Session = Depends(get_db)
):
    # An entry opened to the circle now is a sharing choice, so the owner's.
    if body.release != "after_passing":
        require(viewer, "sharing")
    v = VaultItem(id=new_id("vi"), patient_id=viewer.subject_id)
    _apply(v, body)
    db.add(v)
    journal.log(db, viewer.subject_id, viewer.name, "vault_item_added", v.title)
    db.commit()
    return serialize.vault_item(v, show_reference=True)


def _item(db: Session, item_id: str, patient_id: str) -> VaultItem:
    v = db.get(VaultItem, item_id)
    if v is None or v.patient_id != patient_id:
        raise HTTPException(404, "unknown_item")
    return v


@router.put("/vault/{item_id}")
def update_item(
    item_id: str,
    body: ItemBody,
    viewer: Viewer = Depends(may("vault")),
    db: Session = Depends(get_db),
):
    v = _item(db, item_id, viewer.subject_id)
    # Adding an entry is managing the vault; holding back or opening up one
    # already there is the owner's choice.
    if body.release != v.release:
        require(viewer, "sharing")
    _apply(v, body)
    db.commit()
    return serialize.vault_item(v, show_reference=True)


@router.delete("/vault/{item_id}", status_code=204)
def delete_item(
    item_id: str, viewer: Viewer = Depends(may("vault")), db: Session = Depends(get_db)
):
    db.delete(_item(db, item_id, viewer.subject_id))
    db.commit()


# ------------------------------------------------------------ last messages


@router.get("/messages")
def list_messages(viewer: Viewer = Depends(may("messages")), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(LastMessage)
        .where(LastMessage.patient_id == viewer.subject_id)
        .order_by(LastMessage.updated_at)
    )
    return [serialize.last_message(m) for m in rows]


def _apply_message(db: Session, m: LastMessage, body: MessageBody, patient_id: str) -> None:
    if body.deliver not in ("after_passing", "date"):
        raise HTTPException(422, "unknown_delivery")
    if body.deliver == "date" and body.deliver_on is None:
        raise HTTPException(422, "date_required")
    ids = sorted(set(body.recipient_member_ids))
    if ids:
        found = db.scalars(
            select(FamilyMember.id).where(
                FamilyMember.id.in_(ids), FamilyMember.patient_id == patient_id
            )
        )
        if set(found) != set(ids):
            raise HTTPException(422, "unknown_recipient")
    m.recipients = body.recipients.strip()
    m.body = body.body.strip()
    m.recipient_member_ids = ids
    m.deliver = body.deliver
    m.deliver_on = body.deliver_on if body.deliver == "date" else None
    m.updated_at = now()


@router.post("/messages")
def create_message(
    body: MessageBody, viewer: Viewer = Depends(may("messages")), db: Session = Depends(get_db)
):
    m = LastMessage(id=new_id("msg"), patient_id=viewer.subject_id, recipients="", body="")
    _apply_message(db, m, body, viewer.subject_id)
    db.add(m)
    db.commit()
    return serialize.last_message(m)


def _own_message(db: Session, message_id: str, patient_id: str) -> LastMessage:
    m = db.get(LastMessage, message_id)
    if m is None or m.patient_id != patient_id:
        raise HTTPException(404, "unknown_message")
    return m


@router.put("/messages/{message_id}")
def update_message(
    message_id: str,
    body: MessageBody,
    viewer: Viewer = Depends(may("messages")),
    db: Session = Depends(get_db),
):
    m = _own_message(db, message_id, viewer.subject_id)
    _apply_message(db, m, body, viewer.subject_id)
    db.commit()
    return serialize.last_message(m)


@router.delete("/messages/{message_id}", status_code=204)
def delete_message(
    message_id: str, viewer: Viewer = Depends(may("messages")), db: Session = Depends(get_db)
):
    db.delete(_own_message(db, message_id, viewer.subject_id))
    db.commit()
