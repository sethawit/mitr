from tests.conftest import as_, auth, sign_up
from tests.test_policies import POLICY

API = "/api/v1"
EN = {"Accept-Language": "en"}


def setup(client, patient, permissions=("tasks", "policies")):
    pol = client.post(f"{API}/me/policies", json=POLICY, headers=auth(patient)).json()
    m = client.post(
        f"{API}/me/family",
        json={"name": "Fah", "relation": "daughter", "permissions": list(permissions)},
        headers=auth(patient),
    ).json()
    fah = sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")
    return pol, m, fah


def test_a_beneficiary_starts_a_death_claim_and_gets_the_checklist_as_tasks(client, patient, db):
    pol, m, fah = setup(client, patient)
    r = client.post(
        f"{API}/me/claims",
        json={"policyId": pol["id"], "kind": "death"},
        headers={**as_(fah, patient)["headers"], **EN},
        params=as_(fah, patient)["params"],
    )
    assert r.status_code == 201, r.text
    c = r.json()
    assert c["claimContact"]["phone"] and c["status"] == "preparing"
    assert c["tasks"][1]["title"] == "Copy of the death certificate"
    assert {t["assignee"] for t in c["tasks"]} == {m["id"]}

    tasks = client.get(f"{API}/me/tasks", headers=auth(patient)).json()
    assert sum(t["category"] == "claim" for t in tasks) == 6
    # The owner hears that a claim was started on their policy.
    texts = [
        n["text"]
        for n in client.get(f"{API}/me/notifications", headers={**auth(patient), **EN}).json()[
            "items"
        ]
    ]
    assert "Claim Family Term 20: preparing documents" in texts


def test_only_the_owner_or_claimant_records_the_status(client, patient):
    pol, m, fah = setup(client, patient)
    c = client.post(
        f"{API}/me/claims", json={"policyId": pol["id"], "kind": "hospital"}, headers=auth(patient)
    ).json()
    r = client.patch(
        f"{API}/me/claims/{c['id']}", json={"status": "submitted"}, **as_(fah, patient)
    )
    assert r.status_code == 403
    r = client.patch(
        f"{API}/me/claims/{c['id']}", json={"status": "submitted"}, headers=auth(patient)
    )
    assert r.json()["status"] == "submitted"
    assert (
        client.patch(
            f"{API}/me/claims/{c['id']}", json={"status": "won"}, headers=auth(patient)
        ).status_code
        == 422
    )


def test_claims_need_the_policies_share(client, patient):
    pol, _, fah = setup(client, patient, permissions=("tasks",))
    r = client.post(
        f"{API}/me/claims", json={"policyId": pol["id"], "kind": "death"}, **as_(fah, patient)
    )
    assert r.status_code == 403


def test_asking_for_help_puts_the_claim_in_the_console(client, patient, admin):
    pol = client.post(f"{API}/me/policies", json=POLICY, headers=auth(patient)).json()
    c = client.post(
        f"{API}/me/claims", json={"policyId": pol["id"], "kind": "illness"}, headers=auth(patient)
    ).json()
    assert client.get(f"{API}/admin/claims", headers=admin).json() == []
    client.post(f"{API}/me/claims/{c['id']}/help", headers=auth(patient))
    listed = client.get(f"{API}/admin/claims", headers=admin).json()
    assert [x["id"] for x in listed] == [c["id"]]
    assert listed[0]["ownerName"]
