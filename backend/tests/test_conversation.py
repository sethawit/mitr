from app.engine import rewrite
from tests.conftest import COMPLETE_ANSWERS

API = "/api/v1"
EN = {"Accept-Language": "en"}


def send(client, state, inp, headers=EN):
    r = client.post(f"{API}/chat/next", json={"state": state, "input": inp}, headers=headers)
    assert r.status_code == 200, r.text
    return r.json()


def slot(state, qid):
    return next((a for a in state["slots"] if a["questionId"] == qid), None)


def test_start_greets_and_asks_the_worry(client):
    s = send(client, {}, {"event": "start"})
    assert [m["from"] for m in s["messages"]] == ["mitr", "mitr"]
    assert s["messages"][1]["question"]["id"] == "topics"
    assert send(client, s, {"event": "start"}) == s


def test_a_worry_about_pain_offers_the_living_will(client):
    s = send(
        client, send(client, {}, {"event": "start"}), {"text": "I'm scared of the pain at the end"}
    )
    last = s["messages"][-1]
    assert [c["action"] for c in last["cards"]] == [None, "open_e_living_will"]
    assert last["question"]["id"] == "lw_status" and last["quietQuestion"]
    assert "living_will" in slot(s, "topics")["optionIds"]

    back = send(client, s, {"event": "returned"})
    assert back["messages"][-1]["question"]["id"] == "lw_done"
    done = send(client, back, {"answer": {"questionId": "lw_done", "optionIds": ["yes"]}})
    assert slot(done, "lw_status")["optionIds"] == ["made"]


def test_thai_worry_about_mother_fills_who(client):
    s = send(client, {}, {"text": "ห่วงแม่มากค่ะ"}, headers={"Accept-Language": "th"})
    assert slot(s, "loved_one")["optionIds"] == ["parent"]
    assert s["messages"][-1]["cards"][0]["action"] == "therapist"


def test_tapping_through_ends_with_the_plan(client):
    s = send(client, {}, {"event": "start"})
    for a in COMPLETE_ANSWERS[1:] + COMPLETE_ANSWERS[:1]:
        s = send(client, s, {"answer": a})
    assert s["done"] is True
    card = s["messages"][-1]["cards"][0]
    assert card["kind"] == "plan"
    assert [i["id"] for i in card["items"]][:4] == ["living_will", "funeral", "family", "therapy"]


def test_claude_rewords_only_free_text_turns(client, monkeypatch):
    calls = []

    def fake(text, replies, lang):
        calls.append(text)
        return [f"~{r}" for r in replies]

    monkeypatch.setattr(rewrite, "personalize", fake)
    s = send(client, {}, {"event": "start"})
    assert calls == [] and not s["messages"][0]["text"].startswith("~")
    s = send(client, s, {"text": "my daughter is only nine"})
    assert calls == ["my daughter is only nine"]
    assert s["messages"][-1]["text"].startswith("~")
    assert not s["messages"][-2]["text"].startswith("~"), "patient words stay as typed"


class _Resp:
    def __init__(self, text):
        self.content = [type("B", (), {"type": "text", "text": text})()]


class _Client:
    def __init__(self, text):
        self.messages = type("M", (), {"create": lambda _self, **kw: _Resp(text)})()


def test_rewrite_falls_back_to_rule_text(monkeypatch):
    monkeypatch.setattr(rewrite, "_anthropic", lambda: _Client("not json"))
    assert rewrite.personalize("hi", ["a", "b"], "en") == ["a", "b"]
    monkeypatch.setattr(rewrite, "_anthropic", lambda: _Client('["only one"]'))
    assert rewrite.personalize("hi", ["a", "b"], "en") == ["a", "b"]
    monkeypatch.setattr(rewrite, "_anthropic", lambda: _Client('Sure: ["A!", "B!"]'))
    assert rewrite.personalize("hi", ["a", "b"], "en") == ["A!", "B!"]


def test_preparation_preview(client):
    s = client.post(f"{API}/preparation/next", json={"answers": []}).json()
    assert s["question"]["id"] == "readiness"
    unsure = [
        {"questionId": "readiness", "optionIds": ["mostly"]},
        {"questionId": "topics", "optionIds": ["unsure"]},
    ]
    s = client.post(f"{API}/preparation/next", json={"answers": unsure}).json()
    assert s["question"]["id"] == "lw_status", "not sure still asks about the Living Will"
    done = client.post(
        f"{API}/preparation/next", json={"answers": COMPLETE_ANSWERS}, headers=EN
    ).json()
    assert done["question"] is None and done["progress"] == 1
    assert done["plan"][-1]["id"] == "id_documents"
