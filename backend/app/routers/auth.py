from fastapi import APIRouter, Depends, HTTPException
from pydantic import EmailStr, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import serialize
from ..db import get_db
from ..models import Account, Enrollment, FamilyMember, Organization, Patient, new_id
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import account_token, hash_secret, normalize_answer, verify_secret
from ..services import store_plan

router = APIRouter(tags=["auth"])

QUESTIONS = {"care_most", "birth_place", "first_school"}


class SignUp(CamelModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=200)
    name: str = Field(min_length=1, max_length=200)
    security_question: str
    security_answer: str = Field(min_length=1, max_length=200)
    invite_code: str | None = None
    # An organisation's join code or a personal enrollment code.
    org_code: str | None = None
    answers: list[dict] = []


class SignIn(CamelModel):
    email: str
    password: str


class ForgotQuestion(CamelModel):
    email: str


class ForgotReset(CamelModel):
    email: str
    security_answer: str
    new_password: str = Field(min_length=8, max_length=200)


def _by_email(db: Session, email: str) -> Account | None:
    return db.scalar(select(Account).where(Account.email == email.strip().lower()))


def _invite(db: Session, code: str) -> FamilyMember | None:
    return db.scalar(select(FamilyMember).where(FamilyMember.code == code.strip().upper()))


def _patient_name(db: Session, patient_id: str) -> str:
    return db.get(Patient, patient_id).name


def _session(a: Account) -> dict:
    return {"token": account_token(a), "account": serialize.account(a)}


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
    if body.security_question not in QUESTIONS:
        raise HTTPException(422, "unknown_security_question")
    if _by_email(db, email):
        raise HTTPException(409, "email_taken")
    invite = None
    if body.invite_code:
        invite = _invite(db, body.invite_code)
        if invite is None or invite.joined:
            raise HTTPException(400, "invalid_invite")
    org_id, enrollment = _org_for(db, body.org_code) if body.org_code else (None, None)
    if invite:
        patient_id = invite.patient_id
    else:
        patient_id = new_id("pt")
        db.add(Patient(id=patient_id, name=body.name.strip(), org_id=org_id))
    account = Account(
        id=new_id("acc"),
        email=email,
        name=body.name.strip(),
        role="family" if invite else "patient",
        patient_id=patient_id,
        password_hash=hash_secret(body.password),
        security_question=body.security_question,
        answer_hash=hash_secret(normalize_answer(body.security_answer)),
        org_id=org_id,
    )
    db.add(account)
    db.flush()
    if enrollment:
        enrollment.account_id = account.id
    if invite:
        invite.account_id = account.id
    elif body.answers:
        store_plan(db, patient_id, body.answers)
    db.commit()
    db.refresh(account)
    return _session(account)


@router.post("/auth/signin", dependencies=[Depends(limit("signin"))])
def sign_in(body: SignIn, db: Session = Depends(get_db)):
    a = _by_email(db, body.email)
    if a is None or not verify_secret(a.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return _session(a)


@router.post("/auth/forgot/question", dependencies=[Depends(limit("forgot"))])
def forgot_question(body: ForgotQuestion, db: Session = Depends(get_db)):
    a = _by_email(db, body.email)
    if a is None:
        raise HTTPException(404, "unknown_email")
    return {"securityQuestion": a.security_question}


@router.post("/auth/forgot/reset", status_code=204, dependencies=[Depends(limit("reset", 5))])
def forgot_reset(body: ForgotReset, db: Session = Depends(get_db)):
    a = _by_email(db, body.email)
    if a is None:
        raise HTTPException(404, "unknown_email")
    if not verify_secret(a.answer_hash, normalize_answer(body.security_answer)):
        raise HTTPException(400, "wrong_answer")
    a.password_hash = hash_secret(body.new_password)
    db.commit()


@router.get("/invites/{code}", dependencies=[Depends(limit("invite"))])
def check_invite(code: str, db: Session = Depends(get_db)):
    m = _invite(db, code)
    if m is None or m.joined:
        raise HTTPException(404, "invalid_invite")
    return {
        "code": m.code,
        "patientName": _patient_name(db, m.patient_id),
        "name": m.name,
        "relation": m.relation,
    }
