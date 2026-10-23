from app.models import Activity, VaultItem
from tests.conftest import as_, auth, sign_up

API = "/api/v1"


def join(client, patient, email, role="member", permissions=None, name="วิทยา"):
    body = {"name": name, "relation": "ลูกชาย", "role": role}
    if permissions is not None:
        body["permissions"] = permissions
    m = client.post(f"{API}/me/family", json=body, headers=auth(patient)).json()
    return m, sign_up(client, email=email, invite=m["code"], answers=[], name=name)


def test_family_sees_only_what_the_patient_granted(client, patient):
    _, fam = join(client, patient, "w@example.com", permissions=["tasks"])
    assert client.get(f"{API}/me/plan", **as_(fam, patient)).status_code == 403
    assert client.get(f"{API}/me/tasks", **as_(fam, patient)).status_code == 200
    m = client.get(f"{API}/me/family", headers=auth(patient)).json()[0]
    client.patch(
        f"{API}/me/family/{m['id']}", json={"permissions": ["tasks", "plan"]}, headers=auth(patient)
    )
    assert client.get(f"{API}/me/plan", **as_(fam, patient)).status_code == 200
    assert (
        client.put(f"{API}/me/plan", json={"answers": []}, **as_(fam, patient)).status_code == 403
    )
    assert client.get(f"{API}/me/family", **as_(fam, patient)).json()[0]["code"] == "", (
        "codes stay with the patient"
    )


def test_one_coordinator_who_sees_everything(client, patient):
    a, coord = join(client, patient, "a@example.com", role="coordinator", permissions=[])
    b, _ = join(client, patient, "b@example.com", role="coordinator", name="มาลี")
    roles = {
        m["id"]: m["role"] for m in client.get(f"{API}/me/family", headers=auth(patient)).json()
    }
    assert roles == {a["id"]: "member", b["id"]: "coordinator"}
    client.patch(f"{API}/me/family/{a['id']}", json={"role": "coordinator"}, headers=auth(patient))
    assert client.get(f"{API}/me/plan", **as_(coord, patient)).status_code == 200
    assert (
        client.get(f"{API}/me/family-view", **as_(coord, patient)).json()["role"] == "coordinator"
    )
    assert (
        client.patch(
            f"{API}/me/family/{a['id']}", json={"permissions": ["cars"]}, headers=auth(patient)
        ).status_code
        == 422
    )


def test_shared_tasks(client, patient, db):
    member, fam = join(client, patient, "w@example.com")
    t = client.post(
        f"{API}/me/tasks",
        json={
            "title": "นัดวัด",
            "category": "funeral",
            "assignee": member["id"],
            "dueOn": "2026-11-01T03:00:00Z",
        },
        headers=auth(patient),
    ).json()
    assert t["assignee"] == member["id"]
    assert client.get(f"{API}/me/family-view", **as_(fam, patient)).json()["myOpenTasks"] == 1

    done = client.patch(
        f"{API}/me/tasks/{t['id']}", json={"status": "done"}, **as_(fam, patient)
    ).json()
    assert (done["status"], done["doneBy"]) == ("done", "วิทยา")
    assert (
        client.patch(
            f"{API}/me/tasks/{t['id']}", json={"title": "x"}, **as_(fam, patient)
        ).status_code
        == 403
    )
    assert client.delete(f"{API}/me/tasks/{t['id']}", **as_(fam, patient)).status_code == 403
    assert (
        client.post(
            f"{API}/me/tasks", json={"title": "x", "assignee": "fm_nobody"}, headers=auth(patient)
        ).status_code
        == 422
    )

    feed = client.get(f"{API}/me/activity", **as_(fam, patient)).json()
    assert [a["kind"] for a in feed][:2] == ["task_done", "task_added"]
    assert db.query(Activity).count() >= 3


