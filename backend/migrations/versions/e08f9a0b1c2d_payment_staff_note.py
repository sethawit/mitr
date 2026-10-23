"""staff record refunds, expiries and chargebacks on a payment

Revision ID: e08f9a0b1c2d
Revises: d07e8f9a0b1c
Create Date: 2026-10-23 12:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "e08f9a0b1c2d"
down_revision: Union[str, Sequence[str], None] = "d07e8f9a0b1c"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column("payments", sa.Column("staff_note", sa.String(2000), nullable=True))
    op.add_column("payments", sa.Column("resolved_at", sa.DateTime(timezone=True), nullable=True))


def downgrade() -> None:
    op.drop_column("payments", "resolved_at")
    op.drop_column("payments", "staff_note")
