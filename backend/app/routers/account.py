"""The account's own security and data rights: verify the email, manage
consents, export everything, delete the account, sign out everywhere."""

from typing import Any

from fastapi import APIRouter, Depends, Header, HTTPException
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from .. import consent, serialize, storage
from ..crypto import decrypt_text
from ..db import get_db
from ..journal import audit
from ..models import (
    Account,
    Activity,
    ClaimCase,
    ConsentRecord,
    FamilyMember,
    FuneralOrder,
    Inquiry,
    LastMessage,
    Memorial,
    Memory,
    Payment,
    Person,
    Plan,
    Policy,
    ProtectionGoals,
    ServiceRequest,
    Share,
    ShopMessage,
    Task,
    TherapyPlan,
    VaultFile,
    VaultItem,
    new_id,
    now,
)
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import (
    STEP_UP_FOR,
    current_account,
    require_step_up,
    step_up_token,
    verify_secret,
)
from .auth import send_code, use_code
from .policies import policy_json

router = APIRouter(prefix="/me", tags=["account"])


class Code(CamelModel):
    code: str


class ConsentChange(CamelModel):
    kind: str
    granted: bool


class Password(CamelModel):
    password: str


def consents_json(db: Session, account: Account) -> list[dict[str, Any]]:
    rows = list(
        db.scalars(
            select(ConsentRecord)
            .where(ConsentRecord.account_id == account.id)
            .order_by(ConsentRecord.granted_at)
        )
    )
    latest = {r.kind: r for r in rows}
    return [
        {
            "kind": kind,
            "required": kind in consent.REQUIRED,
            "granted": kind in latest and latest[kind].withdrawn_at is None,
            "version": latest[kind].version if kind in latest else None,
            "currentVersion": version,
            "grantedAt": serialize.iso(latest[kind].granted_at) if kind in latest else None,
        }
        for kind, version in consent.CURRENT.items()
    ]


@router.post("/verify-email", status_code=204)
def verify_email(body: Code, account: Account = Depends(current_account), db=Depends(get_db)):
    use_code(db, account.email, "verify", body.code)
    account.email_verified_at = now()
    db.commit()


@router.post("/verify-email/resend", status_code=204)
def resend_code(account: Account = Depends(current_account), db: Session = Depends(get_db)):
    if account.email_verified_at is None:
        send_code(db, account.email, "verify")
        db.commit()


@router.get("/consents")
def list_consents(account: Account = Depends(current_account), db: Session = Depends(get_db)):
    return consents_json(db, account)


@router.post("/consents")
def change_consent(
    body: ConsentChange, account: Account = Depends(current_account), db: Session = Depends(get_db)
):
    if body.kind not in consent.CURRENT:
        raise HTTPException(422, "unknown_consent")
    active = db.scalar(
        select(ConsentRecord).where(
            ConsentRecord.account_id == account.id,
            ConsentRecord.kind == body.kind,
            ConsentRecord.withdrawn_at.is_(None),
        )
    )
    if body.granted and active is None:
        db.add(
            ConsentRecord(
                id=new_id("cons"),
                account_id=account.id,
                kind=body.kind,
                version=consent.CURRENT[body.kind],
            )
        )
    elif not body.granted and active is not None:
        if body.kind in consent.REQUIRED:
            # Mitr cannot run without these; the way out is deleting the account.
            raise HTTPException(409, "required_consent")
        active.withdrawn_at = now()
    db.commit()
    return consents_json(db, account)


