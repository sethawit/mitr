from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ..access import Viewer, can_see
from ..db import get_db
from ..i18n import lang_of
from ..models import Account, Plan
from ..schemas import CamelModel
from ..security import current_patient
from ..services import plan_json, store_plan

router = APIRouter(prefix="/me/plan", tags=["plan"])


class SavePlan(CamelModel):
    answers: list[dict]


class ItemDone(CamelModel):
    done: bool


@router.get("")
def get_plan(
    viewer: Viewer = Depends(can_see("plan")), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    p = db.get(Plan, viewer.patient_id)
    if p is None:
        raise HTTPException(404, "no_plan")
    return plan_json(p, lang)


@router.put("")
def save_plan(
    body: SavePlan,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    p = store_plan(db, me.patient_id, body.answers)
    if p is None:
        raise HTTPException(422, "plan_incomplete")
    db.commit()
    return plan_json(p, lang)


@router.patch("/items/{item_id}")
def set_item_done(
    item_id: str,
    body: ItemDone,
    me: Account = Depends(current_patient),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    p = db.get(Plan, me.patient_id)
    if p is None:
        raise HTTPException(404, "no_plan")
    done = set(p.done)
    if body.done:
        done.add(item_id)
    else:
        done.discard(item_id)
    p.done = sorted(done)
    db.commit()
    return plan_json(p, lang)
