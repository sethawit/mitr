import hashlib
import secrets
from datetime import UTC, datetime, timedelta

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import VerificationError
from fastapi import Depends, Header, HTTPException
from sqlalchemy.orm import Session

from .config import get_settings
from .db import get_db
from .models import Account, AdminUser

_hasher = PasswordHasher()


def hash_secret(value: str) -> str:
    return _hasher.hash(value)


def verify_secret(stored: str, value: str) -> bool:
    try:
        return _hasher.verify(stored, value)
    except VerificationError:
        return False


def normalize_answer(answer: str) -> str:
    return " ".join(answer.strip().lower().split())


def issue_token(subject: str, audience: str, lifetime: timedelta) -> str:
    s = get_settings()
    now = datetime.now(UTC)
    return jwt.encode(
        {"sub": subject, "aud": audience, "iat": now, "exp": now + lifetime},
        s.jwt_secret,
        algorithm="HS256",
    )


def account_token(account: Account) -> str:
    return issue_token(account.id, "app", timedelta(days=get_settings().jwt_days))


def admin_token(admin: AdminUser) -> str:
    return issue_token(admin.id, "admin", timedelta(hours=get_settings().admin_jwt_hours))


def token_subject(token: str | None, audience: str) -> str:
    if not token:
        raise HTTPException(401, "not_signed_in")
    try:
        claims = jwt.decode(
            token, get_settings().jwt_secret, algorithms=["HS256"], audience=audience
        )
    except jwt.PyJWTError:
        raise HTTPException(401, "invalid_token") from None
    return claims["sub"]


def _bearer(authorization: str | None) -> str | None:
    if authorization and authorization.lower().startswith("bearer "):
        return authorization[7:].strip()
    return None


def current_account(
    authorization: str | None = Header(default=None), db: Session = Depends(get_db)
) -> Account:
    account = db.get(Account, token_subject(_bearer(authorization), "app"))
    if account is None:
        raise HTTPException(401, "invalid_token")
    return account


def current_patient(account: Account = Depends(current_account)) -> Account:
    """The signed-in patient; family members get 403."""
    if not account.is_patient:
        raise HTTPException(403, "patients_only")
    return account


def current_admin(
    authorization: str | None = Header(default=None), db: Session = Depends(get_db)
) -> AdminUser:
    admin = db.get(AdminUser, token_subject(_bearer(authorization), "admin"))
    if admin is None:
        raise HTTPException(401, "invalid_token")
    return admin


_CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"


def invite_code() -> str:
    return "MITR-" + "".join(secrets.choice(_CODE_ALPHABET) for _ in range(6))


def partner_token(partner) -> str:
    return issue_token(partner.id, "partner", timedelta(hours=get_settings().admin_jwt_hours))


def current_partner(
    authorization: str | None = Header(default=None), db: Session = Depends(get_db)
):
    from .models import PartnerUser

    p = db.get(PartnerUser, token_subject(_bearer(authorization), "partner"))
    if p is None:
        raise HTTPException(401, "invalid_token")
    return p


def api_key() -> str:
    return "mitr_" + secrets.token_urlsafe(32)


def hash_api_key(key: str) -> str:
    """Keys are long and random, so a plain SHA-256 is enough to look them up."""
    return hashlib.sha256(key.encode()).hexdigest()
