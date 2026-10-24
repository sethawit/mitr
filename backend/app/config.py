from functools import lru_cache
from pathlib import Path

from pydantic import AliasChoices, Field, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Read from the environment or `.env`. See `.env.example`."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore", populate_by_name=True)

    environment: str = "development"  # development | production
    database_url: str = "postgresql+psycopg://mitr:mitr@localhost:5432/mitr"
    jwt_secret: str = "change-me"
    jwt_days: int = 30
    admin_jwt_hours: int = 12
    cors_origins: list[str] = ["http://localhost:5173"]
    # local: files under FILE_DIR. s3: an S3-compatible bucket.
    storage_backend: str = "local"
    file_dir: Path = Path("data/files")
    s3_bucket: str | None = Field(None, validation_alias=AliasChoices("S3_BUCKET", "BUCKET_NAME"))
    # Empty: boto3 reads AWS_ENDPOINT_URL_S3, which `fly storage create` sets.
    s3_endpoint_url: str | None = None
    # Fernet key for files and vault references; required in production.
    file_key: str | None = None
    max_upload_mb: int = 20
    # Everything one person keeps in the vault, together.
    max_storage_mb: int = 500

    anthropic_api_key: str | None = None
    anthropic_model: str = "claude-haiku-5-5"
    anthropic_timeout: float = 8.0

    # Off: patients confirm orders and bookings, and the team arranges payment
    # by phone. On: they pay through 2C2P first.
    payments_enabled: bool = False
    twoc2p_merchant_id: str | None = None
    twoc2p_secret_key: str | None = None
    twoc2p_base_url: str = "https://sandbox-pgw.2c2p.com/payment/4.3"
    twoc2p_currency: str = "THB"
    twoc2p_frontend_return_url: str | None = None
    public_base_url: str = "http://localhost:8000"

    # clamd for scanning uploads. Production needs it unless
    # ALLOW_UNSCANNED_UPLOADS is set on purpose.
    clamav_host: str | None = None
    clamav_port: int = 3310
    allow_unscanned_uploads: bool = False

    # Empty: errors go to the logs only.
    sentry_dsn: str | None = None

    # Empty: email stays in the outbox table only.
    smtp_host: str | None = None
    smtp_port: int = 587
    smtp_user: str | None = None
    smtp_password: str | None = None
    smtp_from: str = "Mitr <no-reply@localhost>"

    @field_validator("database_url")
    @classmethod
    def _psycopg_driver(cls, url: str) -> str:
        # Fly and most hosts hand out postgres:// URLs; SQLAlchemy needs the driver named.
        for prefix in ("postgres://", "postgresql://"):
            if url.startswith(prefix):
                return "postgresql+psycopg://" + url[len(prefix) :]
        return url

    def check(self) -> None:
        """Refuses to run in production with development defaults."""
        if self.environment not in ("development", "staging", "production"):
            raise RuntimeError(f"Unknown ENVIRONMENT {self.environment!r}")
        if self.storage_backend not in ("local", "s3"):
            raise RuntimeError(f"Unknown STORAGE_BACKEND {self.storage_backend!r}")
        if self.storage_backend == "s3" and not self.s3_bucket:
            raise RuntimeError("STORAGE_BACKEND=s3 needs S3_BUCKET")
        if self.environment != "production":
            return
        if self.jwt_secret == "change-me" or len(self.jwt_secret) < 32:
            raise RuntimeError("JWT_SECRET must be a random string of 32+ characters")
        if not self.file_key:
            raise RuntimeError(
                "FILE_KEY must be set: python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'"
            )
        if self.public_base_url.startswith("http://"):
            raise RuntimeError("PUBLIC_BASE_URL must be https in production")
        if any(not o.startswith("https://") for o in self.cors_origins):
            raise RuntimeError("CORS_ORIGINS must all be https in production")
        if not (self.clamav_host or self.allow_unscanned_uploads):
            raise RuntimeError("CLAMAV_HOST must be set so uploads are scanned for malware")
        if not self.smtp_host:
            raise RuntimeError("SMTP_HOST must be set so sign-up and reset codes reach people")
        if self.payments_enabled:
            if not (self.twoc2p_merchant_id and self.twoc2p_secret_key):
                raise RuntimeError(
                    "PAYMENTS_ENABLED needs TWOC2P_MERCHANT_ID and TWOC2P_SECRET_KEY"
                )
            # A sandbox payment settles without real money and would confirm real orders.
            if "sandbox" in self.twoc2p_base_url:
                raise RuntimeError("TWOC2P_BASE_URL must not be the sandbox in production")


@lru_cache
def get_settings() -> Settings:
    return Settings()