def test_after_loss_checklist_is_added_once_and_follows_the_language(client, patient):
    r = client.post(f"{API}/me/tasks/after-loss", headers=auth(patient)).json()
    assert r["added"] == 12
    again = client.post(f"{API}/me/tasks/after-loss", headers=auth(patient)).json()
    assert again["added"] == 0
    en = client.get(f"{API}/me/tasks", headers={**auth(patient), "Accept-Language": "en"}).json()
    titles = [t["title"] for t in en]
    assert "Register the death and get the death certificate" in titles
    assert all(t["fromChecklist"] for t in en)


def test_vault_references_are_encrypted_and_released_after_passing(client, patient, admin, db):
    _, fam = join(client, patient, "w@example.com", permissions=["vault"])
    item = {
        "kind": "insurance",
        "title": "ประกันชีวิต",
        "provider": "บริษัท ก",
        "reference": "POL-77881",
        "instructions": "โทรหาตัวแทน",
    }
    v = client.post(f"{API}/me/vault", json=item, headers=auth(patient)).json()
    assert v["reference"] == "POL-77881"
    assert "POL-77881" not in db.get(VaultItem, v["id"]).reference_enc
    client.post(
        f"{API}/me/vault",
        json={**item, "title": "บัญชีออม", "kind": "bank", "release": "now"},
        headers=auth(patient),
    )
    assert [x["title"] for x in client.get(f"{API}/me/vault", **as_(fam, patient)).json()] == [
        "บัญชีออม"
    ]

    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fam, patient))
    client.post(
        f"{API}/admin/patients/{patient['account']['patientId']}/verify-passing",
        json={"verified": True},
        headers=admin,
    )
    assert len(client.get(f"{API}/me/vault", **as_(fam, patient)).json()) == 2


def test_a_held_task_cannot_be_taken_by_someone_else(client, patient):
    a, fa = join(client, patient, "a@example.com")
    b, fb = join(client, patient, "b@example.com", name="มาลี")
    t = client.post(f"{API}/me/tasks", json={"title": "พาไปหาหมอ"}, headers=auth(patient)).json()

    first = client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient))
    assert first.status_code == 200 and first.json()["assignee"] == a["id"]
    second = client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fb, patient))
    assert (second.status_code, second.json()["detail"]) == (409, "already_taken")
    sneak = client.patch(
        f"{API}/me/tasks/{t['id']}", json={"assignee": b["id"]}, **as_(fb, patient)
    )
    assert sneak.status_code == 409
    assert client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient)).status_code == 200, (
        "claiming again is a no-op for the holder"
    )

    assert client.post(f"{API}/me/tasks/{t['id']}/release", **as_(fb, patient)).status_code == 409
    freed = client.post(f"{API}/me/tasks/{t['id']}/release", **as_(fa, patient)).json()
    assert freed["assignee"] is None
    assert (
        client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fb, patient)).json()["assignee"]
        == b["id"]
    )

    feed = [x["kind"] for x in client.get(f"{API}/me/activity", headers=auth(patient)).json()]
    assert feed[:3] == ["task_claimed", "task_released", "task_claimed"]
    notes = client.get(f"{API}/me/notifications", headers=auth(patient)).json()
    assert any(n["kind"] == "task_claimed" for n in notes["items"])


def test_stale_edits_and_closed_tasks_are_refused(client, patient):
    _, fam = join(client, patient, "a@example.com")
    t = client.post(f"{API}/me/tasks", json={"title": "x"}, headers=auth(patient)).json()
    assert t["version"] == 0
    moved = client.patch(
        f"{API}/me/tasks/{t['id']}", json={"title": "y", "version": 0}, headers=auth(patient)
    ).json()
    assert moved["version"] == 1
    stale = client.patch(
        f"{API}/me/tasks/{t['id']}", json={"title": "z", "version": 0}, headers=auth(patient)
    )
    assert (stale.status_code, stale.json()["detail"]) == (409, "task_changed")

    assert (
        client.patch(
            f"{API}/me/tasks/{t['id']}", json={"status": "cancelled"}, **as_(fam, patient)
        ).status_code
        == 403
    )
    client.patch(f"{API}/me/tasks/{t['id']}", json={"status": "cancelled"}, headers=auth(patient))
    closed = client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fam, patient))
    assert (closed.status_code, closed.json()["detail"]) == (409, "task_closed")


