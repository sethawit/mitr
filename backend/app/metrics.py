"""The pilot's numbers: how often someone in a circle takes on and finishes
what another person asked for. Built from `MetricEvent` rows, which hold no
names or text."""

from datetime import UTC, datetime, timedelta, timezone
from statistics import median

from sqlalchemy import select
from sqlalchemy.orm import Session

from .access import Viewer
from .models import Account, MetricEvent, Task, new_id, now

# Reserved for examples (RFC 2606): every demo and test account uses it,
# and no real person can.
DEMO_DOMAIN = "@example.com"
BANGKOK = timezone(timedelta(hours=7))


def _demo(db: Session, viewer: Viewer) -> bool:
    owner = db.scalar(select(Account.email).where(Account.patient_id == viewer.subject_id))
    return any(e and e.endswith(DEMO_DOMAIN) for e in (viewer.account.email, owner))


def record(db: Session, viewer: Viewer, name: str, task: Task) -> None:
    db.add(
        MetricEvent(
            id=new_id("evt"),
            name=name,
            patient_id=task.patient_id,
            ref=task.id,
            by_other=task.created_by_person is not None
            and viewer.person_id != task.created_by_person,
            demo=_demo(db, viewer),
        )
    )


def _aware(d: datetime) -> datetime:
    return d if d.tzinfo else d.replace(tzinfo=UTC)


def _week(d: datetime) -> str:
    local = _aware(d).astimezone(BANGKOK).date()
    return (local - timedelta(days=local.weekday())).isoformat()


def weekly_help(db: Session, weeks: int) -> list[dict]:
    """One row per week (Monday, Bangkok time), oldest first. A circle counts
    once a week however many requests it had."""
    today = now().astimezone(BANGKOK).date()
    monday = today - timedelta(days=today.weekday())
    starts = [(monday - timedelta(weeks=i)).isoformat() for i in reversed(range(weeks))]
    since = datetime.combine(monday - timedelta(weeks=weeks - 1), datetime.min.time(), BANGKOK)
    rows = list(
        db.scalars(
            select(MetricEvent)
            .where(MetricEvent.demo.is_(False), MetricEvent.at >= since)
            .order_by(MetricEvent.at)
        )
    )
    created = {e.ref: e.at for e in rows if e.name == "help_request_created"}
    first_claim: dict[str, datetime] = {}
    out = {
        w: {
            "week": w,
            "requestsCreated": 0,
            "claimedByOther": 0,
            "completedByOther": 0,
            "circlesAccepted": set(),
            "circlesFulfilled": set(),
            "hoursToClaim": [],
        }
        for w in starts
    }
    for e in rows:
        w = out.get(_week(e.at))
        if w is None:
            continue
        if e.name == "help_request_created":
            w["requestsCreated"] += 1
        elif e.by_other and e.name == "help_request_claimed":
            w["claimedByOther"] += 1
            w["circlesAccepted"].add(e.patient_id)
            if e.ref in created and e.ref not in first_claim:
                first_claim[e.ref] = e.at
                waited = _aware(e.at) - _aware(created[e.ref])
                out[_week(created[e.ref])]["hoursToClaim"].append(waited.total_seconds() / 3600)
        elif e.by_other and e.name == "help_request_completed":
            w["completedByOther"] += 1
            w["circlesFulfilled"].add(e.patient_id)
    return [
        {
            **{
                k: v
                for k, v in w.items()
                if k not in ("circlesAccepted", "circlesFulfilled", "hoursToClaim")
            },
            "circlesAccepted": len(w["circlesAccepted"]),
            "circlesFulfilled": len(w["circlesFulfilled"]),
            "circlesHelped": len(w["circlesAccepted"] | w["circlesFulfilled"]),
            "medianHoursToClaim": round(median(w["hoursToClaim"]), 1)
            if w["hoursToClaim"]
            else None,
        }
        for w in out.values()
    ]
