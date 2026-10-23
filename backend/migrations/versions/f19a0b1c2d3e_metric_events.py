"""count help requests taken on by someone else

Revision ID: f19a0b1c2d3e
Revises: e08f9a0b1c2d
Create Date: 2026-10-23 15:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "f19a0b1c2d3e"
down_revision: Union[str, Sequence[str], None] = "e08f9a0b1c2d"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "metric_events",
        sa.Column("id", sa.String(40), primary_key=True),
        sa.Column("name", sa.String(40), nullable=False),
        sa.Column("patient_id", sa.String(40), nullable=False),
        sa.Column("ref", sa.String(40), nullable=False),
        sa.Column("by_other", sa.Boolean(), nullable=False),
        sa.Column("demo", sa.Boolean(), nullable=False),
        sa.Column("at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_metric_events_patient_id", "metric_events", ["patient_id"])
    op.create_index("ix_metric_events_at", "metric_events", ["at"])


def downgrade() -> None:
    op.drop_index("ix_metric_events_at", "metric_events")
    op.drop_index("ix_metric_events_patient_id", "metric_events")
    op.drop_table("metric_events")
