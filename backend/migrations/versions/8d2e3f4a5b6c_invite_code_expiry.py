"""invite codes expire

Revision ID: 8d2e3f4a5b6c
Revises: 7c1d2e3f4a5b
Create Date: 2026-10-21 11:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "8d2e3f4a5b6c"
down_revision: Union[str, Sequence[str], None] = "7c1d2e3f4a5b"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "family_members", sa.Column("code_expires_at", sa.DateTime(timezone=True), nullable=True)
    )
    # Codes already sent keep working for the same 14 days a new one gets.
    op.execute(
        "UPDATE family_members SET code_expires_at = now() + interval '14 days' "
        "WHERE account_id IS NULL"
    )


def downgrade() -> None:
    op.drop_column("family_members", "code_expires_at")
