from tests.conftest import auth, sign_up

API = "/api/v1"
EN = {"Accept-Language": "en"}


def summary(client, session):
    return client.get(f"{API}/me/summary", headers={**auth(session), **EN}).json()


def test_a_new_person_is_told_to_record_a_policy_and_start_a_plan(client):
    s = sign_up(client, email="new@example.com", answers=[], name="New")
    out = summary(client, s)
    assert out["policyCount"] == 0
    assert out["livingWill"] == "none"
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
