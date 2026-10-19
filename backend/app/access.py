"""Who may see what on a patient's plan.

The patient sees everything. A family member sees the categories the patient
granted them; the coordinator sees everything and may manage the family's
work (tasks, the memorial, the after-loss checklist).
"""

from dataclasses import dataclass

from fastapi import Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from .db import get_db
from .models import Account, FamilyMember
from .security import current_account

CATEGORIES = ("plan", "documents", "vault", "funeral", "therapy", "tasks", "legacy")


@dataclass
class Viewer:
    account: Account
    member: FamilyMember | None

    @property
    def patient_id(self) -> str:
        return self.account.patient_id

    @property
    def is_patient(self) -> bool:
        return self.account.is_patient

    @property
    def is_coordinator(self) -> bool:
        return self.member is not None and self.member.role == "coordinator"

    @property
    def manages(self) -> bool:
        return self.is_patient or self.is_coordinator

    @property
    def name(self) -> str:
        return self.account.name

    def can(self, category: str) -> bool:
        if self.manages:
            return True
        return self.member is not None and category in (self.member.permissions or [])


def current_viewer(
    account: Account = Depends(current_account), db: Session = Depends(get_db)
) -> Viewer:
    member = None
    if not account.is_patient:
        member = db.scalar(select(FamilyMember).where(FamilyMember.account_id == account.id))
    return Viewer(account, member)


def can_see(category: str):
    def dep(viewer: Viewer = Depends(current_viewer)) -> Viewer:
        if not viewer.can(category):
            raise HTTPException(403, f"no_access:{category}")
        return viewer

    return dep


def manager(viewer: Viewer = Depends(current_viewer)) -> Viewer:
    """The patient or the family's coordinator."""
    if not viewer.manages:
        raise HTTPException(403, "patient_or_coordinator_only")
    return viewer
