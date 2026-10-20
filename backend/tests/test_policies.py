from app import jobs
from app.models import Notification, Policy
from tests.conftest import as_, auth, sign_up

API = "/api/v1"

POLICY = {
    "insurerId": "ins_demo_life",
    "product": "Family Term 20",
    "kind": "life",
    "number": "DL-4471-2093",
    "coverage": 2_000_000,
    "premium": 18_400,
    "frequency": "yearly",
    "renewsOn": "2099-01-01T00:00:00Z",
    "beneficiaries": [
        {"name": "Fah", "relationship": "daughter", "share": 60},
        {"name": "Ton", "relationship": "son", "share": 40},
    ],
}


def test_owner_records_a_policy_with_beneficiaries(client, patient, db):
    r = client.post(f"{API}/me/policies", json=POLICY, headers=auth(patient))
    assert r.status_code == 201, r.text
    p = r.json()
    assert p["insurerName"] == "Demo Life Assurance"
    assert p["claimContact"]["phone"]
    assert [b["share"] for b in p["beneficiaries"]] == [60, 40]
    # The number is encrypted at rest.
    assert "DL-4471" not in db.get(Policy, p["id"]).number_enc

    edited = {**POLICY, "beneficiaries": [{"name": "Fah", "share": 100}]}
    r = client.put(f"{API}/me/policies/{p['id']}", json=edited, headers=auth(patient))
    assert [b["name"] for b in r.json()["beneficiaries"]] == ["Fah"]


def test_shares_over_100_and_unknown_insurer_are_refused(client, patient):
    over = {**POLICY, "beneficiaries": [{"name": "A", "share": 70}, {"name": "B", "share": 40}]}
    assert client.post(f"{API}/me/policies", json=over, headers=auth(patient)).status_code == 422
    unknown = {**POLICY, "insurerId": "ins_nope"}
    assert client.post(f"{API}/me/policies", json=unknown, headers=auth(patient)).status_code == 422


def test_family_sees_policies_only_with_the_policies_share(client, patient):
    client.post(f"{API}/me/policies", json=POLICY, headers=auth(patient))
    m = client.post(
        f"{API}/me/family",
        json={"name": "Fah", "relation": "daughter", "permissions": ["tasks"]},
        headers=auth(patient),
    ).json()
    fah = sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")
    assert client.get(f"{API}/me/policies", **as_(fah, patient)).status_code == 403

    client.patch(
        f"{API}/me/family/{m['id']}",
        json={"permissions": ["tasks", "policies"]},
        headers=auth(patient),
    )
    seen = client.get(f"{API}/me/policies", **as_(fah, patient)).json()
    assert [p["product"] for p in seen] == ["Family Term 20"]
    # Seeing is not editing.
    assert client.post(f"{API}/me/policies", json=POLICY, **as_(fah, patient)).status_code == 403
    assert client.delete(f"{API}/me/policies/{seen[0]['id']}", headers=auth(fah)).status_code == 404


def test_renewal_reminders_go_once_at_30_and_7_days(client, patient, db):
    from datetime import UTC, datetime, timedelta

    soon = (datetime.now(UTC) + timedelta(days=20, hours=1)).isoformat()
    client.post(f"{API}/me/policies", json={**POLICY, "renewsOn": soon}, headers=auth(patient))
    assert jobs.run()["renewal_reminders"] == 1
    assert jobs.run()["renewal_reminders"] == 0
    texts = [n.params for n in db.query(Notification).filter_by(kind="renewal_due")]
    assert texts == [{"policy": "Family Term 20", "days": 20}]


def test_family_protection_says_none_recorded_not_uninsured(client, patient):
    fam_member = client.post(
        f"{API}/me/family",
        json={"name": "Fah", "relation": "daughter", "permissions": ["tasks"]},
        headers=auth(patient),
    ).json()
    fah = sign_up(
        client, email="fah@example.com", invite=fam_member["code"], answers=[], name="Fah"
    )

    def view():
        return client.get(f"{API}/me/family/protection", headers=auth(fah)).json()[0]

    assert view()["status"] == "not_shared"
    client.patch(
        f"{API}/me/family/{fam_member['id']}",
        json={"permissions": ["tasks", "policies"]},
        headers=auth(patient),
    )
    assert (view()["status"], view()["policyCount"]) == ("none_recorded", 0)
    client.post(f"{API}/me/policies", json=POLICY, headers=auth(patient))
    v = view()
    assert (v["status"], v["policyCount"], v["lifeCover"]) == ("recorded", 1, 2_000_000)
    assert v["nextRenewal"]["name"] == "Family Term 20"

    # The owner sees what each member shares back.
    listed = client.get(f"{API}/me/family", headers=auth(patient)).json()
    assert listed[0]["sharesWithMe"] == []