def test_invite_codes_expire_and_can_be_replaced(client, patient, db):
    from datetime import timedelta

    from app.models import FamilyMember, now

    m = client.post(
        f"{API}/me/family", json={"name": "วิทยา", "relation": "ลูกชาย"}, headers=auth(patient)
    ).json()
    assert m["codeExpiresAt"]
    preview = client.get(f"{API}/invites/{m['code']}").json()
    assert "name" not in preview and preview["relation"] == "ลูกชาย"

    fresh = client.post(f"{API}/me/family/{m['id']}/code", headers=auth(patient)).json()
    assert fresh["code"] != m["code"]
    assert client.get(f"{API}/invites/{m['code']}").status_code == 404, "the old code is dead"

    row = db.get(FamilyMember, m["id"])
    row.code_expires_at = now() - timedelta(minutes=1)
    db.commit()
    assert client.get(f"{API}/invites/{fresh['code']}").status_code == 404
    late = client.post(
        f"{API}/auth/signup",
        json={
            "email": "late@example.com",
            "password": "correct horse",
            "name": "x",
            "consents": ["terms", "privacy"],
            "inviteCode": fresh["code"],
        },
    )
    assert (late.status_code, late.json()["detail"]) == (400, "invalid_invite")

    again = client.post(f"{API}/me/family/{m['id']}/code", headers=auth(patient)).json()
    _ = sign_up(client, email="w@example.com", invite=again["code"], answers=[])
    assert client.post(f"{API}/me/family/{m['id']}/code", headers=auth(patient)).status_code == 409


def test_a_help_request_place_is_for_the_helper_and_managers_only(client, patient):
    _, fa = join(client, patient, "a@example.com", permissions=["tasks"])
    _, fb = join(client, patient, "b@example.com", permissions=["tasks"], name="มาลี")
    t = client.post(
        f"{API}/me/tasks",
        json={"title": "Drive to clinic", "category": "transport", "place": "12 Soi Ari"},
        headers=auth(patient),
    ).json()
    assert t["place"] == "12 Soi Ari"
    seen = client.get(f"{API}/me/tasks", **as_(fb, patient)).json()[0]
    assert (seen["place"], seen["placeHidden"]) == (None, True), "others learn only that one exists"
    taken = client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient)).json()
    assert taken["place"] == "12 Soi Ari"
    assert client.get(f"{API}/me/tasks", **as_(fb, patient)).json()[0]["place"] is None
    assert (
        client.post(
            f"{API}/me/tasks", json={"title": "x", "category": "cars"}, headers=auth(patient)
        ).status_code
        == 422
    )


def test_a_helper_hears_when_the_time_or_place_changes_or_it_is_cancelled(client, patient):
    _, fa = join(client, patient, "a@example.com", permissions=["tasks"])
    t = client.post(
        f"{API}/me/tasks",
        json={"title": "Bring dinner", "category": "meals", "dueOn": "2026-11-01T11:00:00Z"},
        headers=auth(patient),
    ).json()
    client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient))

    def kinds():
        return [
            n["kind"]
            for n in client.get(f"{API}/me/notifications", headers=auth(fa)).json()["items"]
        ]

    client.patch(
        f"{API}/me/tasks/{t['id']}", json={"dueOn": "2026-11-01T11:00:00Z"}, headers=auth(patient)
    )
    assert "task_changed" not in kinds(), "the same time again is not a change"
    client.patch(f"{API}/me/tasks/{t['id']}", json={"place": "Home"}, headers=auth(patient))
    assert kinds().count("task_changed") == 1
    note = client.get(f"{API}/me/notifications", headers=auth(fa)).json()["items"][0]
    assert note["link"] == f"/care/tasks?for={t['patientId']}"
    client.patch(f"{API}/me/tasks/{t['id']}", json={"status": "cancelled"}, headers=auth(patient))
    assert "task_cancelled" in kinds()


