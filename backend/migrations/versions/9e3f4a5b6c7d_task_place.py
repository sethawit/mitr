"""help requests have a place

Revision ID: 9e3f4a5b6c7d
Revises: 8d2e3f4a5b6c
Create Date: 2026-10-22 09:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "9e3f4a5b6c7d"
down_revision: Union[str, Sequence[str], None] = "8d2e3f4a5b6c"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "tasks", sa.Column("place", sa.String(length=300), server_default="", nullable=False)
    )


def downgrade() -> None:
    op.drop_column("tasks", "place")
