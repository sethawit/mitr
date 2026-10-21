"""remember when someone went to the official e-Living Will site

Revision ID: b05c6d7e8f9a
Revises: af4b5c6d7e8f
Create Date: 2026-10-22 15:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "b05c6d7e8f9a"
down_revision: Union[str, Sequence[str], None] = "af4b5c6d7e8f"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "patients", sa.Column("living_will_opened_at", sa.DateTime(timezone=True), nullable=True)
    )


def downgrade() -> None:
    op.drop_column("patients", "living_will_opened_at")
