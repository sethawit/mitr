from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ..access import Viewer, can_see, current_viewer, may, require
from ..db import get_db
from ..engine import preparation as prep
from ..i18n import lang_of
from ..models import Plan
from ..schemas import CamelModel
from ..services import plan_json, store_plan

router = APIRouter(prefix="/me/plan", tags=["plan"])


class SavePlan(CamelModel):
    answers: list[dict]


class ItemDone(CamelModel):
    done: bool


def _living_will_made(answers: list[dict]) -> bool:
    return prep.has({a.get("questionId"): a for a in answers}.get("lw_status"), "made")


@router.get("")
def get_plan(
    viewer: Viewer = Depends(can_see("plan")), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    p = db.get(Plan, viewer.subject_id)
    if p is None:
        raise HTTPException(404, "no_plan")
    return plan_json(p, lang)


@router.put("")
def save_plan(
    body: SavePlan,
    viewer: Viewer = Depends(may("plan")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    old = db.get(Plan, viewer.subject_id)
    if _living_will_made(body.answers) != _living_will_made(old.answers if old else []):
        require(viewer, "living_will")
    p = store_plan(db, viewer.subject_id, body.answers)
    if p is None:
        raise HTTPException(422, "plan_incomplete")
    db.commit()
    return plan_json(p, lang)


@router.patch("/items/{item_id}")
def set_item_done(
    item_id: str,
    body: ItemDone,
    viewer: Viewer = Depends(current_viewer),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    require(viewer, "living_will" if item_id == "living_will" else "plan")
    p = db.get(Plan, viewer.subject_id)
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
