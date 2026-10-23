from datetime import UTC, timedelta

from fastapi import APIRouter, Depends, HTTPException
from pydantic import EmailStr, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import consent, mailer, serialize
from ..access import CATEGORIES, grant
from ..db import get_db
from ..models import (
    Account,
    ConsentRecord,
    EmailCode,
    Enrollment,
    FamilyMember,
    Organization,
    Person,
    new_id,
    now,
)
from ..notify import notify
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import (
    CODE_ATTEMPTS,
    CODE_MINUTES,
    account_token,
    code_hash,
    current_account,
    hash_secret,
    new_code,
    verify_secret,
)
from ..serialize import iso
from ..services import _aware, store_plan

router = APIRouter(tags=["auth"])


class SignUp(CamelModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=200)
    name: str = Field(min_length=1, max_length=200)
    # Must include "terms" and "privacy"; may add "marketing", "partner_sharing".
    consents: list[str] = []
    invite_code: str | None = None
    # An organisation's join code or a personal enrollment code.
    org_code: str | None = None
    answers: list[dict] = []


class SignIn(CamelModel):
    email: str
    password: str


class EmailOnly(CamelModel):
    email: str


class ResetWithCode(CamelModel):
    email: str
    code: str = Field(min_length=6, max_length=6)
    new_password: str = Field(min_length=8, max_length=200)


def _by_email(db: Session, email: str) -> Account | None:
    return db.scalar(select(Account).where(Account.email == email.strip().lower()))


def _invite(db: Session, code: str) -> FamilyMember | None:
    """An invitation that can still be used: not joined and not expired."""
    m = db.scalar(select(FamilyMember).where(FamilyMember.code == code.strip().upper()))
    if m is None or m.joined or m.revoked_at is not None:
        return None
    if m.code_expires_at is not None and _aware(m.code_expires_at) < now():
        return None
    return m


def _patient_name(db: Session, patient_id: str) -> str:
    return db.get(Person, patient_id).name


def caring_for(db: Session, a: Account) -> list[dict]:
    """People whose family circle this account belongs to."""
    rows = db.scalars(select(FamilyMember).where(FamilyMember.person_id == a.person_id))
    return [{"personId": m.patient_id, "name": _patient_name(db, m.patient_id)} for m in rows]


def session_json(db: Session, a: Account) -> dict:
    return {"token": account_token(a), "account": account_json(db, a)}


def account_json(db: Session, a: Account) -> dict:
    data = serialize.account(a)
    cares = caring_for(db, a)
    data["caringFor"] = cares
    granted = set(
        db.scalars(
            select(ConsentRecord.kind).where(
                ConsentRecord.account_id == a.id, ConsentRecord.withdrawn_at.is_(None)
            )
        )
    )
    # Accounts made before consent records, or after a text changed, are asked again.
    data["consentNeeded"] = not consent.REQUIRED <= granted
    # Before 2.0 a family account looked at one patient; keep that for old apps.
    if not a.is_patient and cares:
        data["patientName"] = cares[0]["name"]
    return data


def join_circle(db: Session, invite: FamilyMember, account: Account) -> None:
    invite.account_id = account.id
    invite.person_id = account.person_id
    cats = set(CATEGORIES) if invite.role == "coordinator" else set(invite.permissions or [])
    grant(db, invite.patient_id, account.person_id, cats)
    notify(db, invite.patient_id, "invite_joined", {"name": account.name}, "/care")


@router.get("/me")
def me(account: Account = Depends(current_account), db: Session = Depends(get_db)):
    return account_json(db, account)


class JoinBody(CamelModel):
    code: str = Field(min_length=4, max_length=40)


@router.post("/me/join", dependencies=[Depends(limit("join"))])
def join_with_code(
    body: JoinBody, account: Account = Depends(current_account), db: Session = Depends(get_db)
):
    """Someone who already has an account joins another family's circle."""
    invite = _invite(db, body.code)
    if invite is None:
        raise HTTPException(400, "invalid_invite")
    if invite.patient_id == account.person_id:
        raise HTTPException(400, "own_circle")
    already = db.scalar(
        select(FamilyMember.id).where(
            FamilyMember.patient_id == invite.patient_id,
            FamilyMember.person_id == account.person_id,
        )
    )
    if already:
        raise HTTPException(409, "already_in_circle")
    join_circle(db, invite, account)
    db.commit()
    return account_json(db, account)


def _org_for(db: Session, code: str) -> tuple[str, Enrollment | None]:
    c = code.strip().upper()
    org = db.scalar(select(Organization).where(Organization.join_code == c))
    if org:
        return org.id, None
    e = db.scalar(select(Enrollment).where(Enrollment.code == c))
    if e is None or e.account_id is not None:
        raise HTTPException(400, "invalid_org_code")
    return e.org_id, e