def test_a_helper_closes_only_their_own_or_open_requests(client, patient):
    _, fa = join(client, patient, "a@example.com", permissions=["tasks"])
    _, fb = join(client, patient, "b@example.com", permissions=["tasks"], name="มาลี")
    t = client.post(f"{API}/me/tasks", json={"title": "Pharmacy"}, headers=auth(patient)).json()
    client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient))
    done = client.patch(f"{API}/me/tasks/{t['id']}", json={"status": "done"}, **as_(fb, patient))
    assert (done.status_code, done.json()["detail"]) == (403, "not_yours")
    assert (
        client.patch(
            f"{API}/me/tasks/{t['id']}", json={"place": "x"}, **as_(fa, patient)
        ).status_code
        == 403
    )
    assert (
        client.patch(
            f"{API}/me/tasks/{t['id']}", json={"status": "done"}, **as_(fa, patient)
        ).json()["status"]
        == "done"
    )
    again = client.patch(f"{API}/me/tasks/{t['id']}", json={"status": "todo"}, **as_(fa, patient))
    assert again.json()["status"] == "todo", "the helper may reopen what they finished"


def test_a_request_for_several_helpers_fills_one_place_each(client, patient):
    a, fa = join(client, patient, "a@example.com", permissions=["tasks"])
    b, fb = join(client, patient, "b@example.com", permissions=["tasks"], name="มาลี")
    _, fc = join(client, patient, "c@example.com", permissions=["tasks"], name="ต้น")
    t = client.post(
        f"{API}/me/tasks",
        json={"title": "Meal rota", "category": "meals", "place": "Home", "helpersNeeded": 2},
        headers=auth(patient),
    ).json()
    assert (t["helpersNeeded"], t["helpers"], t["assignee"]) == (2, [], None)

    def claim(fam):
        return client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fam, patient))

    first = claim(fa).json()
    assert (first["helpers"], first["place"]) == ([a["id"]], "Home")
    assert claim(fa).json()["helpers"] == [a["id"]], "taking it twice holds one place"
    assert claim(fb).json()["helpers"] == [a["id"], b["id"]]
    full = claim(fc)
    assert (full.status_code, full.json()["detail"]) == (409, "already_taken")
    seen = client.get(f"{API}/me/tasks", **as_(fc, patient)).json()[0]
    assert seen["place"] is None, "the place stays with the helpers"
    views = [client.get(f"{API}/me/family-view", **as_(f, patient)).json() for f in (fa, fc)]
    assert [v["myOpenTasks"] for v in views] == [1, 0]

    client.patch(f"{API}/me/tasks/{t['id']}", json={"place": "Clinic"}, headers=auth(patient))
    for fam, told in ((fa, 1), (fb, 1), (fc, 0)):
        kinds = [
            n["kind"]
            for n in client.get(f"{API}/me/notifications", headers=auth(fam)).json()["items"]
        ]
        assert kinds.count("task_changed") == told, "every helper hears of a change"

    done = client.patch(f"{API}/me/tasks/{t['id']}", json={"status": "done"}, **as_(fc, patient))
    assert done.json()["detail"] == "not_yours"
    gave = client.post(f"{API}/me/tasks/{t['id']}/release", **as_(fa, patient)).json()
    assert gave["helpers"] == [b["id"]]
    assert claim(fc).json()["helpers"] == [b["id"], _member_of(client, patient, "ต้น")]
    assert client.post(f"{API}/me/tasks/{t['id']}/release", **as_(fa, patient)).status_code == 409


