"""Who may see what, and who may change it.

Every request acts on a subject: the caller's own records, or with
`?for=<personId>` someone else's. The caller always sees their own records.
Someone else's records are visible only through a share (owner -> viewer,
one category). Every write to a person's records names an action in
`ACTIONS`, which says whether the coordinator of the owner's family circle
(role `coordinator`) may take it for them, or only the owner.
"""

from dataclasses import dataclass, field
from enum import Enum

from fastapi import Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from .db import get_db
from .models import Account, FamilyMember, Share, VaultFile
from .security import current_account

CATEGORIES = ("plan", "documents", "vault", "funeral", "therapy", "tasks", "legacy", "policies")


@dataclass
class Viewer:
    account: Account
    # Whose records this request is about.
    subject_id: str
    # The caller's membership in the subject's family circle, if any.
    member: FamilyMember | None = None
    shares: set[str] = field(default_factory=set)
    # Whether the subject has an account of their own. Only the owner grants
    # the coordinator role, so once they have joined the coordinator is theirs.
    subject_joined: bool = True

    @property
    def person_id(self) -> str:
        return self.account.person_id

    @property
    def is_self(self) -> bool:
        return self.subject_id == self.person_id

    @property
    def is_coordinator(self) -> bool:
        return self.member is not None and self.member.role == "coordinator"

    @property
    def manages(self) -> bool:
        return self.is_self or self.is_coordinator

    @property
    def name(self) -> str:
        return self.account.name

    def can(self, category: str) -> bool:
        return self.is_self or category in self.shares


class Who(Enum):
    COORDINATOR = "the owner or their coordinator"
    JOINED = "the owner, or their coordinator once the owner has joined"
    OWNER = "the owner only"


# Every write to a person's records, and who may make it.
ACTIONS: dict[str, Who] = {
    "plan": Who.COORDINATOR,
    "wishes_draft": Who.COORDINATOR,
    "funeral": Who.COORDINATOR,
    "therapy": Who.COORDINATOR,
    "documents": Who.COORDINATOR,
    "vault": Who.COORDINATOR,
    "members": Who.COORDINATOR,
    "tasks": Who.COORDINATOR,
    "memorial": Who.COORDINATOR,
    "funeral_pay": Who.JOINED,
    "therapy_pay": Who.JOINED,
    "invite": Who.JOINED,
    "wishes_approve": Who.OWNER,
    "living_will": Who.OWNER,
    "messages": Who.OWNER,
    "sharing": Who.OWNER,
    "roles": Who.OWNER,
}


def refusal(viewer: Viewer, action: str) -> str | None:
    """Why [viewer] may not take [action] on the subject's records, or None."""
    who = ACTIONS[action]
    if viewer.is_self:
        return None
    if who is Who.OWNER:
        return "patient_only"
    if not viewer.is_coordinator:
        return "owner_or_coordinator_only"
    if who is Who.JOINED and not viewer.subject_joined:
        return "patient_not_joined"
    return None


def require(viewer: Viewer, action: str) -> None:
    if code := refusal(viewer, action):
        raise HTTPException(403, code)


def in_audience(viewer: Viewer, f: VaultFile) -> bool:
    """Being in the circle is not enough: the owner chooses, file by file."""
    if viewer.is_self:
        return True
    if f.audience == "circle":
        return viewer.can("documents")
    if f.audience == "selected":
        return viewer.member is not None and viewer.member.id in f.shared_with
    return False


def audience_of(db: Session, f: VaultFile) -> set[str]:
    """The people besides the owner that in_audience lets open [f]."""
    joined = db.scalars(
        select(FamilyMember).where(
            FamilyMember.patient_id == f.patient_id, FamilyMember.person_id.is_not(None)
        )
    )
    if f.audience == "selected":
        return {m.person_id for m in joined if m.id in f.shared_with}
    if f.audience == "circle":
        return {
            m.person_id
            for m in joined
            if "documents" in shares_between(db, f.patient_id, m.person_id)
        }
    return set()


def shares_between(db: Session, owner_id: str, viewer_id: str) -> set[str]:
    return set(
        db.scalars(
            select(Share.category).where(Share.owner_id == owner_id, Share.viewer_id == viewer_id)
        )
    )


def current_viewer(
    subject: str | None = Query(default=None, alias="for"),
    account: Account = Depends(current_account),
    db: Session = Depends(get_db),
) -> Viewer:
    if not subject or subject == account.person_id:
        return Viewer(account, account.person_id)
    member = db.scalar(
        select(FamilyMember).where(
            FamilyMember.patient_id == subject, FamilyMember.person_id == account.person_id
        )
    )
    shares = shares_between(db, subject, account.person_id)
    if member is None and not shares:
        raise HTTPException(403, "no_access")
    joined = db.scalar(select(Account.id).where(Account.patient_id == subject).limit(1))
    return Viewer(account, subject, member, shares, joined is not None)


def can_see(category: str):
    def dep(viewer: Viewer = Depends(current_viewer)) -> Viewer:
        if not viewer.can(category):
            raise HTTPException(403, f"no_access:{category}")
        return viewer

    return dep


def may(action: str):
    """The viewer, if they may take [action] on the subject's records."""
    if action not in ACTIONS:
        raise KeyError(action)

    def dep(viewer: Viewer = Depends(current_viewer)) -> Viewer:
        require(viewer, action)
        return viewer

    return dep


def current_owner(
    subject: str | None = Query(default=None, alias="for"),
    account: Account = Depends(current_account),
) -> Account:
    """Requests about the caller alone, never anyone else's records."""
    if subject and subject != account.person_id:
        raise HTTPException(403, "own_records_only")
    return account


def grant(db: Session, owner_id: str, viewer_id: str, categories: set[str]) -> None:
    """Makes the viewer's shares from the owner exactly [categories]."""
    from .models import new_id

    have = {
        s.category: s
        for s in db.scalars(
            select(Share).where(Share.owner_id == owner_id, Share.viewer_id == viewer_id)
        )
    }
    for cat, row in have.items():
        if cat not in categories:
            db.delete(row)
    for cat in categories - set(have):
        db.add(Share(id=new_id("sh"), owner_id=owner_id, viewer_id=viewer_id, category=cat))
