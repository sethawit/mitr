from tests.conftest import as_, auth, sign_up

API = "/api/v1"
EN = {"Accept-Language": "en"}


def test_goals_against_cover_become_questions_not_advice(client, patient):
    client.post(
        f"{API}/me/policies",
        json={
            "insurerId": "ins_demo_life",
            "kind": "life",
            "product": "Term A",
            "coverage": 1_000_000,
        },
        headers=auth(patient),
    )
    goals = {
        "goals": [
            {"kind": "debts", "amount": 1_500_000},
            {"kind": "education", "amount": 800_000},
            {"kind": "medical", "amount": 300_000},
        ]
    }
    out = client.put(f"{API}/me/analysis/goals", json=goals, headers={**auth(patient), **EN}).json()
    assert out["inventory"]["life"] == {"count": 1, "cover": 1_000_000}
    kinds = [q["kind"] for q in out["questions"]]
    assert kinds == ["life_gap", "no_health", "no_beneficiary"]
    assert "2,300,000" in out["questions"][0]["text"]
    assert all(
        "licensed professional" in q["text"] or "Does the policy" in q["text"]
        for q in out["questions"]
    )
    for q in out["questions"]:
        assert "should buy" not in q["text"] and "recommend" not in q["text"].lower()


def test_no_question_when_cover_meets_goals(client, patient):
    client.post(
        f"{API}/me/policies",
        json={
            "insurerId": "ins_demo_life",
            "kind": "life",
            "coverage": 2_000_000,
            "beneficiaries": [{"name": "Fah", "share": 100}],
        },
        headers=auth(patient),
    )
    out = client.put(
        f"{API}/me/analysis/goals",
        json={"goals": [{"kind": "funeral", "amount": 300_000}]},
        headers=auth(patient),
    ).json()
    assert out["questions"] == []


def test_analysis_is_private_and_referral_reaches_the_team(client, patient, admin):
    m = client.post(
        f"{API}/me/family", json={"name": "Fah", "relation": "daughter"}, headers=auth(patient)
    ).json()
    fah = sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")
    assert client.get(f"{API}/me/analysis", **as_(fah, patient)).status_code == 403
    assert client.post(f"{API}/me/analysis/referral", headers=auth(patient)).status_code == 201
    assert client.get(f"{API}/admin/dashboard", headers=admin).json()["insuranceInquiries"] == 1