def test_resizing_a_request_never_drops_someone_who_said_yes(client, patient):
    a, fa = join(client, patient, "a@example.com", permissions=["tasks"])
    b, fb = join(client, patient, "b@example.com", permissions=["tasks"], name="มาลี")
    t = client.post(f"{API}/me/tasks", json={"title": "Move house"}, headers=auth(patient)).json()
    client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fa, patient))

    def resize(n, **extra):
        return client.patch(
            f"{API}/me/tasks/{t['id']}", json={"helpersNeeded": n, **extra}, headers=auth(patient)
        )

    grown = resize(3).json()
    assert (grown["assignee"], grown["helpers"]) == (None, [a["id"]]), "the one helper keeps it"
    client.post(f"{API}/me/tasks/{t['id']}/claim", **as_(fb, patient))
    assert resize(1).json()["detail"] == "more_helpers_than_that"
    assert resize(2).json()["helpers"] == [a["id"], b["id"]]
    assert resize(2, assignee=a["id"]).json()["detail"] == "helpers_sign_up_themselves"
    assert (
        client.patch(
            f"{API}/me/tasks/{t['id']}", json={"helpersNeeded": 5}, **as_(fa, patient)
        ).status_code
        == 403
    ), "only the patient or coordinator sets how many"
    bad = client.post(
        f"{API}/me/tasks",
        json={"title": "x", "helpersNeeded": 2, "assignee": a["id"]},
        headers=auth(patient),
    )
    assert bad.json()["detail"] == "helpers_sign_up_themselves"
    client.post(f"{API}/me/tasks/{t['id']}/release", **as_(fb, patient))
    shrunk = resize(1).json()
    assert (shrunk["assignee"], shrunk["helpers"]) == (a["id"], [])


def _member_of(client, patient, name):
    members = client.get(f"{API}/me/family", headers=auth(patient)).json()
    return next(m["id"] for m in members if m["name"] == name)


def test_two_people_taking_the_last_place_at_once_do_not_both_get_it(client, patient):
    from app.db import SessionLocal
    from app.models import Task
    from app.routers.care import _swap_helpers

    t = client.post(
        f"{API}/me/tasks", json={"title": "Rota", "helpersNeeded": 2}, headers=auth(patient)
    ).json()
    mine, theirs = SessionLocal(), SessionLocal()
    try:
        stale = mine.get(Task, t["id"])
        _swap_helpers(theirs, theirs.get(Task, t["id"]), lambda h: h + ["fm_other"])
        theirs.commit()
        assert _swap_helpers(mine, stale, lambda h: h + ["fm_me"] if len(h) < 2 else None), (
            "a stale copy is re-read, not written over"
        )
        mine.commit()
        assert stale.helpers == ["fm_other", "fm_me"]
        full = _swap_helpers(mine, stale, lambda h: h + ["fm_third"] if len(h) < 2 else None)
        assert not full, "the re-read sees no place left"
    finally:
        mine.close()
        theirs.close()


def test_the_owner_revokes_an_invite_nobody_has_used(client, patient, db):
    from app.models import FamilyMember

    def invite(role="member"):
        return client.post(
            f"{API}/me/family",
            json={"name": "วิทยา", "relation": "ลูกชาย", "role": role},
            headers=auth(patient),
        ).json()

    def revoke(m, who=patient):
        return client.delete(f"{API}/me/family/{m['id']}/invite", headers=auth(who))

    m = invite(role="coordinator")
    stranger = sign_up(client, email="s@example.com", answers=[])
    assert revoke(m, stranger).status_code == 404, "only the owner"
    assert revoke(m).status_code == 204
    assert revoke(m).status_code == 204, "revoking twice is harmless"
    assert client.get(f"{API}/invites/{m['code']}").status_code == 404
    assert (
        client.post(f"{API}/me/join", json={"code": m["code"]}, headers=auth(stranger)).status_code
        == 400
    )
    assert client.get(f"{API}/me/family", headers=auth(patient)).json() == []
    assert client.post(f"{API}/me/family/{m['id']}/code", headers=auth(patient)).status_code == 404
    assert (
        client.patch(
            f"{API}/me/family/{m['id']}", json={"role": "coordinator"}, headers=auth(patient)
        ).status_code
        == 404
    )
    row = db.get(FamilyMember, m["id"])
    assert (row.revoked_at is not None, row.role) == (True, "member"), "kept, no longer leading"

    joined, _ = join(client, patient, "j@example.com")
    assert revoke(joined).status_code == 409
