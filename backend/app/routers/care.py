"""Family Command Center: shared tasks, the activity feed, the after-loss
checklist, and the AI care coordinator's drafts."""

from collections.abc import Callable
from datetime import UTC, datetime
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import or_, select, update
from sqlalchemy.orm import Session

from .. import journal, metrics, serialize
from ..access import Viewer, can_see, current_viewer, may
from ..db import get_db
from ..engine import coordinator
from ..i18n import lang_of
from ..models import (
    Activity,
    FamilyMember,
    FuneralOrder,
    Person,
    Plan,
    Task,
    new_id,
    now,
)
from ..notify import notify
from ..schemas import CamelModel
from ..services import create_after_loss_tasks, plan_json, vendors_by_id

router = APIRouter(prefix="/me", tags=["family command center"])

HELP_CATEGORIES = {"transport", "meals", "errands", "visiting", "paperwork", "other"}
TASK_CATEGORIES = HELP_CATEGORIES | {"care", "funeral", "admin", "legacy", "claim"}


class TaskBody(CamelModel):
    title: str = Field(min_length=1, max_length=300)
    detail: str = Field(default="", max_length=5000)
    category: str = "other"
    assignee: str | None = None
    due_on: datetime | None = None
    place: str = Field(default="", max_length=300)
    helpers_needed: int = Field(default=1, ge=1, le=20)


class TaskPatch(CamelModel):
    title: str | None = Field(default=None, min_length=1, max_length=300)
    detail: str | None = Field(default=None, max_length=5000)
    category: str | None = None
    assignee: str | None = None
    clear_assignee: bool = False
    due_on: datetime | None = None
    place: str | None = Field(default=None, max_length=300)
    helpers_needed: int | None = Field(default=None, ge=1, le=20)
    status: str | None = None
    # The version the edit was made from; a stale one is refused with 409.
    version: int | None = None


class Transcript(CamelModel):
    messages: list[dict[str, Any]] = []


class Wishes(CamelModel):
    care: list[str] = []
    funeral: list[str] = []
    people: list[str] = []
    practical: list[str] = []
    messages: list[str] = []


def _assignee_ok(db: Session, patient_id: str, assignee: str | None) -> None:
    if assignee in (None, "patient"):
        return
    m = db.get(FamilyMember, assignee)
    if m is None or m.patient_id != patient_id:
        raise HTTPException(422, "unknown_assignee")


def _track(db: Session, viewer: Viewer, name: str, t: Task) -> None:
    """Help requests only: plan steps and checklist items are not asks."""
    if t.category in HELP_CATEGORIES and t.template_key is None:
        metrics.record(db, viewer, f"help_request_{name}", t)


def _link(t: Task) -> str:
    """Opens the task list in the circle the task belongs to."""
    return f"/care/tasks?for={t.patient_id}"


def _holders(t: Task) -> set[str]:
    """Who has taken it on: the one assignee, or each helper of a shared one."""
    if t.helpers_needed > 1:
        return set(t.helpers or [])
    return {t.assignee} if t.assignee else set()


def _tell_assignee(db: Session, t: Task, viewer: Viewer, kind: str = "task_assigned") -> None:
    for holder in sorted(_holders(t)):
        if holder == "patient":
            person = t.patient_id
        else:
            m = db.get(FamilyMember, holder)
            person = m.person_id if m is not None else None
        if person and person != viewer.person_id:
            notify(db, person, kind, {"title": t.title}, _link(t))


def _out(t: Task, viewer: Viewer, lang: str) -> dict[str, Any]:
    return serialize.task(t, lang, show_place=viewer.manages or _me(viewer) in _holders(t))


def _utc(d: datetime | None) -> datetime | None:
    """SQLite hands back naive times; Postgres aware ones. Both mean UTC."""
    if d is None or d.tzinfo is None:
        return d
    return d.astimezone(UTC).replace(tzinfo=None)


def _task(db: Session, task_id: str, patient_id: str) -> Task:
    t = db.get(Task, task_id)
    if t is None or t.patient_id != patient_id:
        raise HTTPException(404, "unknown_task")
    return t


