"""Legacy & Remembrance: messages released to the people they were written
for, a private memorial page the family may publish, and shared memories."""

import secrets

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import journal, serialize
from ..access import Viewer, can_see, current_viewer, may
from ..db import get_db
from ..models import LastMessage, Memorial, Memory, Person, new_id, now
from ..schemas import CamelModel
from ..services import release_messages

router = APIRouter(tags=["legacy"])


class MemorialBody(CamelModel):
    title: str = Field(default="", max_length=300)
    story: str = Field(default="", max_length=20000)
    published: bool = False


class MemoryBody(CamelModel):
    text: str = Field(min_length=1, max_length=5000)


@router.get("/me/legacy/messages")
def my_messages(viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    """Messages the patient left for this family member, once released."""
    if viewer.member is None:
        return []
    if release_messages(db, viewer.subject_id):
        db.commit()
    rows = db.scalars(
        select(LastMessage).where(
            LastMessage.patient_id == viewer.subject_id, LastMessage.released_at.is_not(None)
        )
    )
    return [
        {"id": m.id, "body": m.body, "releasedAt": serialize.iso(m.released_at)}
        for m in rows
        if viewer.member.id in (m.recipient_member_ids or [])
    ]


def _memorial(db: Session, patient_id: str) -> Memorial:
    m = db.get(Memorial, patient_id)
    if m is None:
        patient = db.get(Person, patient_id)
        m = Memorial(patient_id=patient_id, slug=secrets.token_urlsafe(9), title=patient.name)
        db.add(m)
        db.flush()
    return m


def _memorial_json(m: Memorial, memories: list[Memory]) -> dict:
    return {
        "slug": m.slug,
        "title": m.title,
        "story": m.story,
        "published": m.published,
        "memories": [
            {"id": x.id, "author": x.author, "text": x.text, "at": serialize.iso(x.at)}
            for x in memories
        ],
    }


def _memories(db: Session, patient_id: str) -> list[Memory]:
    return list(
        db.scalars(select(Memory).where(Memory.patient_id == patient_id).order_by(Memory.at))
    )


@router.get("/me/memorial")
def get_memorial(viewer: Viewer = Depends(can_see("legacy")), db: Session = Depends(get_db)):
    m = _memorial(db, viewer.subject_id)
    db.commit()
    return _memorial_json(m, _memories(db, viewer.subject_id))


@router.put("/me/memorial")
def update_memorial(
    body: MemorialBody, viewer: Viewer = Depends(may("memorial")), db: Session = Depends(get_db)
):
    m = _memorial(db, viewer.subject_id)
    if body.published and db.get(Person, viewer.subject_id).passing_status != "verified":
        raise HTTPException(409, "publish_after_passing_only")
    m.title = body.title.strip()
    m.story = body.story.strip()
    if body.published and not m.published:
        journal.log(db, viewer.subject_id, viewer.name, "memorial_published", "")
    m.published = body.published
    m.updated_at = now()
    db.commit()
    return _memorial_json(m, _memories(db, viewer.subject_id))


@router.post("/me/memories")
def add_memory(
    body: MemoryBody, viewer: Viewer = Depends(can_see("legacy")), db: Session = Depends(get_db)
):
    x = Memory(
        id=new_id("mem"), patient_id=viewer.subject_id, author=viewer.name, text=body.text.strip()
    )
    db.add(x)
    db.commit()
    return {"id": x.id, "author": x.author, "text": x.text, "at": serialize.iso(x.at)}


@router.delete("/me/memories/{memory_id}", status_code=204)
def remove_memory(
    memory_id: str, viewer: Viewer = Depends(can_see("legacy")), db: Session = Depends(get_db)
):
    x = db.get(Memory, memory_id)
    if x is None or x.patient_id != viewer.subject_id:
        raise HTTPException(404, "unknown_memory")
    if not viewer.manages and x.author != viewer.name:
        raise HTTPException(403, "own_memories_only")
    db.delete(x)
    db.commit()


@router.get("/memorials/{slug}")
def public_memorial(slug: str, db: Session = Depends(get_db)):
    """Anyone with the link, once the family published it."""
    m = db.scalar(select(Memorial).where(Memorial.slug == slug))
    if m is None or not m.published:
        raise HTTPException(404, "not_found")
    data = _memorial_json(m, _memories(db, m.patient_id))
    data.pop("published")
    return data
