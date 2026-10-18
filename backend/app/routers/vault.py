from fastapi import APIRouter, Depends, HTTPException, UploadFile
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import serialize, storage
from ..config import get_settings
from ..db import get_db
from ..models import Account, LastMessage, VaultFile, new_id, now
from ..schemas import CamelModel
from ..security import current_patient

router = APIRouter(prefix="/me", tags=["documents"])


class MessageBody(CamelModel):
    recipients: str = Field(min_length=1, max_length=500)
    body: str = Field(min_length=1, max_length=20000)


@router.get("/files")
def list_files(me: Account = Depends(current_patient), db: Session = Depends(get_db)):
    files = db.scalars(
        select(VaultFile)
        .where(VaultFile.patient_id == me.patient_id)
        .order_by(VaultFile.uploaded_at)
    )
    return [serialize.vault_file(f) for f in files]


@router.post("/files")
async def upload_file(
    file: UploadFile, me: Account = Depends(current_patient), db: Session = Depends(get_db)
):
    limit = get_settings().max_upload_mb * 1024 * 1024
    data = await file.read(limit + 1)
    if len(data) > limit:
        raise HTTPException(413, "file_too_large")
    f = VaultFile(
        id=new_id("file"),
        patient_id=me.patient_id,
        name=(file.filename or "file")[:300],
        size_bytes=len(data),
        storage_key="",
    )
    f.storage_key = f"{me.patient_id}/{f.id}"
    storage.save(f.storage_key, data)
    db.add(f)
    db.commit()
    return serialize.vault_file(f)


@router.delete("/files/{file_id}", status_code=204)
def delete_file(
    file_id: str, me: Account = Depends(current_patient), db: Session = Depends(get_db)
):
    f = db.get(VaultFile, file_id)
    if f is None or f.patient_id != me.patient_id:
        raise HTTPException(404, "unknown_file")
    storage.delete(f.storage_key)
    db.delete(f)
    db.commit()


@router.get("/messages")
def list_messages(me: Account = Depends(current_patient), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(LastMessage)
        .where(LastMessage.patient_id == me.patient_id)
        .order_by(LastMessage.updated_at)
    )
    return [serialize.last_message(m) for m in rows]


@router.post("/messages")
def create_message(
    body: MessageBody, me: Account = Depends(current_patient), db: Session = Depends(get_db)
):
    m = LastMessage(
        id=new_id("msg"),
        patient_id=me.patient_id,
        recipients=body.recipients.strip(),
        body=body.body.strip(),
    )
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
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
):
    m = _own_message(db, message_id, me.patient_id)
    m.recipients = body.recipients.strip()
    m.body = body.body.strip()
    m.updated_at = now()
    db.commit()
    return serialize.last_message(m)


@router.delete("/messages/{message_id}", status_code=204)
def delete_message(
    message_id: str, me: Account = Depends(current_patient), db: Session = Depends(get_db)
):
    db.delete(_own_message(db, message_id, me.patient_id))
    db.commit()
