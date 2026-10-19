from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import get_settings
from .routers import (
    admin,
    auth,
    business,
    care,
    directory,
    family,
    funeral,
    legacy,
    onboarding,
    partner,
    payments,
    plan,
    therapy,
    vault,
)

PREFIX = "/api/v1"


def create_app() -> FastAPI:
    get_settings().check()
    app = FastAPI(title="Mitr API", version="0.1.0")
    app.add_middleware(
        CORSMiddleware,
        allow_origins=get_settings().cors_origins,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    for r in (
        auth,
        onboarding,
        plan,
        funeral,
        therapy,
        vault,
        family,
        care,
        legacy,
        payments,
        admin,
        directory,
        partner,
        business,
    ):
        app.include_router(r.router, prefix=PREFIX)

    @app.get(f"{PREFIX}/config")
    def public_config():
        """What the app should offer; read once at start."""
        return {"paymentsEnabled": get_settings().payments_enabled}

    @app.get("/health")
    def health():
        return {"ok": True}

    return app


app = create_app()
