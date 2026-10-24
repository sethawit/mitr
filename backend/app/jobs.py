"""Time-based work, safe to run any number of times: `uv run python -m app.jobs`
once, from a scheduler, or `--every 600` to keep running on its own."""

import sys
import time

from sqlalchemy import select

from . import mailer
from .db import SessionLocal
from .models import Person
from .services import reconcile_payments, release_messages


def run() -> dict[str, int]:
    done = {"messages_released": 0, "renewal_reminders": 0}
    with SessionLocal() as db:
        done |= reconcile_payments(db)
        for pid in db.scalars(select(Person.id).where(Person.passing_status == "verified")):
            done["messages_released"] += release_messages(db, pid)
        from .services import renewal_reminders

        done["renewal_reminders"] += renewal_reminders(db)
        db.commit()
    done["emails_sent"] = mailer.deliver()
    return done


if __name__ == "__main__":
    every = int(sys.argv[2]) if sys.argv[1:2] == ["--every"] else 0
    while True:
        print(run(), flush=True)
        if not every:
            break
        time.sleep(every)
