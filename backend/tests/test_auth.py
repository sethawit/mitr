from app import ratelimit
from tests.conftest import as_, auth, sign_up

API = "/api/v1"


def test_sign_up_keeps_the_plan_and_signs_in(client, patient):
    assert patient["account"]["role"] == "patient"
    plan = client.get(f"{API}/me/plan", headers=auth(patient)).json()
    assert [i["id"] for i in plan["items"]][:2] == ["living_will", "funeral"]

    r = client.post(
        f"{API}/auth/signin", json={"email": "NOI@example.com ", "password": "correct horse"}
    )
    assert r.status_code == 200
    assert r.json()["account"]["id"] == patient["account"]["id"]


def test_wrong_password_and_taken_email(client, patient):
    r = client.post(f"{API}/auth/signin", json={"email": "noi@example.com", "password": "nope"})
    assert (r.status_code, r.json()["detail"]) == (401, "wrong_credentials")
    body = {
        "email": "noi@example.com",
        "password": "another pass",
        "name": "x",
        "consents": ["terms", "privacy"],
    }
    assert client.post(f"{API}/auth/signup", json=body).json()["detail"] == "email_taken"


def test_password_is_not_stored_in_plain_text(patient, db):
    from app.models import Account

    a = db.get(Account, patient["account"]["id"])
    assert "correct horse" not in a.password_hash
    assert a.password_hash.startswith("$argon2")


def last_code(db, email: str) -> str:
    from app.models import OutboxEmail

    mail = db.query(OutboxEmail).filter_by(to=email).order_by(OutboxEmail.created_at.desc()).first()
    return mail.body.split(": ")[1][:6]


def test_forgot_password_by_email_code(client, patient, db):
    # Unknown emails get the same answer, so nobody can probe for accounts.
    assert (
        client.post(f"{API}/auth/forgot/code", json={"email": "nobody@example.com"}).status_code
        == 204
    )
    assert (
        client.post(f"{API}/auth/forgot/code", json={"email": "noi@example.com"}).status_code == 204
    )
    code = last_code(db, "noi@example.com")
    wrong = "000000" if code != "000000" else "111111"
    bad = client.post(
        f"{API}/auth/forgot/reset",
        json={"email": "noi@example.com", "code": wrong, "newPassword": "new password"},
    )
    assert bad.json()["detail"] == "wrong_code"
    ok = client.post(
        f"{API}/auth/forgot/reset",
        json={"email": "noi@example.com", "code": code, "newPassword": "new password"},
    )
    assert ok.status_code == 204
    assert (
        client.post(
            f"{API}/auth/forgot/reset",
            json={"email": "noi@example.com", "code": code, "newPassword": "again pass"},
        ).json()["detail"]
        == "code_expired"
    ), "codes work once"
    r = client.post(
        f"{API}/auth/signin", json={"email": "noi@example.com", "password": "new password"}
    )
    assert r.status_code == 200
    assert client.get(f"{API}/me/plan", headers=auth(patient)).status_code == 401, (
        "a reset signs other devices out"
    )


def test_too_many_wrong_codes_kill_the_code(client, patient, db):
    client.post(f"{API}/auth/forgot/code", json={"email": "noi@example.com"})
    code = last_code(db, "noi@example.com")
    wrong = "000000" if code != "000000" else "111111"
    for _ in range(5):
        client.post(
            f"{API}/auth/forgot/reset",
            json={"email": "noi@example.com", "code": wrong, "newPassword": "new password"},
        )
    ratelimit.reset()  # the rate limit would stop the next try first; test the code limit
    r = client.post(
        f"{API}/auth/forgot/reset",
        json={"email": "noi@example.com", "code": code, "newPassword": "new password"},
    )
    assert r.json()["detail"] == "code_expired"


