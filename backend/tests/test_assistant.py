from app import ai, ratelimit
from tests.conftest import auth

API = "/api/v1"
EN = {"Accept-Language": "en"}


def ask(client, session, q, lang=EN):
    ratelimit.reset()
    return client.post(
        f"{API}/assistant/ask", json={"question": q}, headers={**auth(session), **lang}
    ).json()


def test_answers_cite_the_library_without_a_key(client, patient):
    out = ask(client, patient, "What is a Living Will?")
    assert out["mode"] == "extractive"
    assert out["sources"][0]["id"] == "living-will"
    assert out["answer"].endswith("[living-will]")


def test_thai_questions_match_without_spaces(client, patient):
    out = ask(
        client, patient, "เคลมประกันตอนพ่อเสียชีวิตต้องใช้เอกสารอะไรบ้าง", lang={"Accept-Language": "th"}
    )
    assert out["sources"][0]["id"] == "claim-death"


def test_health_rights_questions_find_their_article(client, patient):
    th = {"Accept-Language": "th"}
    for q, want in (
        ("บัตรทองใช้ที่โรงพยาบาลไหนได้บ้าง", "health-uc"),
        ("แม่อายุ 65 ได้เบี้ยยังชีพเท่าไหร่", "elder-allowance"),
        ("ผู้ป่วยระยะท้ายอยากดูแลแบบประคับประคองที่บ้าน", "health-palliative"),
        ("บัตรผู้สูงอายุได้สิทธิอะไรบ้าง", "elder-rights"),
    ):
        assert ask(client, patient, q, lang=th)["sources"][0]["id"] == want, q


def test_advice_is_refused(client, patient):
    for q in ("Which policy should I buy?", "ควรซื้อประกันสุขภาพไหม", "How much cover should I get?"):
        out = ask(client, patient, q)
        assert out["refused"] and out["sources"] == [], q


def test_unknown_questions_offer_a_person(client, patient, admin):
    out = ask(client, patient, "Tell me about cryptocurrency taxes")
    assert out["sources"] == [] and "person" in out["answer"]
    r = client.post(
        f"{API}/assistant/escalate", json={"question": "crypto taxes"}, headers=auth(patient)
    )
    assert r.status_code == 201
    reqs = client.get(f"{API}/admin/requests?kind=concierge", headers=admin).json()
    assert "crypto taxes" in reqs[0]["note"]


def test_claude_answers_must_cite_or_fall_back(client, patient, monkeypatch):
    monkeypatch.setattr(
        ai, "ask", lambda *a, **k: "A beneficiary receives the benefit [ins-beneficiary]."
    )
    out = ask(client, patient, "Who is the beneficiary?")
    assert out["mode"] == "ai" and [s["id"] for s in out["sources"]] == ["ins-beneficiary"]

    monkeypatch.setattr(ai, "ask", lambda *a, **k: "You should definitely buy more insurance.")
    out = ask(client, patient, "Who is the beneficiary?")
    assert out["mode"] == "extractive", "an answer with no citation is not shown"


def test_articles_show_their_source(client):
    a = client.get(f"{API}/assistant/articles/grief", headers=EN).json()
    assert "1323" in a["body"] and a["source"]
