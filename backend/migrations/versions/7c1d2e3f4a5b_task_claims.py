"""task claims: version and requester

Revision ID: 7c1d2e3f4a5b
Revises: 2e474bfdd752
Create Date: 2026-10-21 10:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "7c1d2e3f4a5b"
down_revision: Union[str, Sequence[str], None] = "2e474bfdd752"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column("tasks", sa.Column("version", sa.Integer(), server_default="0", nullable=False))
    op.add_column("tasks", sa.Column("created_by_person", sa.String(length=40), nullable=True))
    op.create_foreign_key(
        "tasks_created_by_person_fkey", "tasks", "patients", ["created_by_person"], ["id"]
    )


def downgrade() -> None:
    op.drop_constraint("tasks_created_by_person_fkey", "tasks", type_="foreignkey")
    op.drop_column("tasks", "created_by_person")
    op.drop_column("tasks", "version")
