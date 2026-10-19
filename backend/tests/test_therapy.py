from tests.conftest import auth, sign_up

API = "/api/v1"


def search(client, **q):
    params = {"hospital": "hosp_si", "age": 9, "maxKm": 5, "language": "th", "grief": "true", **q}
    r = client.get(f"{API}/therapists", params=params)
    assert r.status_code == 200, r.text
    return r.json()


def test_search_matches_age_group_and_distance(client, directory):
    assert [t["id"] for t in search(client)] == ["th_child"]
    assert [t["id"] for t in search(client, age=40)] == ["th_adult"]
    assert search(client, age=40, maxKm=0.5) == []
    assert search(client, language="fr") == []


def book(client, patient, mode="after_passing", dates=()):
    r = client.post(
        f"{API}/me/therapy-plans",
        json={
            "therapistId": "th_child",
            "need": {
                "recipientName": "ฟ้า",
                "relation": "child",
                "recipientAge": 9,
                "hospitalId": "hosp_si",
            },
            "sessions": 4,
            "mode": mode,
            "dates": list(dates),
        },
        headers=auth(patient),
    )
    return r


def test_sessions_after_passing_start_once_staff_verify_the_report(
    client, directory, patient, pgw, admin
):
    plan = book(client, patient).json()
    assert plan["status"] == "draft" and plan["therapist"]["licenseNo"] == "LIC-th_child"

    s = client.post(
        f"{API}/me/therapy-plans/{plan['id']}/payments",
        json={"method": "card"},
        headers=auth(patient),
    ).json()
    assert s["amount"] == 4 * 1500
    pgw.paid.add(s["ref"])
    paid = client.get(f"{API}/me/therapy-plans/payments/{s['ref']}", headers=auth(patient)).json()
    assert paid["status"] == "waiting_activation"

    code = client.post(
        f"{API}/me/family",
        json={"name": "วิทยา", "relation": "ลูกชาย", "permissions": ["therapy", "funeral"]},
        headers=auth(patient),
    ).json()["code"]
    fam = sign_up(client, email="w@example.com", invite=code, answers=[])
    view = client.get(f"{API}/me/family-view", headers=auth(fam)).json()
    assert view["passingReportedAt"] is None
    assert [p["status"] for p in view["therapy"]] == ["waiting_activation"]

    r = client.post(f"{API}/me/service-requests", json={"kind": "passing"}, headers=auth(fam))
    assert r.status_code == 200
    assert (
        client.post(
            f"{API}/me/service-requests", json={"kind": "lawyer"}, headers=auth(fam)
        ).status_code
        == 403
    )
    view = client.get(f"{API}/me/family-view", headers=auth(fam)).json()
    assert view["passingStatus"] == "reported"
    assert [p["status"] for p in view["therapy"]] == ["waiting_activation"], (
        "a report alone starts nothing"
    )

    pid = patient["account"]["patientId"]
    r = client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert r.json() == {"passingStatus": "verified"}
    view = client.get(f"{API}/me/family-view", headers=auth(fam)).json()
    assert [p["status"] for p in view["therapy"]] == ["active"]
    assert view["caseSteps"][0]["doneAt"] is not None


def test_with_payments_off_sessions_are_booked_on_confirm(client, directory, patient, db):
    from app.models import ServiceRequest

    plan = book(client, patient).json()
    p = client.post(f"{API}/me/therapy-plans/{plan['id']}/confirm", headers=auth(patient)).json()
    assert p["status"] == "waiting_activation"
    now = book(client, patient, mode="now", dates=["2026-11-02T03:00:00Z"]).json()
    p = client.post(f"{API}/me/therapy-plans/{now['id']}/confirm", headers=auth(patient)).json()
    assert p["status"] == "scheduled"
    assert db.query(ServiceRequest).filter_by(kind="therapy").count() == 2
    again = client.post(f"{API}/me/therapy-plans/{now['id']}/confirm", headers=auth(patient))
    assert again.status_code == 409


def test_booking_now_needs_dates(client, directory, patient):
    assert book(client, patient, mode="now").json()["detail"] == "dates_required"
    ok = book(client, patient, mode="now", dates=["2026-11-02T03:00:00Z"]).json()
    assert ok["dates"] == ["2026-11-02T03:00:00+00:00"]


def test_other_patients_plans_are_not_found(client, directory, patient):
    plan = book(client, patient).json()
    other = sign_up(client, email="other@example.com")
    r = client.post(f"{API}/me/therapy-plans/{plan['id']}/confirm", headers=auth(other))
    assert r.status_code == 404