def test_sign_up_needs_terms_and_privacy_and_verifies_email(client, db):
    body = {"email": "x@example.com", "password": "long enough", "name": "X", "consents": ["terms"]}
    assert client.post(f"{API}/auth/signup", json=body).json()["detail"] == "consent_required"
    s = client.post(
        f"{API}/auth/signup", json={**body, "consents": ["terms", "privacy", "marketing"]}
    ).json()
    assert s["account"]["emailVerified"] is False
    h = auth(s)
    assert (
        client.post(
            f"{API}/me/verify-email", json={"code": last_code(db, "x@example.com")}, headers=h
        ).status_code
        == 204
    )
    assert client.get(f"{API}/me", headers=h).json()["emailVerified"] is True
    kinds = {c["kind"]: c["granted"] for c in client.get(f"{API}/me/consents", headers=h).json()}
    assert kinds == {"terms": True, "privacy": True, "marketing": True, "partner_sharing": False}
    assert (
        client.post(
            f"{API}/me/consents", json={"kind": "privacy", "granted": False}, headers=h
        ).status_code
        == 409
    )
    after = client.post(
        f"{API}/me/consents", json={"kind": "marketing", "granted": False}, headers=h
    ).json()
    assert [c["granted"] for c in after if c["kind"] == "marketing"] == [False]


def test_sign_out_everywhere(client, patient):
    assert client.post(f"{API}/me/sign-out-everywhere", headers=auth(patient)).status_code == 204
    assert client.get(f"{API}/me", headers=auth(patient)).status_code == 401


def test_export_and_delete_my_account(client, patient, db):
    h = auth(patient)
    client.post(
        f"{API}/me/vault",
        json={"kind": "bank", "title": "Savings", "reference": "123-4"},
        headers=h,
    )
    client.post(f"{API}/me/files", files={"file": ("id.pdf", b"%PDF-1.7 hello")}, headers=h)
    data = client.get(f"{API}/me/export", headers=h).json()
    assert data["account"]["email"] == "noi@example.com"
    assert data["vault"][0]["reference"] == "123-4"
    assert data["plan"]["answers"], "the plan is exported"
    assert (
        client.request("DELETE", f"{API}/me", json={"password": "nope"}, headers=h).status_code
        == 401
    )
    assert (
        client.request(
            "DELETE", f"{API}/me", json={"password": "correct horse"}, headers=h
        ).status_code
        == 204
    )
    assert client.get(f"{API}/me", headers=h).status_code == 401
    assert (
        client.post(
            f"{API}/auth/signin", json={"email": "noi@example.com", "password": "correct horse"}
        ).status_code
        == 401
    )
    from app.models import VaultFile, VaultItem

    assert db.query(VaultItem).count() == 0 and db.query(VaultFile).count() == 0


def test_family_joins_with_invitation_and_is_kept_out_of_patient_data(client, patient):
    m = client.post(
        f"{API}/me/family", json={"name": "วิทยา", "relation": "ลูกชาย"}, headers=auth(patient)
    ).json()
    assert m["code"].startswith("MITR-") and not m["joined"]

    info = client.get(f"{API}/invites/{m['code'].lower()}").json()
    assert info["patientName"] == "คุณน้อย ใจดี"

    fam = sign_up(client, email="witaya@example.com", invite=m["code"], name="วิทยา", answers=[])
    assert fam["account"]["role"] == "family"
    assert fam["account"]["patientName"] == "คุณน้อย ใจดี"
    assert client.get(f"{API}/me/plan", **as_(fam, patient)).status_code == 403
    assert client.get(f"{API}/me/files", **as_(fam, patient)).status_code == 403
    members = client.get(f"{API}/me/family", headers=auth(patient)).json()
    assert members[0]["joined"] is True
    assert client.get(f"{API}/invites/{m['code']}").status_code == 404


def test_requests_need_a_valid_token(client):
    assert client.get(f"{API}/me/plan").status_code == 401
    bad = {"Authorization": "Bearer not-a-token"}
    assert client.get(f"{API}/me/plan", headers=bad).status_code == 401
