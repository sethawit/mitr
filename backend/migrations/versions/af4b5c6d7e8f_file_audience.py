"""each document says who may open it

Files that existed before stay open to everyone the owner gave "documents"
access, which is what that access meant until now. New files start private.

Revision ID: af4b5c6d7e8f
Revises: 9e3f4a5b6c7d
Create Date: 2026-10-22 12:00:00

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "af4b5c6d7e8f"
down_revision: Union[str, Sequence[str], None] = "9e3f4a5b6c7d"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column(
        "vault_files",
        sa.Column("audience", sa.String(length=20), server_default="circle", nullable=False),
    )
    op.alter_column("vault_files", "audience", server_default="private")
    op.add_column(
        "vault_files",
        sa.Column(
            "shared_with",
            sa.JSON().with_variant(postgresql.JSONB(astext_type=sa.Text()), "postgresql"),
            server_default="[]",
            nullable=False,
        ),
    )


def downgrade() -> None:
    op.drop_column("vault_files", "shared_with")
    op.drop_column("vault_files", "audience")
