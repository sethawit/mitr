import pytest

from app.config import Settings

SAFE = {
    "environment": "production",
    "jwt_secret": "x" * 40,
    "file_key": "key",
    "public_base_url": "https://api.mitr.example",
    "cors_origins": ["https://console.mitr.example"],
    "smtp_host": "smtp.mitr.example",
    "clamav_host": "clamav.internal",
}


def settings(**overrides) -> Settings:
    return Settings(_env_file=None, **{**SAFE, **overrides})


def test_safe_production_settings_start():
    settings().check()
    settings(
        payments_enabled=True,
        twoc2p_merchant_id="m",
        twoc2p_secret_key="s",
        twoc2p_base_url="https://pgw.2c2p.com/payment/4.3",
    ).check()


@pytest.mark.parametrize(
    "overrides",
    [
        {"jwt_secret": "change-me"},
        {"file_key": None},
        {"public_base_url": "http://api.mitr.example"},
        {"cors_origins": ["http://localhost:5173"]},
        {"payments_enabled": True},
        {
            "payments_enabled": True,
            "twoc2p_merchant_id": "m",
            "twoc2p_secret_key": "s",
        },
        {"environment": "prod"},
        {"smtp_host": None},
        {"clamav_host": None},
    ],
)
def test_unsafe_production_settings_refuse_to_start(overrides):
    with pytest.raises(RuntimeError):
        settings(**overrides).check()


def test_unscanned_uploads_need_an_explicit_opt_out():
    settings(clamav_host=None, allow_unscanned_uploads=True).check()


def test_development_keeps_its_defaults():
    Settings(_env_file=None).check()


def test_host_database_urls_get_the_psycopg_driver():
    url = "postgres://u:p@mitr-db.flycast:5432/mitr?sslmode=disable"
    assert Settings(database_url=url).database_url == (
        "postgresql+psycopg://u:p@mitr-db.flycast:5432/mitr?sslmode=disable"
    )
    assert Settings(database_url="sqlite:///x.db").database_url == "sqlite:///x.db"
