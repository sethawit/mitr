"""Sends email. Every message is first written to the `outbox` table, which
the console shows. When `SMTP_HOST` is set, each row is sent once after the
transaction that wrote it commits; the hourly job retries what failed."""

import logging
import smtplib
import threading
from datetime import timedelta
from email.message import EmailMessage

from sqlalchemy import event, or_, select, update
from sqlalchemy.orm import Session

from .config import get_settings
from .models import OutboxEmail, new_id, now

log = logging.getLogger("mitr.mail")

MAX_ATTEMPTS = 5
# A worker that claimed a row and died leaves it claimed; after this long
# another worker may take it.
CLAIM_LEASE = timedelta(minutes=10)


def send(db: Session, to: str, subject: str, body: str) -> None:
    mail = OutboxEmail(id=new_id("mail"), to=to, subject=subject, body=body)
    db.add(mail)
    if not get_settings().smtp_host:
        return
    pending = db.info.setdefault("mail_pending", [])
    if not pending:
        event.listen(db, "after_commit", _after_commit, once=True)
    pending.append(mail.id)


def _after_commit(db: Session) -> None:
    ids = db.info.pop("mail_pending", [])
    if ids:
        threading.Thread(target=deliver, args=(ids,), daemon=True).start()


def deliver(ids: list[str] | None = None) -> int:
    """Sends unsent rows (the given ones, or every one due a retry).
    Returns how many went out. Safe to run concurrently."""
    from .db import SessionLocal

    if not get_settings().smtp_host:
        return 0
    sent = 0
    with SessionLocal() as db:
        q = select(OutboxEmail.id).where(
            OutboxEmail.sent_at.is_(None), OutboxEmail.attempts < MAX_ATTEMPTS
        )
        if ids is not None:
            q = q.where(OutboxEmail.id.in_(ids))
        for mail_id in db.scalars(q).all():
            if _claim(db, mail_id):
                sent += _send_one(db, db.get(OutboxEmail, mail_id))
    return sent


def _claim(db: Session, mail_id: str) -> bool:
    t = now()
    claimed = db.execute(
        update(OutboxEmail)
        .where(
            OutboxEmail.id == mail_id,
            OutboxEmail.sent_at.is_(None),
            or_(OutboxEmail.claimed_at.is_(None), OutboxEmail.claimed_at < t - CLAIM_LEASE),
        )
        .values(claimed_at=t, attempts=OutboxEmail.attempts + 1)
    ).rowcount
    db.commit()
    return claimed == 1


def _send_one(db: Session, mail: OutboxEmail) -> int:
    s = get_settings()
    msg = EmailMessage()
    msg["From"] = s.smtp_from
    msg["To"] = mail.to
    msg["Subject"] = mail.subject
    msg.set_content(mail.body)
    try:
        smtp_cls = smtplib.SMTP_SSL if s.smtp_port == 465 else smtplib.SMTP
        with smtp_cls(s.smtp_host, s.smtp_port, timeout=15) as smtp:
            smtp.ehlo()
            if smtp_cls is smtplib.SMTP and smtp.has_extn("starttls"):
                smtp.starttls()
            if s.smtp_user:
                smtp.login(s.smtp_user, s.smtp_password or "")
            smtp.send_message(msg)
    except (smtplib.SMTPException, OSError) as e:
        mail.claimed_at = None
        mail.last_error = f"{type(e).__name__}: {e}"[:500]
        db.commit()
        log.warning("mail %s failed (attempt %d): %s", mail.id, mail.attempts, mail.last_error)
        return 0
    mail.sent_at = now()
    mail.last_error = None
    db.commit()
    return 1
