"""Sends email. Mock for now: every message goes to the `outbox` table, which
the console shows. Swap `send` for a provider (SES, SendGrid, a Thai SMTP
relay) without touching callers."""

from sqlalchemy.orm import Session

from .models import OutboxEmail, new_id


def send(db: Session, to: str, subject: str, body: str) -> None:
    db.add(OutboxEmail(id=new_id("mail"), to=to, subject=subject, body=body))
