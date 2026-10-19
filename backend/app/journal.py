"""The family's activity feed and the audit trail of sensitive access."""

from sqlalchemy.orm import Session

from .models import Activity, AuditEvent, new_id


def log(db: Session, patient_id: str, actor: str, kind: str, text: str) -> None:
    db.add(Activity(id=new_id("act"), patient_id=patient_id, actor=actor, kind=kind, text=text))


def audit(
    db: Session, actor: str, action: str, patient_id: str | None = None, target: str | None = None
) -> None:
    db.add(
        AuditEvent(
            id=new_id("aud"), actor=actor, action=action, patient_id=patient_id, target=target
        )
    )
