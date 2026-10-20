from app.models import AdminUser, new_id
from app.security import hash_secret
from tests.conftest import as_, auth, sign_up

API = "/api/v1"


def agent(client, db, email="agent@mitr.app"):
    db.add(
        AdminUser(
            id=new_id("adm"),
            email=email,
            name="Agent",
            password_hash=hash_secret("agent-password"),
            role="agent",
        )
    )
    db.commit()
    r = client.post(
        f"{API}/admin/auth/signin", json={"email": email, "password": "agent-password"}
    ).json()
    return {"Authorization": f"Bearer {r['token']}"}, r["admin"]["id"]


def passing_request(client, patient, admin):
    m = client.post(
        f"{API}/me/family", json={"name": "Fah", "relation": "daughter"}, headers=auth(patient)
    ).json()
    fah = sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fah, patient))
    return client.get(f"{API}/admin/requests", headers=admin).json()[0]


def test_assignment_and_agent_scope(client, db, patient, admin):
    req = passing_request(client, patient, admin)
    a_headers, a_id = agent(client, db)
    b_headers, b_id = agent(client, db, "other@mitr.app")

    # Unassigned work is open to every agent.
    assert [r["id"] for r in client.get(f"{API}/admin/requests", headers=a_headers).json()] == [
        req["id"]
    ]
    # An agent takes it; the other agent no longer sees it.
    r = client.patch(
        f"{API}/admin/requests/{req['id']}", json={"assignee": a_id}, headers=a_headers
    )
    assert r.json()["assignedTo"]["id"] == a_id
    assert client.get(f"{API}/admin/requests", headers=b_headers).json() == []
    assert client.get(f"{API}/admin/requests/{req['id']}", headers=b_headers).status_code == 404
    # Agents cannot hand work to someone else; admins can.
    assert (
        client.patch(
            f"{API}/admin/requests/{req['id']}", json={"assignee": b_id}, headers=a_headers
        ).status_code
        == 403
    )
    assert (
        client.patch(
            f"{API}/admin/requests/{req['id']}", json={"assignee": b_id}, headers=admin
        ).status_code
        == 200
    )
    assert [
        r["id"] for r in client.get(f"{API}/admin/requests?mine=true", headers=b_headers).json()
    ] == [req["id"]]


def test_admin_only_screens(client, db, admin):
    a_headers, _ = agent(client, db)
    for path in ("/admin/audit", "/admin/outbox", "/admin/organizations", "/admin/partners"):
        assert client.get(f"{API}{path}", headers=a_headers).status_code == 403, path
        assert client.get(f"{API}{path}", headers=admin).status_code == 200, path
    body = {"email": "new@mitr.app", "name": "New", "password": "long-enough-1", "role": "agent"}
    assert client.post(f"{API}/admin/staff", json=body, headers=a_headers).status_code == 403
    assert client.post(f"{API}/admin/staff", json=body, headers=admin).status_code == 201
    assert any(
        e["action"] == "staff_added" for e in client.get(f"{API}/admin/audit", headers=admin).json()
    )


def test_dashboard_counts(client, patient, admin):
    passing_request(client, patient, admin)
    d = client.get(f"{API}/admin/dashboard", headers=admin).json()
    assert (d["new"], d["funeral"], d["unassigned"], d["mine"]) == (1, 1, 1, 0)
