from datetime import timedelta

from sqlalchemy import select

from app.models import MetricEvent
from tests.conftest import as_, auth, sign_up
from tests.test_family_center import API, join


def ask(client, owner, category="meals", by=None):
    kw = as_(by, owner) if by else {"headers": auth(owner)}
    r = client.post(f"{API}/me/tasks", json={"title": "ส่งข้าวเย็น", "category": category}, **kw)
    assert r.status_code == 200, r.text
    return r.json()["id"]


def claim(client, task, helper, owner):
    assert client.post(f"{API}/me/tasks/{task}/claim", **as_(helper, owner)).status_code == 200


def finish(client, task, who, owner):
    r = client.patch(f"{API}/me/tasks/{task}", json={"status": "done"}, **as_(who, owner))
    assert r.status_code == 200, r.text


def test_weekly_circles_count_help_from_someone_else_only(client, db, admin):
    noi = sign_up(client, email="noi@pilot.mitr.app")
    me, a = join(client, noi, "a@pilot.mitr.app")

    t1 = ask(client, noi)
    claim(client, t1, a, noi)
    finish(client, t1, a, noi)

    own = ask(client, noi)
    claim(client, own, noi, noi)
    finish(client, own, noi, noi)

    plan_step = ask(client, noi, category="care")
    claim(client, plan_step, a, noi)

    by_patch = ask(client, noi)
    r = client.patch(f"{API}/me/tasks/{by_patch}", json={"assignee": me["id"]}, **as_(a, noi))
    assert r.status_code == 200, r.text

    # Asked by a helper, finished by the patient: still someone else.
    for_a = ask(client, noi, by=a)
    finish(client, for_a, noi, noi)

    som = sign_up(client, email="som@pilot.mitr.app")
    _, b = join(client, som, "b@pilot.mitr.app")
    som_task = ask(client, som)
    claim(client, som_task, b, som)
    assert client.post(f"{API}/me/tasks/{som_task}/release", **as_(b, som)).status_code == 200
    claim(client, som_task, b, som)

    demo = sign_up(client, email="noi@example.com")
    _, d = join(client, demo, "d@example.com")
    t = ask(client, demo)
    claim(client, t, d, demo)
    finish(client, t, d, demo)

    for task, waited in ((t1, 30), (som_task, 90)):
        created = db.scalar(
            select(MetricEvent).where(
                MetricEvent.ref == task, MetricEvent.name == "help_request_created"
            )
        )
        created.at -= timedelta(minutes=waited)
    db.commit()

    r = client.get(f"{API}/admin/metrics/help", params={"weeks": 1}, headers=admin)
    assert r.status_code == 200, r.text
    assert r.json() == [
        {
            "week": r.json()[0]["week"],
            "requestsCreated": 5,
            "claimedByOther": 4,
            "completedByOther": 2,
            "circlesAccepted": 2,
            "circlesFulfilled": 1,
            "circlesHelped": 2,
            "medianHoursToClaim": 0.5,  # first claim only,
        }
    ]
    assert (
        len(client.get(f"{API}/admin/metrics/help", params={"weeks": 8}, headers=admin).json()) == 8
    )
    assert client.get(f"{API}/admin/metrics/help").status_code == 401

    stored = {c.name for c in MetricEvent.__table__.columns}
    assert stored == {"id", "name", "patient_id", "ref", "by_other", "demo", "at"}, "no text kept"
