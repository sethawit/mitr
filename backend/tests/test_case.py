from app.models import Share, new_id
from tests.conftest import as_, auth, sign_up

API = "/api/v1"


def family(client, patient, permissions=("legacy", "tasks")):
    m = client.post(
        f"{API}/me/family",
        json={"name": "ฟ้า", "relation": "ลูกสาว", "permissions": list(permissions)},
        headers=auth(patient),
    ).json()
    return m, sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="ฟ้า")


def test_a_report_waits_for_staff_and_can_be_cleared(client, patient, admin):
    _, fam = family(client, patient)
    pid = patient["account"]["patientId"]
    r = client.post(
        f"{API}/me/service-requests", json={"kind": "passing", "urgent": True}, **as_(fam, patient)
    )
    assert r.status_code == 200
    req = client.get(f"{API}/admin/requests", headers=admin).json()[0]
    assert (req["urgent"], req["case"]["passingStatus"]) == (True, "reported")
    assert client.get(f"{API}/me/tasks", **as_(fam, patient)).json() == [], (
        "nothing starts on a report"
    )

    client.post(
        f"{API}/admin/patients/{pid}/verify-passing",
        json={"verified": False, "note": "wrong number"},
        headers=admin,
    )
    assert (
        client.get(f"{API}/me/family-view", **as_(fam, patient)).json()["passingStatus"] == "none"
    )


def test_verifying_starts_the_case(client, patient, admin):
    _, fam = family(client, patient)
    pid = patient["account"]["patientId"]
    assert (
        client.post(
            f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
        ).status_code
        == 409
    )
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert len(client.get(f"{API}/me/tasks", **as_(fam, patient)).json()) == 12

    steps = client.patch(
        f"{API}/admin/patients/{pid}/case", json={"step": "transport", "done": True}, headers=admin
    ).json()["steps"]
    assert [s["key"] for s in steps if s["doneAt"]] == ["verified", "transport"]
    assert (
        client.patch(
            f"{API}/admin/patients/{pid}/case",
            json={"step": "verified", "done": False},
            headers=admin,
        ).status_code
        == 422
    )


def test_last_messages_reach_only_their_recipients_after_verification(client, patient, admin):
    fah, fam = family(client, patient)
    pid = patient["account"]["patientId"]
    client.post(
        f"{API}/me/messages",
        json={"recipients": "ฟ้า", "body": "แม่รักลูก", "recipientMemberIds": [fah["id"]]},
        headers=auth(patient),
    )
    client.post(
        f"{API}/me/messages",
        json={
            "recipients": "ฟ้า",
            "body": "สุขสันต์วันเกิดปีหน้า",
            "recipientMemberIds": [fah["id"]],
            "deliver": "date",
            "deliverOn": "2099-01-01T00:00:00Z",
        },
        headers=auth(patient),
    )
    assert client.get(f"{API}/me/legacy/messages", **as_(fam, patient)).json() == []
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    got = client.get(f"{API}/me/legacy/messages", **as_(fam, patient)).json()
    assert [m["body"] for m in got] == ["แม่รักลูก"], "a dated message waits for its date"


def test_memorial_is_private_until_published_after_passing(client, patient, admin):
    _, fam = family(client, patient)
    pid = patient["account"]["patientId"]
    m = client.get(f"{API}/me/memorial", **as_(fam, patient)).json()
    assert client.get(f"{API}/memorials/{m['slug']}").status_code == 404
    body = {"title": "คุณน้อย", "story": "ครูผู้ใจดี", "published": True}
    assert client.put(f"{API}/me/memorial", json=body, headers=auth(patient)).status_code == 409
    client.post(f"{API}/me/memories", json={"text": "แม่ชอบปลูกต้นไม้"}, **as_(fam, patient))
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert client.put(f"{API}/me/memorial", json=body, **as_(fam, patient)).status_code == 403, (
        "members cannot publish"
    )
    client.put(f"{API}/me/memorial", json=body, headers=auth(patient))
    public = client.get(f"{API}/memorials/{m['slug']}").json()
    assert public["story"] == "ครูผู้ใจดี"
    assert [x["text"] for x in public["memories"]] == ["แม่ชอบปลูกต้นไม้"]


def test_a_wrong_verification_is_reversed_by_an_admin_with_a_reason(client, patient, admin, db):
    from app.models import AdminUser, new_id
    from app.security import hash_secret

    fah, fam = family(client, patient)
    pid = patient["account"]["patientId"]
    client.post(
        f"{API}/me/messages",
        json={"recipients": "ฟ้า", "body": "แม่รักลูก", "recipientMemberIds": [fah["id"]]},
        headers=auth(patient),
    )
    m = client.get(f"{API}/me/memorial", **as_(fam, patient)).json()
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    body = {"title": "คุณน้อย", "story": "ครู", "published": True}
    client.put(f"{API}/me/memorial", json=body, headers=auth(patient))
    assert client.get(f"{API}/memorials/{m['slug']}").status_code == 200

    db.add(
        AdminUser(
            id=new_id("adm"),
            email="agent@mitr.app",
            name="Agent",
            password_hash=hash_secret("agent-password"),
            role="agent",
        )
    )
    db.commit()
    token = client.post(
        f"{API}/admin/auth/signin", json={"email": "agent@mitr.app", "password": "agent-password"}
    ).json()["token"]
    url = f"{API}/admin/patients/{pid}/reverse-passing"
    reason = {"note": "The hospital called about a different patient"}
    assert (
        client.post(url, json=reason, headers={"Authorization": f"Bearer {token}"}).status_code
        == 403
    ), "agents cannot reverse"
    assert client.post(url, json={"note": "oops"}, headers=admin).status_code == 422

    done = client.post(url, json=reason, headers=admin).json()
    assert done == {
        "passingStatus": "none",
        "messagesRelocked": 1,
        "tasksCancelled": 12,
        "memorialUnpublished": 1,
    }
    assert client.get(f"{API}/me/legacy/messages", **as_(fam, patient)).json() == []
    assert client.get(f"{API}/memorials/{m['slug']}").status_code == 404
    assert {t["status"] for t in client.get(f"{API}/me/tasks", **as_(fam, patient)).json()} == {
        "cancelled"
    }
    view = client.get(f"{API}/me/family-view", **as_(fam, patient)).json()
    assert (view["passingStatus"], view["caseSteps"][0]["doneAt"]) == ("none", None)
    for who, kind in ((fam, "passing_reversed"), (patient, "passing_reversed_to_you")):
        kinds = [
            n["kind"]
            for n in client.get(f"{API}/me/notifications", headers=auth(who)).json()["items"]
        ]
        assert kind in kinds
    assert client.post(url, json=reason, headers=admin).json()["detail"] == "not_verified"

    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    open_tasks = [
        t
        for t in client.get(f"{API}/me/tasks", **as_(fam, patient)).json()
        if t["status"] == "todo"
    ]
    assert len(open_tasks) == 12, "a later true verification brings the checklist back"


