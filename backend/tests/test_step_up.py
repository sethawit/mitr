from datetime import timedelta

from app.security import issue_token
from tests.conftest import bearer, sign_up

API = "/api/v1"


def reauth(client, session, password="correct horse"):
    return client.post(f"{API}/me/reauth", json={"password": password}, headers=bearer(session))


def test_handing_out_records_needs_the_password_again(client, patient, db):
    plain = bearer(patient)

    def invite(headers, **body):
        return client.post(
            f"{API}/me/family", json={"name": "วิทยา", "relation": "ลูกชาย", **body}, headers=headers
        )

    assert invite(plain).status_code == 200, "a default invitation asks nothing"
    assert invite(plain, permissions=["tasks"]).status_code == 200
    for body in ({"role": "coordinator"}, {"permissions": ["documents"]}):
        r = invite(plain, **body)
        assert (r.status_code, r.json()["detail"]) == (403, "reauth_required")
    assert client.get(f"{API}/me/export", headers=plain).status_code == 403

    assert reauth(client, patient, "wrong horse").status_code == 401
    r = reauth(client, patient)
    assert r.json()["expiresIn"] == 600
    stepped = {**plain, "X-Reauth": r.json()["reauthToken"]}
    assert invite(stepped, role="coordinator").status_code == 200
    assert client.get(f"{API}/me/export", headers=stepped).status_code == 200

    m = invite(plain).json()
    patch = lambda headers, **b: client.patch(  # noqa: E731
        f"{API}/me/family/{m['id']}", json=b, headers=headers
    )
    assert patch(plain, permissions=["tasks"]).status_code == 200, "taking away never asks"
    assert patch(plain, permissions=["tasks", "vault"]).status_code == 403
    assert patch(plain, role="coordinator").status_code == 403
    assert patch(stepped, permissions=["tasks", "vault"]).status_code == 200
    assert patch(plain, role="member", permissions=["vault"]).status_code == 200

    other = sign_up(client, email="o@example.com", answers=[])
    theirs = {**plain, "X-Reauth": reauth(client, other).json()["reauthToken"]}
    assert patch(theirs, role="coordinator").status_code == 403, "someone else's token"
    sub = client.get(f"{API}/me", headers=plain).json()["id"]
    old = {**plain, "X-Reauth": issue_token(sub, "reauth", timedelta(seconds=-1))}
    assert patch(old, role="coordinator").status_code == 403, "expired"
    assert patch({**plain, "X-Reauth": patient["token"]}, role="coordinator").status_code == 403, (
        "a sign-in token is not a step-up"
    )

    client.post(f"{API}/me/sign-out-everywhere", headers=plain)
    fresh = client.post(
        f"{API}/auth/signin", json={"email": "noi@example.com", "password": "correct horse"}
    ).json()
    after = {**bearer(fresh), "X-Reauth": stepped["X-Reauth"]}
    assert patch(after, role="coordinator").status_code == 403, "signing out everywhere ends it"
