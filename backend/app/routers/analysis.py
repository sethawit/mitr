"""Protection analysis: the person's own goals next to the cover they
recorded. Gaps are phrased as questions to take to a licensed professional;
Mitr does not recommend products or amounts."""

from datetime import timedelta
from typing import Any

from fastapi import APIRouter, Depends
from pydantic import Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..access import current_owner
from ..db import get_db
from ..i18n import lang_of
from ..models import Account, Policy, ProtectionGoals, ServiceRequest, new_id, now
from ..schemas import CamelModel
from ..serialize import iso
from ..services import _aware

router = APIRouter(prefix="/me/analysis", tags=["analysis"])

GOAL_KINDS = ("debts", "income", "education", "funeral", "medical", "other")
# Goals a life benefit would pay toward; medical costs are a health question.
LIFE_GOALS = {"debts", "income", "education", "funeral", "other"}

QUESTIONS = {
    "life_gap": {
        "th": "เป้าหมายที่คุณตั้งไว้รวม {goals} บาท ทุนประกันชีวิตที่บันทึกไว้ {cover} บาท ลองถามผู้เชี่ยวชาญที่มีใบอนุญาตว่าส่วนต่างนี้ควรดูแลอย่างไร",
        "en": "Your goals add up to {goals} baht and your recorded life cover is {cover} baht. Ask a licensed professional how the difference could be handled.",
    },
    "no_health": {
        "th": "คุณตั้งเป้าเรื่องค่ารักษาพยาบาล แต่ยังไม่มีประกันสุขภาพที่บันทึกไว้ สิทธิ์ที่มีอยู่ (เช่น ประกันสังคม สวัสดิการ) ครอบคลุมแค่ไหน ลองถามผู้เชี่ยวชาญ",
        "en": "You set a goal for medical costs but no health policy is recorded. How far do the rights you already have (social security, employer benefits) go? Ask a licensed professional.",
    },
    "no_beneficiary": {
        "th": "{policy} ยังไม่มีผู้รับประโยชน์ที่บันทึกไว้ ผู้รับประโยชน์ในกรมธรรม์ตรงกับที่คุณต้องการหรือไม่",
        "en": "{policy} has no beneficiary recorded. Does the policy name the people you intend?",
    },
}


class Goal(CamelModel):
    kind: str = Field(pattern="^(" + "|".join(GOAL_KINDS) + ")$")
    amount: int = Field(ge=0, le=10_000_000_000)
    note: str = Field(default="", max_length=300)


class GoalsBody(CamelModel):
    goals: list[Goal] = Field(max_length=20)


def _q(kind: str, lang: str, **params: Any) -> dict[str, str]:
    text = QUESTIONS[kind].get(lang, QUESTIONS[kind]["th"]).format(**params)
    return {"kind": kind, "text": text}


def _money(n: int) -> str:
    return f"{n:,}"


@router.get("")
def analysis(
    account: Account = Depends(current_owner), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    pid = account.person_id
    row = db.get(ProtectionGoals, pid)
    goals = row.goals if row else []
    policies = list(db.scalars(select(Policy).where(Policy.owner_id == pid)))
    life_cover = sum(p.coverage for p in policies if p.kind == "life")
    life_goals = sum(g["amount"] for g in goals if g["kind"] in LIFE_GOALS)

    questions = []
    if life_goals > life_cover:
        questions.append(_q("life_gap", lang, goals=_money(life_goals), cover=_money(life_cover)))
    if any(g["kind"] == "medical" and g["amount"] > 0 for g in goals) and not any(
        p.kind == "health" for p in policies
    ):
        questions.append(_q("no_health", lang))
    for p in policies:
        if p.kind == "life" and not p.beneficiaries:
            questions.append(_q("no_beneficiary", lang, policy=p.product or p.insurer_name))

    today = now()
    year = [
        p
        for p in policies
        if p.renews_on and today <= _aware(p.renews_on) <= today + timedelta(days=366)
    ]
    return {
        "goals": goals,
        "inventory": {
            kind: {
                "count": sum(p.kind == kind for p in policies),
                "cover": sum(p.coverage for p in policies if p.kind == kind),
            }
            for kind in ("life", "health", "critical_illness", "accident", "other")
        },
        "renewals": [
            {
                "policyId": p.id,
                "name": p.product or p.insurer_name,
                "on": iso(p.renews_on),
                "premium": p.premium,
            }
            for p in sorted(year, key=lambda p: p.renews_on)
        ],
        "questions": questions,
    }


@router.put("/goals")
def save_goals(
    body: GoalsBody,
    account: Account = Depends(current_owner),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    row = db.get(ProtectionGoals, account.person_id) or ProtectionGoals(person_id=account.person_id)
    row.goals = [g.model_dump() for g in body.goals]
    row.updated_at = now()
    db.add(row)
    db.commit()
    return analysis(account, db, lang)


@router.post("/referral", status_code=201)
def ask_for_referral(account: Account = Depends(current_owner), db: Session = Depends(get_db)):
    """Asks the Mitr team to connect the person with a licensed professional."""
    r = ServiceRequest(
        id=new_id("req"),
        patient_id=account.person_id,
        kind="insurance",
        status="new",
        from_name=account.name,
        note="Protection review referral",
    )
    db.add(r)
    db.commit()
    return {"id": r.id}
