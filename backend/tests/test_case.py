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