@router.get("/tasks")
def list_tasks(
    viewer: Viewer = Depends(can_see("tasks")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    rows = db.scalars(
        select(Task)
        .where(Task.patient_id == viewer.subject_id)
        .order_by(Task.status.desc(), Task.due_on.is_(None), Task.due_on, Task.created_at)
    )
    return [_out(t, viewer, lang) for t in rows]


@router.post("/tasks")
def create_task(
    body: TaskBody,
    viewer: Viewer = Depends(can_see("tasks")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    if body.category not in TASK_CATEGORIES:
        raise HTTPException(422, "unknown_category")
    _assignee_ok(db, viewer.subject_id, body.assignee)
    if body.helpers_needed > 1 and body.assignee:
        raise HTTPException(422, "helpers_sign_up_themselves")
    t = Task(
        id=new_id("task"),
        patient_id=viewer.subject_id,
        title=body.title.strip(),
        detail=body.detail.strip(),
        category=body.category,
        assignee=body.assignee,
        due_on=body.due_on,
        place=body.place.strip(),
        helpers_needed=body.helpers_needed,
        created_by=viewer.name,
        created_by_person=viewer.person_id,
    )
    db.add(t)
    journal.log(db, viewer.subject_id, viewer.name, "task_added", t.title)
    _track(db, viewer, "created", t)
    _tell_assignee(db, t, viewer)
    db.commit()
    return _out(t, viewer, lang)


@router.patch("/tasks/{task_id}")
def update_task(
    task_id: str,
    body: TaskPatch,
    viewer: Viewer = Depends(can_see("tasks")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    t = _task(db, task_id, viewer.subject_id)
    if body.version is not None and body.version != t.version:
        raise HTTPException(409, "task_changed")
    # Members may tick off and take on work; the patient and the coordinator
    # may also reword, reassign, reschedule and cancel.
    edits = (
        body.title
        or body.detail is not None
        or body.category
        or body.due_on
        or body.place is not None
        or body.helpers_needed is not None
    ) or body.status == "cancelled"
    if edits and not viewer.manages:
        raise HTTPException(403, "patient_or_coordinator_only")
    # A helper finishes or reopens only what is theirs or nobody's.
    holders = _holders(t)
    if body.status and not viewer.manages and holders and _me(viewer) not in holders:
        raise HTTPException(403, "not_yours")
    if body.helpers_needed is not None and body.helpers_needed != t.helpers_needed:
        _resize(t, body.helpers_needed)
    moved = (body.due_on is not None and _utc(body.due_on) != _utc(t.due_on)) or (
        body.place is not None and body.place.strip() != t.place
    )
    if body.title:
        t.title = body.title.strip()
    if body.detail is not None:
        t.detail = body.detail.strip()
    if body.category:
        if body.category not in TASK_CATEGORIES:
            raise HTTPException(422, "unknown_category")
        t.category = body.category
    if body.due_on:
        t.due_on = body.due_on
    if body.place is not None:
        t.place = body.place.strip()
    if moved:
        journal.log(db, viewer.subject_id, viewer.name, "task_changed", t.title)
        _tell_assignee(db, t, viewer, "task_changed")
    if (body.clear_assignee or body.assignee is not None) and t.helpers_needed > 1:
        raise HTTPException(422, "helpers_sign_up_themselves")
    if body.clear_assignee:
        t.assignee = None
    elif body.assignee is not None:
        is_self = viewer.member is not None and body.assignee == viewer.member.id
        if not viewer.manages and not is_self:
            raise HTTPException(403, "may_only_take_on_yourself")
        _assignee_ok(db, viewer.subject_id, body.assignee)
        # Only a manager may take a task away from someone who holds it.
        if not viewer.manages and t.assignee not in (None, body.assignee):
            raise HTTPException(409, "already_taken")
        changed = t.assignee != body.assignee
        t.assignee = body.assignee
        if changed:
            _tell_assignee(db, t, viewer)
            if is_self:
                _track(db, viewer, "claimed", t)
    if body.status:
        if body.status not in ("todo", "done", "cancelled"):
            raise HTTPException(422, "unknown_status")
        if body.status != t.status:
            t.status = body.status
            t.done_at = now() if body.status == "done" else None
            t.done_by = viewer.name if body.status == "done" else None
            title = serialize.task(t, lang)["title"]
            journal.log(db, viewer.subject_id, viewer.name, f"task_{body.status}", title)
            if body.status == "done":
                _track(db, viewer, "completed", t)
            if body.status == "cancelled":
                _tell_assignee(db, t, viewer, "task_cancelled")
    t.version += 1
    db.commit()
    return _out(t, viewer, lang)


def _me(viewer: Viewer) -> str:
    return viewer.member.id if viewer.member is not None else "patient"


def _resize(t: Task, needed: int) -> None:
    """Moves whoever has it between `assignee` and `helpers`. Nobody who
    already said yes is dropped by making the request smaller."""
    holders = (t.helpers or []) if t.helpers_needed > 1 else [t.assignee] if t.assignee else []
    if len(holders) > needed:
        raise HTTPException(409, "more_helpers_than_that")
    t.helpers_needed = needed
    t.assignee, t.helpers = (
        (holders[0] if holders else None, []) if needed == 1 else (None, holders)
    )


def _swap_helpers(db: Session, t: Task, change: Callable[[list[str]], list[str] | None]) -> bool:
    """A shared request's helper list changes only from the version read, so
    two people taking the last place at once cannot both get it."""
    for _ in range(5):
        new = change(list(t.helpers or []))
        if new is None:
            return False
        won = db.execute(
            update(Task)
            .where(Task.id == t.id, Task.version == t.version, Task.status == "todo")
            .values(helpers=new, version=Task.version + 1)
        ).rowcount
        if won:
            db.refresh(t)
            return True
        db.rollback()
        db.refresh(t)
        if t.status != "todo":
            return False
    raise HTTPException(409, "task_changed")


@router.post("/tasks/{task_id}/claim")
def claim_task(
    task_id: str,
    viewer: Viewer = Depends(can_see("tasks")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """Takes on an open task. One conditional update, so when two people tap
    at once exactly one gets it and the other hears it is taken."""
    me = _me(viewer)
    t = _task(db, task_id, viewer.subject_id)
    if t.helpers_needed > 1:

        def join(helpers: list[str]) -> list[str] | None:
            if me in helpers:
                return helpers
            return helpers + [me] if len(helpers) < t.helpers_needed else None

        won = _swap_helpers(db, t, join)
    else:
        won = db.execute(
            update(Task)
            .where(
                Task.id == t.id,
                Task.status == "todo",
                or_(Task.assignee.is_(None), Task.assignee == me),
            )
            .values(assignee=me, version=Task.version + 1)
        ).rowcount
    if not won:
        db.rollback()
        raise HTTPException(409, "task_closed" if t.status != "todo" else "already_taken")
    db.refresh(t)
    title = serialize.task(t, lang)["title"]
    journal.log(db, viewer.subject_id, viewer.name, "task_claimed", title)
    _track(db, viewer, "claimed", t)
    if t.created_by_person and t.created_by_person != viewer.person_id:
        notify(
            db,
            t.created_by_person,
            "task_claimed",
            {"name": viewer.name, "title": title},
            _link(t),
        )
    db.commit()
    return _out(t, viewer, lang)


@router.post("/tasks/{task_id}/release")
def release_task(
    task_id: str,
    viewer: Viewer = Depends(can_see("tasks")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """Gives back a task you took on, so someone else can."""
    me = _me(viewer)
    t = _task(db, task_id, viewer.subject_id)
    if t.helpers_needed > 1:
        freed = _swap_helpers(
            db, t, lambda helpers: [h for h in helpers if h != me] if me in helpers else None
        )
    else:
        freed = db.execute(
            update(Task)
            .where(Task.id == t.id, Task.status == "todo", Task.assignee == me)
            .values(assignee=None, version=Task.version + 1)
        ).rowcount
    if not freed:
        db.rollback()
        raise HTTPException(409, "not_yours")
    db.refresh(t)
    journal.log(
        db, viewer.subject_id, viewer.name, "task_released", serialize.task(t, lang)["title"]
    )
    db.commit()
    return _out(t, viewer, lang)


@router.delete("/tasks/{task_id}", status_code=204)
def delete_task(
    task_id: str, viewer: Viewer = Depends(may("tasks")), db: Session = Depends(get_db)
):
    db.delete(_task(db, task_id, viewer.subject_id))
    db.commit()


@router.post("/tasks/after-loss")
def add_after_loss(
    viewer: Viewer = Depends(may("tasks")), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """Adds the after-loss checklist (only the steps not there yet)."""
    added = create_after_loss_tasks(db, viewer.subject_id, viewer.name)
    if added:
        journal.log(db, viewer.subject_id, viewer.name, "checklist_added", str(added))
    db.commit()
    return {"added": added, "tasks": list_tasks(viewer, db, lang)}


@router.get("/activity")
def activity_feed(viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db)):
    rows = db.scalars(
        select(Activity)
        .where(Activity.patient_id == viewer.subject_id)
        .order_by(Activity.at.desc())
        .limit(100)
    )
    return [serialize.activity(a) for a in rows]


# ------------------------------------------------------------ AI coordinator


@router.post("/wishes/draft")
def draft_wishes(
    body: Transcript,
    viewer: Viewer = Depends(may("wishes_draft")),
    db: Session = Depends(get_db),
    lang=Depends(lang_of),
):
    """A draft to edit and save, which only the patient approves; nothing is saved."""
    plan = db.get(Plan, viewer.subject_id)
    wishes, source = coordinator.draft_wishes(body.messages, plan.answers if plan else [], lang)
    return {"wishes": wishes, "source": source}


def _cleaned(body: Wishes) -> dict[str, list[str]]:
    return {k: [x.strip() for x in v if x.strip()][:20] for k, v in body.model_dump().items()}


def _plan_of(db: Session, patient_id: str) -> Plan:
    plan = db.get(Plan, patient_id)
    if plan is None:
        raise HTTPException(404, "no_plan")
    return plan


@router.put("/wishes/draft")
def save_wishes_draft(
    body: Wishes, viewer: Viewer = Depends(may("wishes_draft")), db: Session = Depends(get_db)
):
    """Keeps a draft for the patient to approve; the approved wishes stay as they were."""
    plan = _plan_of(db, viewer.subject_id)
    plan.wishes_draft = _cleaned(body)
    journal.log(db, viewer.subject_id, viewer.name, "wishes_drafted", "")
    db.commit()
    return _wishes_json(plan)


@router.put("/wishes")
def approve_wishes(
    body: Wishes, viewer: Viewer = Depends(may("wishes_approve")), db: Session = Depends(get_db)
):
    plan = _plan_of(db, viewer.subject_id)
    plan.wishes = _cleaned(body)
    plan.wishes_approved_at = now()
    plan.wishes_draft = None
    journal.log(db, viewer.subject_id, viewer.name, "wishes_approved", "")
    db.commit()
    return _wishes_json(plan)


def _wishes_json(plan: Plan | None) -> dict[str, Any]:
    return {
        "wishes": (plan.wishes if plan else None) or {k: [] for k in coordinator.WISH_KEYS},
        "approvedAt": serialize.iso(plan.wishes_approved_at) if plan else None,
        "draft": plan.wishes_draft if plan else None,
    }


@router.get("/wishes")
def get_wishes(viewer: Viewer = Depends(can_see("plan")), db: Session = Depends(get_db)):
    return _wishes_json(db.get(Plan, viewer.subject_id))


@router.get("/brief")
def family_brief(
    viewer: Viewer = Depends(current_viewer), db: Session = Depends(get_db), lang=Depends(lang_of)
):
    """What to do next, written for whoever asks, from what they may see."""
    pid = viewer.subject_id
    patient = db.get(Person, pid)
    ctx: dict[str, Any] = {"passing_status": patient.passing_status}
    if viewer.can("tasks"):
        open_tasks = db.scalars(
            select(Task).where(Task.patient_id == pid, Task.status == "todo").order_by(Task.due_on)
        )
        ctx["open_tasks"] = [serialize.task(t, lang)["title"] for t in open_tasks][:8]
    if viewer.can("plan") and (plan := db.get(Plan, pid)):
        ctx["wishes"] = [w for ws in (plan.wishes or {}).values() for w in ws][:8]
        ctx["plan_open"] = [
            i["title"] for i in plan_json(plan, lang)["items"] if i["id"] not in plan.done
        ]
    if viewer.can("funeral") and (order := db.get(FuneralOrder, pid)):
        vendors = vendors_by_id(db, list(order.picks.values()))
        ctx["funeral"] = ", ".join(serialize.vendor(v, lang)["name"] for v in vendors.values())
    text, source = coordinator.family_brief(ctx, lang)
    return {"brief": text, "source": source}