@router.post("/auth/signup", dependencies=[Depends(limit("signup", 20))])
def sign_up(body: SignUp, db: Session = Depends(get_db)):
    email = body.email.strip().lower()
    if not consent.REQUIRED <= set(body.consents) or set(body.consents) - set(consent.CURRENT):
        raise HTTPException(422, "consent_required")
    if _by_email(db, email):
        raise HTTPException(409, "email_taken")
    invite = None
    if body.invite_code:
        invite = _invite(db, body.invite_code)
        if invite is None:
            raise HTTPException(400, "invalid_invite")
    org_id, enrollment = _org_for(db, body.org_code) if body.org_code else (None, None)
    # Everyone gets their own person; joining a family adds a link and shares.
    patient_id = new_id("pt")
    db.add(Person(id=patient_id, name=body.name.strip(), org_id=org_id))
    account = Account(
        id=new_id("acc"),
        email=email,
        name=body.name.strip(),
        role="family" if invite else "patient",
        patient_id=patient_id,
        password_hash=hash_secret(body.password),
        org_id=org_id,
    )
    db.add(account)
    db.flush()
    for kind in sorted(set(body.consents)):
        db.add(
            ConsentRecord(
                id=new_id("cons"), account_id=account.id, kind=kind, version=consent.CURRENT[kind]
            )
        )
    send_code(db, email, "verify")
    if enrollment:
        enrollment.account_id = account.id
    if invite:
        join_circle(db, invite, account)
    elif body.answers:
        store_plan(db, patient_id, body.answers)
    db.commit()
    db.refresh(account)
    return session_json(db, account)


@router.post("/auth/signin", dependencies=[Depends(limit("signin"))])
def sign_in(body: SignIn, db: Session = Depends(get_db)):
    a = _by_email(db, body.email)
    if a is None or not verify_secret(a.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return session_json(db, a)


def send_code(db: Session, email: str, purpose: str) -> None:
    """A fresh 6-digit code by email; any older code for the same purpose dies."""
    for old in db.scalars(
        select(EmailCode).where(
            EmailCode.email == email, EmailCode.purpose == purpose, EmailCode.used_at.is_(None)
        )
    ):
        old.used_at = now()
    code = new_code()
    db.add(
        EmailCode(
            id=new_id("code"),
            email=email,
            purpose=purpose,
            code_hash=code_hash(email, code),
            expires_at=now() + timedelta(minutes=CODE_MINUTES),
        )
    )
    subject = {
        "verify": "ยืนยันอีเมลของคุณ / Verify your email",
        "reset": "รหัสตั้งรหัสผ่านใหม่ / Password reset code",
    }[purpose]
    mailer.send(
        db,
        email,
        subject,
        f"รหัสของคุณ / Your code: {code}\n\nใช้ได้ {CODE_MINUTES} นาที / Valid for {CODE_MINUTES} minutes.",
    )


def use_code(db: Session, email: str, purpose: str, code: str) -> None:
    row = db.scalar(
        select(EmailCode)
        .where(EmailCode.email == email, EmailCode.purpose == purpose, EmailCode.used_at.is_(None))
        .order_by(EmailCode.created_at.desc())
    )
    expires = (
        row.expires_at
        if row and row.expires_at.tzinfo
        else (row.expires_at.replace(tzinfo=UTC) if row else None)
    )
    if row is None or expires < now() or row.attempts >= CODE_ATTEMPTS:
        raise HTTPException(400, "code_expired")
    if row.code_hash != code_hash(email, code.strip()):
        row.attempts += 1
        db.commit()
        raise HTTPException(400, "wrong_code")
    row.used_at = now()


@router.post("/auth/forgot/code", status_code=204, dependencies=[Depends(limit("forgot"))])
def forgot_code(body: EmailOnly, db: Session = Depends(get_db)):
    """Always 204, so the answer does not reveal who has an account."""
    a = _by_email(db, body.email)
    if a is not None:
        send_code(db, a.email, "reset")
        db.commit()


@router.post("/auth/forgot/reset", status_code=204, dependencies=[Depends(limit("reset", 5))])
def forgot_reset(body: ResetWithCode, db: Session = Depends(get_db)):
    a = _by_email(db, body.email)
    if a is None:
        raise HTTPException(400, "code_expired")
    use_code(db, a.email, "reset", body.code)
    a.password_hash = hash_secret(body.new_password)
    # A reset signs every other device out.
    a.token_version += 1
    if a.email_verified_at is None:
        a.email_verified_at = now()
    db.commit()


@router.get("/invites/{code}", dependencies=[Depends(limit("invite"))])
def check_invite(code: str, db: Session = Depends(get_db)):
    m = _invite(db, code)
    if m is None:
        raise HTTPException(404, "invalid_invite")
    # Enough for the invitee to recognise the family; the name the owner
    # typed for them stays private.
    return {
        "code": m.code,
        "patientName": _patient_name(db, m.patient_id),
        "relation": m.relation,
        "expiresAt": iso(m.code_expires_at),
    }
