from tests.conftest import COMPLETE_ANSWERS, auth, sign_up
from tests.test_family_center import as_, join

API = "/api/v1"
EN = {"Accept-Language": "en"}


def summary(client, session):
    return client.get(f"{API}/me/summary", headers={**auth(session), **EN}).json()


def test_a_new_person_is_told_to_record_a_policy_and_start_a_plan(client):
    s = sign_up(client, email="new@example.com", answers=[], name="New")
    out = summary(client, s)
    assert out["policyCount"] == 0
    assert out["livingWill"] == "not_started"
    assert [x["kind"] for x in out["nextSteps"]] == ["add_policy", "plan", "explore"]


def test_policies_change_the_numbers_and_the_suggestions(client, patient):
    from datetime import UTC, datetime, timedelta

    soon = (datetime.now(UTC) + timedelta(days=10, hours=1)).isoformat()
    base = {"insurerId": "ins_demo_life", "kind": "life", "coverage": 1_000_000}
    client.post(
        f"{API}/me/policies",
        json={**base, "product": "Term A", "renewsOn": soon},
        headers=auth(patient),
    )
    client.post(
        f"{API}/me/policies",
        json={**base, "product": "Term B", "beneficiaries": [{"name": "Fah", "share": 100}]},
        headers=auth(patient),
    )
    out = summary(client, patient)
    assert (out["policyCount"], out["lifeCover"], out["beneficiariesRecorded"]) == (2, 2_000_000, 1)
    assert [r["name"] for r in out["renewals"]] == ["Term A"]
    texts = [x["text"] for x in out["nextSteps"]]
    assert texts[:2] == ["Term A renews in 10 days", "Name the beneficiaries of Term A"]
    assert "explore" not in [x["kind"] for x in out["nextSteps"]]


def test_the_living_will_moves_only_on_what_the_person_did_or_told_us(client, patient):
    def lw():
        return client.get(f"{API}/me/living-will", headers=auth(patient)).json()

    def steps():
        return [x["kind"] for x in summary(client, patient)["nextSteps"]]

    assert lw() == {"status": "not_started", "openedAt": None}
    assert "living_will" in steps()
    opened = client.post(f"{API}/me/living-will/opened", headers=auth(patient)).json()
    assert opened["status"] == "opened_official_site" and opened["openedAt"]
    assert "living_will" in steps(), "going to the site is not having made one"

    tick = f"{API}/me/plan/items/living_will"
    client.patch(tick, json={"done": True}, headers=auth(patient))
    assert lw()["status"] == "user_reported_complete"
    assert summary(client, patient)["livingWill"] == "user_reported_complete"
    assert "living_will" not in steps()
    client.patch(tick, json={"done": False}, headers=auth(patient))
    assert lw()["status"] == "opened_official_site"

    _, fam = join(client, patient, "c@example.com", role="coordinator")
    seen = client.get(f"{API}/me/living-will", **as_(fam, patient))
    assert seen.json()["status"] == "opened_official_site", "the plan share shows it"
    r = client.post(f"{API}/me/living-will/opened", **as_(fam, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")


def test_saying_so_in_the_conversation_counts_as_telling_us(client):
    made = [{"questionId": "lw_status", "optionIds": ["made"]}]
    s = sign_up(
        client, email="made@example.com", answers=COMPLETE_ANSWERS[:2] + made + COMPLETE_ANSWERS[3:]
    )
    assert (
        client.get(f"{API}/me/living-will", headers=auth(s)).json()["status"]
        == "user_reported_complete"
    )
