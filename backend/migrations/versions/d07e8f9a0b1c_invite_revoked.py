"""an invitation can be revoked before anyone joins

Revision ID: d07e8f9a0b1c
Revises: c06d7e8f9a0b
Create Date: 2026-10-23 10:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "d07e8f9a0b1c"
down_revision: Union[str, Sequence[str], None] = "c06d7e8f9a0b"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "family_members", sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True)
    )


def downgrade() -> None:
    op.drop_column("family_members", "revoked_at")
