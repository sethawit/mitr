"""The Individual dashboard: where the person's protection and planning stand,
and what to do next. Suggestions come from rules, not advice."""

from datetime import timedelta
from typing import Any

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..access import Viewer, can_see, current_owner, may
from ..db import get_db
from ..engine import preparation as prep
from ..i18n import lang_of
from ..models import Account, Person, Plan, Policy, ServiceRequest, now
from ..serialize import iso
from ..services import _aware, plan_json

router = APIRouter(prefix="/me", tags=["dashboard"])

STEPS: dict[str, dict[str, str]] = {
    "add_policy": {"th": "บันทึกกรมธรรม์ฉบับแรก", "en": "Record your first policy"},
    "add_beneficiary": {
        "th": "ระบุผู้รับประโยชน์ใน {policy}",
        "en": "Name the beneficiaries of {policy}",
    },
    "renewal": {"th": "{policy} ต่ออายุใน {days} วัน", "en": "{policy} renews in {days} days"},
    "living_will": {"th": "เตรียม Living Will", "en": "Prepare your Living Will"},
    "plan": {"th": "คุยกับมิตรเพื่อเริ่มแผนอนาคต", "en": "Talk to Mitr to start your plan"},
    "explore": {
        "th": "ดูว่าประกันแบบไหนช่วยครอบครัวได้",
        "en": "See which kinds of insurance protect a family",
    },
}

ROUTES = {
    "add_policy": "/protection/new",
    "add_beneficiary": "/protection/{id}",
    "renewal": "/protection/{id}",
    "living_will": "/plan/living-will",
    "plan": "/plan/talk",
    "explore": "/market",
}


def living_will_status(person: Person, plan: Plan | None) -> str:
    """not_started, opened_official_site or user_reported_complete. Mitr has
    no way to check the official record, so there is no verified state."""
    answers = {a["questionId"]: a for a in plan.answers} if plan else {}
    if plan and ("living_will" in plan.done or prep.has(answers.get("lw_status"), "made")):
        return "user_reported_complete"
    if person.living_will_opened_at:
        return "opened_official_site"
    return "not_started"


@router.get("/living-will")
def living_will(viewer: Viewer = Depends(can_see("plan")), db: Session = Depends(get_db)):
    person = db.get(Person, viewer.subject_id)
    return {
        "status": living_will_status(person, db.get(Plan, viewer.subject_id)),
        "openedAt": iso(person.living_will_opened_at),
    }


@router.post("/living-will/opened")
def living_will_opened(viewer: Viewer = Depends(may("living_will")), db: Session = Depends(get_db)):
    db.get(Person, viewer.subject_id).living_will_opened_at = now()
    db.commit()
    return living_will(viewer, db)


def _step(kind: str, lang: str, **params: Any) -> dict[str, Any]:
    text = STEPS[kind].get(lang, STEPS[kind]["th"]).format(**params)
    return {"kind": kind, "text": text, "link": ROUTES[kind].format(id=params.get("id", ""))}


@router.get("/summary")
def summary(
    account: Account = Depends(current_owner), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    pid = account.person_id
    policies = list(db.scalars(select(Policy).where(Policy.owner_id == pid)))
    plan = db.get(Plan, pid)
    today = now()
    renewals = sorted(
        (
            p
            for p in policies
            if p.renews_on and today <= _aware(p.renews_on) <= today + timedelta(days=60)
        ),
        key=lambda p: p.renews_on,
    )
    unfinished = 0
    if plan is not None:
        unfinished = sum(1 for i in plan_json(plan, lang)["items"] if i["id"] not in plan.done)
    open_requests = db.scalar(
        select(ServiceRequest.id)
        .where(ServiceRequest.patient_id == pid, ServiceRequest.status != "done")
        .limit(1)
    )
    lw = living_will_status(db.get(Person, pid), plan)

    steps: list[dict[str, Any]] = []
    for p in renewals:
        name = p.product or p.insurer_name
        steps.append(
            _step("renewal", lang, policy=name, days=(_aware(p.renews_on) - today).days, id=p.id)
        )
    if not policies:
        steps.append(_step("add_policy", lang))
    for p in policies:
        if p.kind == "life" and not p.beneficiaries:
            steps.append(
                _step("add_beneficiary", lang, policy=p.product or p.insurer_name, id=p.id)
            )
    if plan is None:
        steps.append(_step("plan", lang))
    elif lw != "user_reported_complete":
        steps.append(_step("living_will", lang))
    if not any(p.kind == "life" for p in policies):
        steps.append(_step("explore", lang))

    return {
        "policyCount": len(policies),
        "lifeCover": sum(p.coverage for p in policies if p.kind == "life"),
        "totalCover": sum(p.coverage for p in policies),
        "beneficiariesRecorded": sum(1 for p in policies if p.beneficiaries),
        "renewals": [
            {"policyId": p.id, "name": p.product or p.insurer_name, "on": iso(p.renews_on)}
            for p in renewals
        ],
        "livingWill": lw,
        "planUnfinished": unfinished,
        "openRequests": open_requests is not None,
        "nextSteps": steps[:5],
    }
