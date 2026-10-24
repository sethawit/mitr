"""Operator commands:

- `uv run python -m app.cli create-admin <email> <name>` adds a staff account.
- `uv run python -m app.cli payments-smoke` opens a 1 THB payment with the
  configured 2C2P keys and runs an inquiry on it. Nothing is charged unless
  someone pays on the printed page.
"""

import argparse
import getpass
import sys
import time

from sqlalchemy import select

from .db import SessionLocal
from .models import AdminUser, new_id
from .security import hash_secret


def create_admin(email: str, name: str, password: str) -> None:
    with SessionLocal() as db:
        email = email.strip().lower()
        if db.scalar(select(AdminUser).where(AdminUser.email == email)):
            sys.exit(f"{email} already exists")
        db.add(
            AdminUser(id=new_id("adm"), email=email, name=name, password_hash=hash_secret(password))
        )
        db.commit()
    print(f"created admin {email}")


def payments_smoke() -> None:
    from .payments import twoc2p

    ref = f"SMOKE{int(time.time())}"
    url = twoc2p.create_token(ref, 1.0, "card", "Mitr payment check", "en")
    print(f"token ok  {ref}\n  pay page {url}")
    code = twoc2p.inquiry(ref, "en")
    print(
        f"inquiry ok  respCode {code} (unpaid, as expected)"
        if code != twoc2p.SUCCESS
        else "inquiry ok  paid"
    )


def main() -> None:
    parser = argparse.ArgumentParser(prog="app.cli")
    sub = parser.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("create-admin")
    c.add_argument("email")
    c.add_argument("name")
    sub.add_parser("payments-smoke")
    args = parser.parse_args()
    if args.cmd == "payments-smoke":
        payments_smoke()
        return
    password = getpass.getpass("Password: ")
    if len(password) < 10:
        sys.exit("use at least 10 characters")
    create_admin(args.email, args.name, password)


if __name__ == "__main__":
    main()