@router.post("/reauth", dependencies=[Depends(limit("reauth", 5))])
def reauth(body: Password, account: Account = Depends(current_account)):
    """Trades the password for a short-lived token that high-impact actions
    ask for in `X-Reauth`."""
    if not verify_secret(account.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    return {"reauthToken": step_up_token(account), "expiresIn": int(STEP_UP_FOR.total_seconds())}


@router.post("/sign-out-everywhere", status_code=204)
def sign_out_everywhere(account: Account = Depends(current_account), db=Depends(get_db)):
    account.token_version += 1
    db.commit()


def _rows(db: Session, model, pid: str) -> list:
    return list(db.scalars(select(model).where(model.patient_id == pid)))


@router.get("/export")
def export(
    account: Account = Depends(current_account),
    reauth: str | None = Header(default=None, alias="X-Reauth"),
    db: Session = Depends(get_db),
):
    """Everything Mitr keeps about this person, as JSON (PDPA access and portability)."""
    require_step_up(account, reauth)
    pid = account.person_id
    person = db.get(Person, pid)
    plan = db.get(Plan, pid)
    order = db.get(FuneralOrder, pid)
    audit(db, account.id, "data_export", pid)
    db.commit()
    return {
        "account": {
            "email": account.email,
            "name": account.name,
            "createdAt": serialize.iso(account.created_at),
            "emailVerifiedAt": serialize.iso(account.email_verified_at),
        },
        "person": {"name": person.name, "age": person.age},
        "consents": consents_json(db, account),
        "plan": {"answers": plan.answers, "done": plan.done, "wishes": plan.wishes}
        if plan
        else None,
        "funeralOrder": {"picks": order.picks, "preferences": order.preferences} if order else None,
        "therapyPlans": [
            {
                "therapistId": t.therapist_id,
                "need": t.need,
                "sessions": t.sessions,
                "mode": t.mode,
                "status": t.status,
            }
            for t in _rows(db, TherapyPlan, pid)
        ],
        "files": [serialize.vault_file(f, True) for f in _rows(db, VaultFile, pid)],
        "vault": [
            {
                **serialize.vault_item(v, show_reference=False),
                "reference": decrypt_text(v.reference_enc),
            }
            for v in _rows(db, VaultItem, pid)
        ],
        "messages": [serialize.last_message(m) for m in _rows(db, LastMessage, pid)],
        "tasks": [{"title": t.title, "status": t.status} for t in _rows(db, Task, pid)],
        "family": [serialize.member(m) for m in _rows(db, FamilyMember, pid)],
        "policies": [
            policy_json(p, show_number=True)
            for p in db.scalars(select(Policy).where(Policy.owner_id == pid))
        ],
        "inquiries": [
            {"productId": i.product_id, "status": i.status, "contactShared": i.contact}
            for i in db.scalars(
                select(Inquiry).where(or_(Inquiry.requester_id == pid, Inquiry.subject_id == pid))
            )
        ],
        "sharesGiven": [
            {"viewerId": s.viewer_id, "category": s.category}
            for s in db.scalars(select(Share).where(Share.owner_id == pid))
        ],
    }


@router.delete("", status_code=204)
def delete_account(
    body: Password, account: Account = Depends(current_account), db: Session = Depends(get_db)
):
    """Deletes the person's records and files and makes the account unusable.
    The audit trail keeps only ids."""
    if not verify_secret(account.password_hash, body.password):
        raise HTTPException(401, "wrong_credentials")
    pid = account.person_id
    for f in _rows(db, VaultFile, pid):
        storage.delete(f.storage_key)
    for req in _rows(db, ServiceRequest, pid):
        for msg in db.scalars(select(ShopMessage).where(ShopMessage.request_id == req.id)):
            msg.request_id = None
    for model in (
        Payment,
        VaultFile,
        VaultItem,
        LastMessage,
        Task,
        Activity,
        Memory,
        ServiceRequest,
        TherapyPlan,
    ):
        for row in _rows(db, model, pid):
            db.delete(row)
    for model in (Plan, FuneralOrder, Memorial):
        if (row := db.get(model, pid)) is not None:
            db.delete(row)
    for c in db.scalars(select(ClaimCase).where(ClaimCase.owner_id == pid)):
        db.delete(c)
    for i in db.scalars(
        select(Inquiry).where(or_(Inquiry.requester_id == pid, Inquiry.subject_id == pid))
    ):
        db.delete(i)
    db.flush()
    for p in db.scalars(select(Policy).where(Policy.owner_id == pid)):
        db.delete(p)
    if (goals := db.get(ProtectionGoals, pid)) is not None:
        db.delete(goals)
    for s in db.scalars(select(Share).where(or_(Share.owner_id == pid, Share.viewer_id == pid))):
        db.delete(s)
    for m in db.scalars(
        select(FamilyMember).where(
            or_(FamilyMember.patient_id == pid, FamilyMember.person_id == pid)
        )
    ):
        db.delete(m)
    for c in db.scalars(select(ConsentRecord).where(ConsentRecord.account_id == account.id)):
        c.withdrawn_at = c.withdrawn_at or now()
    person = db.get(Person, pid)
    person.name = "deleted"
    account.email = f"deleted-{account.id}@deleted.invalid"
    account.name = "deleted"
    account.password_hash = "!"
    account.token_version += 1
    audit(db, account.id, "account_deleted", pid)
    db.commit()
