from app import jobs
from app.models import OutboxEmail
from tests.conftest import as_, auth, sign_up

API = "/api/v1"
EN = {"Accept-Language": "en"}


def inbox(client, session):
    return client.get(f"{API}/me/notifications", headers={**auth(session), **EN}).json()


def join(client, patient, permissions=("tasks",)):
    m = client.post(
        f"{API}/me/family",
        json={"name": "Fah", "relation": "daughter", "permissions": list(permissions)},
        headers=auth(patient),
    ).json()
    return m, sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")


def test_joining_shares_and_tasks_reach_the_right_person(client, patient):
    m, fah = join(client, patient)
    assert [n["text"] for n in inbox(client, patient)["items"]] == ["Fah joined your family"]

    client.patch(
        f"{API}/me/family/{m['id']}", json={"permissions": ["tasks", "plan"]}, headers=auth(patient)
    )
    client.post(
        f"{API}/me/tasks",
        json={"title": "Call the temple", "assignee": m["id"]},
        headers=auth(patient),
    )
    texts = [n["text"] for n in inbox(client, fah)["items"]]
    assert texts == ["A task for you: Call the temple", "คุณน้อย ใจดี shared with you"]

    # Assigning yourself sends nothing.
    client.post(f"{API}/me/tasks", json={"title": "Mine", "assignee": m["id"]}, **as_(fah, patient))
    assert inbox(client, fah)["unread"] == 2

    client.post(f"{API}/me/notifications/read", json={"all": True}, headers=auth(fah))
    assert inbox(client, fah)["unread"] == 0


def test_a_verified_passing_tells_the_family_and_emails_them(client, patient, admin, db):
    _, fah = join(client, patient)
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fah, patient))
    pid = patient["account"]["personId"]
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    client.patch(
        f"{API}/admin/patients/{pid}/case", json={"step": "transport", "done": True}, headers=admin
    )
    texts = [n["text"] for n in inbox(client, fah)["items"]]
    assert texts[:2] == [
        "Progress: the body has been collected",
        "The Mitr team verified คุณน้อย ใจดี's passing; the checklist is ready",
    ]
    mails = [m.subject for m in db.query(OutboxEmail).filter_by(to="fah@example.com")]
    assert sum("verified" in s for s in mails) == 1, mails


def test_jobs_release_dated_messages_once(client, patient, admin):
    m, fah = join(client, patient, ("legacy",))
    client.post(
        f"{API}/me/messages",
        json={
            "recipients": "Fah",
            "body": "Happy birthday",
            "recipientMemberIds": [m["id"]],
            "deliver": "date",
            "deliverOn": "2020-01-01T00:00:00Z",
        },
        headers=auth(patient),
    )
    assert jobs.run()["messages_released"] == 0, "never before the passing is verified"
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fah, patient))
    client.post(
        f"{API}/admin/patients/{patient['account']['personId']}/verify-passing",
        json={"verified": True},
        headers=admin,
    )
    assert jobs.run()["messages_released"] == 0, "already released on verification"
    assert [n["kind"] for n in inbox(client, fah)["items"]].count("message_released") == 1


def test_someone_reported_as_passed_away_can_say_it_was_a_mistake(client, patient, admin, db):
    _, fah = join(client, patient)
    pid = patient["account"]["personId"]

    def report():
        return client.get(f"{API}/me/passing-report", headers=auth(patient)).json()

    def withdraw():
        return client.post(f"{API}/me/passing-report/withdraw", headers=auth(patient))

    assert withdraw().json()["detail"] == "nothing_reported"
    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fah, patient))
    assert report()["status"] == "reported"
    told = inbox(client, patient)["items"][0]
    assert (told["kind"], told["link"]) == ("passing_reported_to_you", "/home")
    mails = [m.to for m in db.query(OutboxEmail).filter_by(to="noi@example.com")]
    assert mails, "told by email too, in case they do not open the app"
    assert client.get(f"{API}/me/passing-report", **as_(fah, patient)).status_code == 403
    assert (
        client.post(f"{API}/me/passing-report/withdraw", **as_(fah, patient)).status_code == 403
    ), "only the person themself can withdraw it"

    assert withdraw().json() == {"status": "none", "reportedAt": None}
    assert [n["kind"] for n in inbox(client, fah)["items"]][:1] == ["passing_withdrawn"]
    r = client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert r.json()["detail"] == "nothing_reported", "staff cannot verify a withdrawn report"

    client.post(f"{API}/me/service-requests", json={"kind": "passing"}, **as_(fah, patient))
    client.post(
        f"{API}/admin/patients/{pid}/verify-passing", json={"verified": True}, headers=admin
    )
    assert withdraw().json()["detail"] == "already_verified"
    assert report()["status"] == "verified"
