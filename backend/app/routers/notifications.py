from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..db import get_db
from ..i18n import lang_of
from ..models import Account, Notification, now
from ..notify import render
from ..schemas import CamelModel
from ..security import current_account
from ..serialize import iso

router = APIRouter(prefix="/me/notifications", tags=["notifications"])


class MarkRead(CamelModel):
    ids: list[str] = []
    all: bool = False


@router.get("")
def list_notifications(
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    rows = list(
        db.scalars(
            select(Notification)
            .where(Notification.person_id == account.person_id)
            .order_by(Notification.created_at.desc())
            .limit(100)
        )
    )
    return {
        "unread": sum(1 for n in rows if n.read_at is None),
        "items": [
            {
                "id": n.id,
                "kind": n.kind,
                "text": render(n, lang),
                "link": n.link,
                "read": n.read_at is not None,
                "at": iso(n.created_at),
            }
            for n in rows
        ],
    }


@router.post("/read", status_code=204)
def mark_read(body: MarkRead, account: Account = Depends(current_account), db=Depends(get_db)):
    q = select(Notification).where(
        Notification.person_id == account.person_id, Notification.read_at.is_(None)
    )
    if not body.all:
        q = q.where(Notification.id.in_(body.ids or [""]))
    for n in db.scalars(q):
        n.read_at = now()
    db.commit()
