"""LifeVault: documents (encrypted at rest), an inventory of policies,
accounts and assets with instructions, and last messages."""

from datetime import datetime

from fastapi import APIRouter, Depends, Form, HTTPException, UploadFile
from fastapi.responses import Response
from pydantic import Field
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from .. import journal, serialize, storage
from ..access import Viewer, can_see, current_owner, manager
from ..config import get_settings
from ..crypto import decrypt, encrypt, encrypt_text
from ..db import get_db
from ..journal import audit
from ..models import Account, FamilyMember, LastMessage, Person, VaultFile, VaultItem, new_id, now
from ..schemas import CamelModel
from ..services import released

router = APIRouter(prefix="/me", tags=["lifevault"])

FILE_CATEGORIES = {"identity", "insurance", "property", "bank", "medical", "other"}
ITEM_KINDS = {"insurance", "bank", "property", "vehicle", "investment", "digital", "other"}
RELEASES = {"now", "after_passing"}


class FilePatch(CamelModel):
    category: str | None = None
    release: str | None = None
    note: str | None = Field(default=None, max_length=2000)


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
def list_files(viewer: Viewer = Depends(can_see("documents")), db: Session = Depends(get_db)):
    patient = db.get(Person, viewer.subject_id)
    files = db.scalars(
        select(VaultFile)
        .where(VaultFile.patient_id == viewer.subject_id)
        .order_by(VaultFile.uploaded_at)
    )
    return [serialize.vault_file(f) for f in files if _visible(viewer, patient, f.release)]


@router.post("/files")
async def upload_file(
    file: UploadFile,
    category: str = Form("other"),
    release: str = Form("after_passing"),
    viewer: Viewer = Depends(manager),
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
    f.storage_key = f"{viewer.subject_id}/{f.id}"
    storage.save(f.storage_key, encrypt(data))
    db.add(f)
    journal.log(db, viewer.subject_id, viewer.name, "file_added", f.name)
    db.commit()
    return serialize.vault_file(f)


def _file(db: Session, file_id: str, patient_id: str) -> VaultFile:
    f = db.get(VaultFile, file_id)
    if f is None or f.patient_id != patient_id:
        raise HTTPException(404, "unknown_file")
    return f


@router.get("/files/{file_id}/content")
def download_file(
    file_id: str, viewer: Viewer = Depends(can_see("documents")), db: Session = Depends(get_db)
):
    f = _file(db, file_id, viewer.subject_id)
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


@router.patch("/files/{file_id}")
def update_file(
    file_id: str, body: FilePatch, viewer: Viewer = Depends(manager), db: Session = Depends(get_db)
):
    f = _file(db, file_id, viewer.subject_id)
    if body.category is not None:
        if body.category not in FILE_CATEGORIES:
            raise HTTPException(422, "unknown_category")
        f.category = body.category
    if body.release is not None:
        if body.release not in RELEASES or not viewer.is_self:
            raise HTTPException(422 if body.release not in RELEASES else 403, "release")
        f.release = body.release
    if body.note is not None:
        f.note = body.note.strip() or None
    db.commit()
    return serialize.vault_file(f)


@router.delete("/files/{file_id}", status_code=204)
def delete_file(file_id: str, viewer: Viewer = Depends(manager), db: Session = Depends(get_db)):
    f = _file(db, file_id, viewer.subject_id)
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
    body: ItemBody, me: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    v = VaultItem(id=new_id("vi"), patient_id=me.patient_id)
    _apply(v, body)
    db.add(v)
    journal.log(db, me.patient_id, me.name, "vault_item_added", v.title)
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
    me: Account = Depends(current_owner),
    db: Session = Depends(get_db),
):
    v = _item(db, item_id, me.patient_id)
    _apply(v, body)
    db.commit()
    return serialize.vault_item(v, show_reference=True)


@router.delete("/vault/{item_id}", status_code=204)
def delete_item(item_id: str, me: Account = Depends(current_owner), db: Session = Depends(get_db)):
    db.delete(_item(db, item_id, me.patient_id))
    db.commit()


# ------------------------------------------------------------ last messages


@router.get("/messages")
def list_messages(me: Account = Depends(current_owner), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(LastMessage)
        .where(LastMessage.patient_id == me.patient_id)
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
    body: MessageBody, me: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    m = LastMessage(id=new_id("msg"), patient_id=me.patient_id, recipients="", body="")
    _apply_message(db, m, body, me.patient_id)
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
    me: Account = Depends(current_owner),
    db: Session = Depends(get_db),
):
    m = _own_message(db, message_id, me.patient_id)
    _apply_message(db, m, body, me.patient_id)
    db.commit()
    return serialize.last_message(m)


@router.delete("/messages/{message_id}", status_code=204)
def delete_message(
    message_id: str, me: Account = Depends(current_owner), db: Session = Depends(get_db)
):
    db.delete(_own_message(db, message_id, me.patient_id))
    db.commit()
