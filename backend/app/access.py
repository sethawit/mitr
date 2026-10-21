"""Who may see what.

Every request acts on a subject: the caller's own records, or with
`?for=<personId>` someone else's. The caller always sees their own records.
Someone else's records are visible only through a share (owner -> viewer,
one category). The organiser of the owner's family circle (role
`coordinator`) may also manage the family's work: tasks, the memorial, the
after-loss checklist.
"""

from dataclasses import dataclass, field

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
    return Viewer(account, subject, member, shares)


def can_see(category: str):
    def dep(viewer: Viewer = Depends(current_viewer)) -> Viewer:
        if not viewer.can(category):
            raise HTTPException(403, f"no_access:{category}")
        return viewer

    return dep


def manager(viewer: Viewer = Depends(current_viewer)) -> Viewer:
    """The owner, or the organiser of the owner's family."""
    if not viewer.manages:
        raise HTTPException(403, "owner_or_coordinator_only")
    return viewer


def current_owner(
    subject: str | None = Query(default=None, alias="for"),
    account: Account = Depends(current_account),
) -> Account:
    """Writes that only the owner may make act on the caller's own records."""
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
