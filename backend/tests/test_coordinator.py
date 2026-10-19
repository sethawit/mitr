from app import ai
from tests.conftest import auth

API = "/api/v1"
EN = {"Accept-Language": "en"}


def test_wishes_draft_without_ai_comes_from_the_plan(client, patient):
    d = client.post(
        f"{API}/me/wishes/draft", json={"messages": []}, headers={**auth(patient), **EN}
    ).json()
    assert d["source"] == "rules"
    assert d["wishes"]["funeral"] == ["I would like a Buddhist ceremony."]
    assert d["wishes"]["care"], "the Living Will wish is there"


def test_ai_draft_keeps_only_known_keys_and_patient_approves(client, patient, monkeypatch):
    monkeypatch.setattr(
        ai,
        "ask_json",
        lambda *a, **k: {
            "care": ["No breathing tube"],
            "funeral": ["White flowers"],
            "bogus": ["x"],
        },
    )
    msgs = [{"from": "patient", "text": "no tube please, and white flowers"}]
    d = client.post(f"{API}/me/wishes/draft", json={"messages": msgs}, headers=auth(patient)).json()
    assert d["source"] == "ai" and "bogus" not in d["wishes"]
    saved = client.put(f"{API}/me/wishes", json=d["wishes"], headers=auth(patient)).json()
    assert saved["approvedAt"] and saved["wishes"]["care"] == ["No breathing tube"]
    assert client.get(f"{API}/me/wishes", headers=auth(patient)).json()["wishes"]["funeral"] == [
        "White flowers"
    ]


def test_family_brief_and_staff_summary_fall_back_to_rules(client, patient, admin):
    client.post(f"{API}/me/tasks", json={"title": "Call the temple"}, headers=auth(patient))
    brief = client.get(f"{API}/me/brief", headers={**auth(patient), **EN}).json()
    assert brief["source"] == "rules" and "Call the temple" in brief["brief"]
    client.post(f"{API}/me/service-requests", json={"kind": "lawyer"}, headers=auth(patient))
    rid = client.get(f"{API}/admin/requests", headers=admin).json()[0]["id"]
    s = client.get(
        f"{API}/admin/requests/{rid}/summary", params={"lang": "en"}, headers=admin
    ).json()
    assert s["source"] == "rules" and "Next: refer a lawyer" in s["summary"]
    th = client.get(f"{API}/admin/requests/{rid}/summary", headers=admin).json()
    assert "ถัดไป: ส่งต่อทนาย" in th["summary"]
