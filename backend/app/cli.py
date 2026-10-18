"""Staff accounts: `uv run python -m app.cli create-admin <email> <name>`."""

import argparse
import getpass
import sys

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


def main() -> None:
    parser = argparse.ArgumentParser(prog="app.cli")
    sub = parser.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("create-admin")
    c.add_argument("email")
    c.add_argument("name")
    args = parser.parse_args()
    password = getpass.getpass("Password: ")
    if len(password) < 10:
        sys.exit("use at least 10 characters")
    create_admin(args.email, args.name, password)


if __name__ == "__main__":
    main()
