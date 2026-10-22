"""a help request can need several helpers

Revision ID: c06d7e8f9a0b
Revises: b05c6d7e8f9a
Create Date: 2026-10-22 18:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "c06d7e8f9a0b"
down_revision: Union[str, Sequence[str], None] = "b05c6d7e8f9a"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "tasks", sa.Column("helpers_needed", sa.Integer(), server_default="1", nullable=False)
    )
    op.add_column(
        "tasks",
        sa.Column(
            "helpers",
            sa.JSON().with_variant(postgresql.JSONB(astext_type=sa.Text()), "postgresql"),
            server_default="[]",
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("tasks", "helpers")
    op.drop_column("tasks", "helpers_needed")
