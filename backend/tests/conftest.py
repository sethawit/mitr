import os
import tempfile
from pathlib import Path

_tmp = Path(tempfile.mkdtemp(prefix="mitr-test-"))
os.environ.setdefault("DATABASE_URL", f"sqlite:///{_tmp / 'test.db'}")
os.environ["FILE_DIR"] = str(_tmp / "files")
os.environ["JWT_SECRET"] = "test-secret-that-is-long-enough-for-hs256"
os.environ["ANTHROPIC_API_KEY"] = ""
os.environ["TWOC2P_MERCHANT_ID"] = "JT01"
os.environ["TWOC2P_SECRET_KEY"] = "test-2c2p-secret-long-enough-for-hs256"

import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

from app.db import Base, SessionLocal, engine  # noqa: E402
from app.main import app  # noqa: E402
from app.models import AdminUser, Area, Hospital, Therapist, Vendor, new_id  # noqa: E402
from app.security import hash_secret  # noqa: E402

COMPLETE_ANSWERS = [
    {"questionId": "readiness", "optionIds": ["thought"]},
    {"questionId": "topics", "optionIds": ["living_will", "funeral", "loved_one"]},
    {"questionId": "lw_status", "optionIds": ["not_made"]},
    {"questionId": "religion", "optionIds": ["buddhist"]},
    {"questionId": "loved_one", "optionIds": ["child"]},
]


@pytest.fixture(autouse=True)
def fresh_db():
    from app import ratelimit

    ratelimit.reset()
    Base.metadata.drop_all(engine)
    Base.metadata.create_all(engine)
    yield


@pytest.fixture
def db():
    with SessionLocal() as s:
        yield s


@pytest.fixture
def client():
    return TestClient(app)


def sign_up(client, email="noi@example.com", answers=None, invite=None, name="คุณน้อย ใจดี"):
    body = {
        "email": email,
        "password": "correct horse",
        "name": name,
        "consents": ["terms", "privacy"],
        "answers": COMPLETE_ANSWERS if answers is None else answers,
    }
    if invite:
        body["inviteCode"] = invite
    r = client.post("/api/v1/auth/signup", json=body)
    assert r.status_code == 200, r.text
    return r.json()


def auth(session) -> dict[str, str]:
    """Signed in, with the password just re-entered (see test_step_up for
    what happens without it)."""
    return {**bearer(session), "X-Reauth": _step_up(session["token"])}


def bearer(session) -> dict[str, str]:
    return {"Authorization": f"Bearer {session['token']}"}


def _step_up(token: str) -> str:
    from app.security import STEP_UP_FOR, issue_token, token_claims

    c = token_claims(token, "app")
    return issue_token(c["sub"], "reauth", STEP_UP_FOR, c.get("ver", 0))


def as_(session, owner) -> dict:
    """Request kwargs acting on [owner]'s records (a session or a person id)."""
    pid = owner if isinstance(owner, str) else owner["account"]["personId"]
    return {"headers": auth(session), "params": {"for": pid}}


@pytest.fixture
def patient(client):
    return sign_up(client)


@pytest.fixture
def directory(db):
    """Two areas' worth of shops, one hospital, two therapists."""
    area = Area(id="area_bkk", name={"th": "บางกอกน้อย", "en": "Bangkok Noi"}, lat=13.76, lng=100.47)
    far = Area(id="area_far", name={"th": "ไกล"}, lat=14.5, lng=100.9)
    hosp = Hospital(id="hosp_si", name={"th": "ศิริราช", "en": "Siriraj"}, lat=13.758, lng=100.485)
    shops = [
        ("v_wat", "temple", 20000, ["buddhist"], 13.761, 100.47),
        ("v_church", "temple", 25000, ["christian"], 13.762, 100.471),
        ("v_mosque", "temple", 15000, ["muslim"], 13.763, 100.472),
        ("v_coffin_lo", "coffin", 9000, ["simple", "budget"], 13.76, 100.48),
        ("v_coffin_hi", "coffin", 40000, ["carved", "premium"], 13.761, 100.48),
        ("v_flower_w", "flower", 5000, ["white"], 13.762, 100.47),
        ("v_flower_c", "flower", 3000, ["colourful", "budget"], 13.79, 100.5),
        ("v_food_th", "food", 12000, ["thai"], 13.765, 100.47),
        ("v_food_halal", "food", 14000, ["halal", "thai"], 13.9, 100.6),
    ]
    for vid, kind, price, tags, lat, lng in shops:
        db.add(
            Vendor(
                id=vid,
                kind=kind,
                name={"th": f"ร้าน {vid}", "en": f"Shop {vid}"},
                area={"th": "บางกอกน้อย"},
                price=price,
                lat=lat,
                lng=lng,
                tags=tags,
                phone="02-000-0000",
            )
        )
    db.add_all([area, far, hosp])
    for tid, specs, lat in (
        ("th_child", ["child", "grief"], 13.76),
        ("th_adult", ["adult"], 13.77),
    ):
        db.add(
            Therapist(
                id=tid,
                name={"th": f"คุณ {tid}", "en": f"Dr {tid}"},
                license_no=f"LIC-{tid}",
                specialties=specs,
                languages=["th", "en"],
                price_per_session=1500,
                lat=lat,
                lng=100.48,
            )
        )
    db.commit()


@pytest.fixture
def admin(client, db):
    db.add(
        AdminUser(
            id=new_id("adm"),
            email="staff@mitr.app",
            name="Staff",
            password_hash=hash_secret("staff-password"),
        )
    )
    db.commit()
    r = client.post(
        "/api/v1/admin/auth/signin", json={"email": "staff@mitr.app", "password": "staff-password"}
    )
    assert r.status_code == 200, r.text
    return {"Authorization": f"Bearer {r.json()['token']}"}


class Fake2C2P:
    """Stands in for 2C2P's servers; `paid` holds settled invoice numbers."""

    def __init__(self):
        self.paid: set[str] = set()
        self.tokens: list[dict] = []

    def create_token(self, ref, amount, method, description, lang):
        self.tokens.append({"ref": ref, "amount": amount, "method": method})
        return f"https://sandbox-pgw.2c2p.com/pay/{ref}"

    def inquiry(self, ref, lang):
        return "0000" if ref in self.paid else "4200"


@pytest.fixture
def pgw(monkeypatch):
    from app.config import get_settings
    from app.payments import twoc2p

    fake = Fake2C2P()
    monkeypatch.setattr(get_settings(), "payments_enabled", True)
    monkeypatch.setattr(twoc2p, "create_token", fake.create_token)
    monkeypatch.setattr(twoc2p, "inquiry", fake.inquiry)
    return fake