def _kinds(client, who):
    return [
        n["kind"] for n in client.get(f"{API}/me/notifications", headers=auth(who)).json()["items"]
    ]


def test_a_dispute_pauses_what_waited_for_the_verification_until_staff_decide(
    client, patient, admin, db
):
    _, fam = family(client, patient, permissions=("legacy", "tasks", "documents"))
    pid = patient["account"]["patientId"]
    f = client.post(
        f"{API}/me/files",
        files={"file": ("deed.pdf", b"%PDF-1.7 deed")},
        data={"release": "after_passing"},
        headers=auth(patient),
    ).json()
    client.patch(f"{API}/me/files/{f['id']}", json={"audience": "circle"}, headers=auth(patient))

    def opens():
        return client.get(f"{API}/me/files/{f['id']}/content", **as_(fam, patient)).status_code

    def status():
        return client.get(f"{API}/me/family-view", **as_(fam, patient)).json()["passingStatus"]

    def staff(path, **body):
        return client.post(f"{API}/admin/patients/{pid}/{path}", json=body, headers=admin)

    def dispute(who, note="She answered the phone today"):
        return client.post(
            f"{API}/me/passing-report/dispute", json={"note": note}, **as_(who, patient)
        )

    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    assert dispute(fam).status_code == 409, "nothing verified to dispute"
    assert staff("review-passing").json() == {"passingStatus": "under_review"}
    assert status() == "under_review"
    assert "passing_under_review" in _kinds(client, fam)
    assert staff("review-passing").status_code == 200, "taking it twice is harmless"
    assert opens() != 200

    staff("verify-passing", verified=True)
    assert opens() == 200

    stranger = sign_up(client, email="s@example.com", answers=[])
    assert dispute(stranger).status_code == 403
    db.add(
        Share(
            id=new_id("shr"),
            owner_id=pid,
            viewer_id=stranger["account"]["personId"],
            category="legacy",
        )
    )
    db.commit()
    assert dispute(stranger).status_code == 403, "a share is not a place in the circle"
    assert dispute(fam).json() == {"status": "disputed"}
    assert dispute(fam).status_code == 200, "a second tap changes nothing"
    assert status() == "disputed"
    assert opens() != 200, "after-passing files close again while disputed"
    assert "passing_disputed" in _kinds(client, fam)
    disputes = [
        r
        for r in client.get(f"{API}/admin/requests", headers=admin).json()
        if r["kind"] == "passing_dispute"
    ]
    assert [(r["urgent"], r["note"]) for r in disputes] == [(True, "She answered the phone today")]
    assert staff("verify-passing", verified=False).status_code == 409, "a dispute is not a report"
    assert (
        client.patch(
            f"{API}/admin/patients/{pid}/case",
            json={"step": "transport", "done": True},
            headers=admin,
        ).status_code
        == 409
    )

    staff("verify-passing", verified=True)
    assert (status(), opens()) == ("verified", 200)
    assert "passing_upheld" in _kinds(client, fam)
    assert len(client.get(f"{API}/me/tasks", **as_(fam, patient)).json()) == 12, "not started twice"

    dispute(fam)
    assert staff("reverse-passing", note="Hospital confirmed she is alive").status_code == 200
    assert status() == "none"
    assert opens() != 200


def test_the_person_reported_can_withdraw_while_it_is_checked_and_dispute_after(
    client, patient, admin
):
    _, fam = family(client, patient)
    pid = patient["account"]["patientId"]

    def report():
        client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))

    report()
    client.post(f"{API}/admin/patients/{pid}/review-passing", headers=admin)
    r = client.post(f"{API}/me/passing-report/withdraw", headers=auth(patient))
    assert r.json()["status"] == "none"

    report()
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing",
        json={"verified": False, "note": "no answer from hospital"},
        headers=admin,
    )
    assert "passing_not_confirmed" in _kinds(client, fam)

    report()
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert (
        client.post(f"{API}/me/passing-report/withdraw", headers=auth(patient)).status_code == 409
    )
    r = client.post(f"{API}/me/passing-report/dispute", json={}, headers=auth(patient))
    assert r.json() == {"status": "disputed"}
    assert (
        client.post(f"{API}/me/passing-report/withdraw", headers=auth(patient)).status_code == 409
    )
