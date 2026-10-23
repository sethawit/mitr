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


def test_sharing_a_file_with_more_people_needs_the_password_again(client, patient):
    plain = bearer(patient)
    a = client.post(f"{API}/me/family", json={"name": "ก", "relation": "ลูก"}, headers=plain).json()
    b = client.post(f"{API}/me/family", json={"name": "ข", "relation": "ลูก"}, headers=plain).json()
    f = client.post(
        f"{API}/me/files",
        files={"file": ("deed.pdf", b"%PDF-1.7 deed")},
        data={"release": "now"},
        headers=plain,
    ).json()

    def share(headers, **body):
        return client.patch(f"{API}/me/files/{f['id']}", json=body, headers=headers)

    def shown():
        return client.get(f"{API}/me/files", headers=plain).json()[0]["sharedWith"]

    r = share(plain, audience="selected", sharedWith=[a["id"]])
    assert (r.status_code, r.json()["detail"]) == (403, "reauth_required")
    assert shown() == [], "a refused change is not saved"
    stepped = {**plain, "X-Reauth": reauth(client, patient).json()["reauthToken"]}
    assert share(stepped, audience="selected", sharedWith=[a["id"], b["id"]]).status_code == 200
    assert share(plain, sharedWith=[b["id"]]).status_code == 200, "taking away never asks"
    assert share(plain, note="the house deed").status_code == 200
    assert share(plain, sharedWith=[a["id"]]).status_code == 403, "a swap gives a access"

    kept = client.post(
        f"{API}/me/files", files={"file": ("will.pdf", b"%PDF-1.7 will")}, headers=plain
    ).json()
    r = client.patch(
        f"{API}/me/files/{kept['id']}",
        json={"audience": "selected", "sharedWith": [a["id"]]},
        headers=plain,
    )
    assert r.status_code == 200, "kept until after the passing, nobody can open it yet"
    r = client.patch(f"{API}/me/files/{kept['id']}", json={"release": "now"}, headers=plain)
    assert r.status_code == 403, "releasing it now opens it to a"
