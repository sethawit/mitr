from tests.conftest import auth, sign_up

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
        "securityQuestion": "care_most",
        "securityAnswer": "x",
    }
    assert client.post(f"{API}/auth/signup", json=body).json()["detail"] == "email_taken"


def test_password_is_not_stored_in_plain_text(patient, db):
    from app.models import Account

    a = db.get(Account, patient["account"]["id"])
    assert "correct horse" not in a.password_hash
    assert a.password_hash.startswith("$argon2")


def test_forgot_password(client, patient):
    q = client.post(f"{API}/auth/forgot/question", json={"email": "noi@example.com"}).json()
    assert q == {"securityQuestion": "care_most"}
    bad = client.post(
        f"{API}/auth/forgot/reset",
        json={"email": "noi@example.com", "securityAnswer": "wrong", "newPassword": "new password"},
    )
    assert bad.json()["detail"] == "wrong_answer"
    ok = client.post(
        f"{API}/auth/forgot/reset",
        json={
            "email": "noi@example.com",
            "securityAnswer": "  น้ำใส ",
            "newPassword": "new password",
        },
    )
    assert ok.status_code == 204
    r = client.post(
        f"{API}/auth/signin", json={"email": "noi@example.com", "password": "new password"}
    )
    assert r.status_code == 200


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
    assert client.get(f"{API}/me/plan", headers=auth(fam)).status_code == 403
    assert client.get(f"{API}/me/files", headers=auth(fam)).status_code == 403
    members = client.get(f"{API}/me/family", headers=auth(patient)).json()
    assert members[0]["joined"] is True
    assert client.get(f"{API}/invites/{m['code']}").status_code == 404


def test_requests_need_a_valid_token(client):
    assert client.get(f"{API}/me/plan").status_code == 401
    bad = {"Authorization": "Bearer not-a-token"}
    assert client.get(f"{API}/me/plan", headers=bad).status_code == 401
