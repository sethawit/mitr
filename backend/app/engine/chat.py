"""The conversation that replaces the onboarding questions.

Stateless: the app sends the whole conversation and the newest input; the
reply is the same state with Mitr's new messages appended. Rules decide what
Mitr talks about, which slots fill and which cards show, so the plan is
always the one `preparation.step` builds. `rewrite.personalize` may then
reword Mitr's lines to fit what the patient said.
"""

from datetime import UTC, datetime
from typing import Any

from ..i18n import Text
from . import preparation as prep

State = dict[str, Any]
Message = dict[str, Any]

# Keywords per topic, lower-case, Thai and English.
INTENTS: dict[str, list[str]] = {
    "living_will": [
        "living will", "ลิฟวิ่ง", "เจ็บ", "ปวด", "ทรมาน", "ทรุด", "ท่อช่วยหายใจ", "ใส่ท่อ",
        "ยื้อ", "ปั๊มหัวใจ", "ไอซียู", "icu", "pain", "hurt", "suffer", "tube", "ventilator",
        "resuscitat", "cpr", "treatment",
    ],
    "loved_one": [
        "ลูก", "แม่", "พ่อ", "ครอบครัว", "สามี", "ภรรยา", "หลาน", "คนข้างหลัง", "child",
        "kid", "son", "daughter", "mother", "mom", "father", "dad", "family", "husband",
        "wife", "grand",
    ],
    "funeral": [
        "งานศพ", "ศพ", "วัด", "โบสถ์", "มัสยิด", "เผา", "ฝัง", "โลง", "funeral", "temple",
        "church", "mosque", "cremat", "burial", "bury", "coffin",
    ],
    "assets": [
        "ทรัพย์สิน", "ที่ดิน", "โฉนด", "บัญชีธนาคาร", "เงินเก็บ", "asset", "land", "property",
        "bank", "savings", "money",
    ],
    "lawyer": [
        "พินัยกรรม", "ทนาย", "กฎหมาย", "มรดก", "lawyer", "legal", "my will", "a will",
        "inheritance",
    ],
    "house": [
        "ทำความสะอาด", "ขนของ", "ข้าวของ", "บริจาค", "clean", "belongings", "donate", "moving",
    ],
    "digital": [
        "เฟซบุ๊ก", "เฟสบุ๊ค", "facebook", "ไลน์", "โซเชียล", "อีเมล", "social", "email",
        "instagram", "online account",
    ],
    "message": [
        "ข้อความ", "บอกลา", "จดหมาย", "ฝากบอก", "message", "letter", "goodbye", "say to",
    ],
}  # fmt: skip

# Who the patient worries about, when they say it outright.
RELATIONS: dict[str, list[str]] = {
    "child": ["ลูก", "child", "kid", "son", "daughter"],
    "parent": ["แม่", "พ่อ", "mother", "mom", "father", "dad", "parent"],
    "spouse": ["สามี", "ภรรยา", "แฟน", "husband", "wife", "partner"],
    "sibling": ["พี่สาว", "พี่ชาย", "น้องสาว", "น้องชาย", "brother", "sister", "sibling"],
}

SHOW_PLAN = ["ดูแผน", "แผนของฉัน", "show my plan", "see my plan", "my plan"]

# Chat-only slots kept beside the plan slots.
LW_LINK = "lw_link"
LW_DONE = "lw_done"


def _card_sent(topic: str) -> str:
    return f"card_{topic}"


def _mark(qid: str) -> dict[str, Any]:
    return {"questionId": qid, "optionIds": ["sent"]}


def detect_topics(text: str) -> set[str]:
    t = text.lower()
    return {topic for topic, words in INTENTS.items() if any(w in t for w in words)}


def _any(text: str, words: list[str]) -> bool:
    t = text.lower()
    return any(w in t for w in words)


def open_question(messages: list[Message]) -> dict[str, Any] | None:
    """The question Mitr is waiting on, if any."""
    for m in reversed(messages):
        if m.get("from") == "patient":
            return None
        if m.get("question"):
            return m["question"]
    return None


def _labels(q: dict[str, Any] | None, a: dict[str, Any] | None) -> str:
    if a is None:
        return ""
    labels = {o["id"]: o["label"] for o in (q or {}).get("options", [])}
    return ", ".join(labels.get(i, i) for i in prep.option_ids(a))


def _match_option(q: dict[str, Any], text: str) -> dict[str, Any] | None:
    """Words that name one of the offered answers count as tapping it."""
    t = text.lower()
    hits = [
        o["id"] for o in q.get("options", []) if len(o["label"]) > 1 and o["label"].lower() in t
    ]
    if not hits:
        return None
    return {"questionId": q["id"], "optionIds": hits[:1] if q["type"] == "single" else hits}


def _lw_done_question(t: Text) -> dict[str, Any]:
    return {
        "id": LW_DONE,
        "type": "single",
        "text": t.chatAskLwDone,
        "help": None,
        "optional": False,
        "options": [
            {"id": "yes", "label": t.optDoneYes, "exclusive": False},
            {"id": "not_yet", "label": t.optDoneNotYet, "exclusive": False},
        ],
    }


def _card(kind: str, title: str, body: str | None = None, action: str | None = None):
    return {"kind": kind, "title": title, "body": body, "action": action, "items": []}


def _lw_cards(t: Text) -> list[dict[str, Any]]:
    return [
        _card("info", t.lwWhatTitle, t.lwWhatBody),
        _card("action", t.lwOpen, t.lwMakeBody, "open_e_living_will"),
    ]


_LEADS = {
    "living_will": "chatLeadLivingWill",
    "loved_one": "chatLeadLovedOne",
    "funeral": "chatLeadFuneral",
    "assets": "chatLeadAssets",
    "lawyer": "chatLeadLawyer",
    "house": "chatLeadHouse",
    "digital": "chatLeadDigital",
    "message": "chatLeadMessage",
}


def _card_for(t: Text, topic: str, a: dict[str, Any]) -> tuple[str, dict[str, Any]] | None:
    """What Mitr says and shows once a topic's follow-up is answered."""
    if topic == "loved_one":
        q = prep.question("loved_one", t)
        who = next(o["label"] for o in q["options"] if prep.has(a, o["id"])).lower()
        return t.chatTherapistLead, _card(
            "action", t("chatTherapistCard", who=who), t.chatTherapistBody, "therapist"
        )
    if topic == "funeral":
        return t.chatFuneralLead, _card("action", t.chatFuneralCard, t.chatFuneralBody, "funeral")
    if topic == "assets":
        return t.chatDocsLead, _card("action", t.chatDocsCard, t.chatDocsBody, "documents")
    return None


def _answer_for(
    t: Text, topic: str, slots: dict[str, Any], text: str
) -> tuple[str, list[dict[str, Any]]]:
    """Mitr's direct answer to a worry raised in the patient's own words."""
    low = text.lower()
    if topic == "living_will":
        return t.chatAnswerLivingWill, _lw_cards(t)
    if topic == "loved_one":
        child = prep.has(slots.get("loved_one"), "child")
        if not child:
            line = t.chatAnswerTherapyAdult
        elif any(w in low for w in ("daughter", "ลูกสาว")):
            line = t.chatAnswerTherapyShe
        elif any(w in low for w in ("son", "ลูกชาย")):
            line = t.chatAnswerTherapyHe
        else:
            line = t.chatAnswerTherapyChild
        title = t.chatTherapistCardChild if child else t.chatTherapistCardAdult
        return line, [_card("action", title, t.chatTherapistBody, "therapist")]
    if topic == "funeral":
        return t.chatAnswerFuneral, [
            _card("action", t.chatFuneralCard, t.chatFuneralBody, "funeral")
        ]
    if topic == "assets":
        return t.chatDocsLead, [_card("action", t.chatDocsCard, t.chatDocsBody, "documents")]
    return t(_LEADS[topic]), []


def reply(state: State, inp: dict[str, Any], t: Text, now: datetime | None = None) -> State:
    at = (now or datetime.now(UTC)).isoformat()
    messages: list[Message] = list(state.get("messages") or [])
    slots: dict[str, Any] = {a["questionId"]: a for a in state.get("slots") or []}
    done = bool(state.get("done"))
    out: list[Message] = []

    def say(text: str, question=None, cards=(), quiet: bool = False) -> None:
        out.append(
            {
                "from": "mitr",
                "text": text,
                "at": at,
                "question": question,
                "cards": list(cards),
                "quietQuestion": quiet,
            }
        )

    def add_topics(topics: set[str]) -> None:
        merged = set(prep.option_ids(slots.get("topics"))) | topics
        if len(merged) > 1:
            merged.discard("unsure")
        slots["topics"] = {"questionId": "topics", "optionIds": sorted(merged)}

    def result() -> State:
        return {"messages": messages + out, "slots": list(slots.values()), "done": done}

    event = inp.get("event")
    if event == "start":
        if messages:
            return state
        say(t.chatGreeting)
        say(t.chatAskWorry, question=prep.question("topics", t))
        return result()

    if event == "returned":
        if LW_LINK not in slots or LW_DONE in slots:
            return state
        say(t.chatAskLwDone, question=_lw_done_question(t))
        return result()

    open_q = open_question(messages)
    answer = inp.get("answer")
    text = (inp.get("text") or "").strip()
    out.append(
        {
            "from": "patient",
            "text": text or _labels(open_q, answer),
            "at": at,
            "question": None,
            "cards": [],
            "quietQuestion": False,
        }
    )

    if answer is None and open_q is not None and text:
        answer = _match_option(open_q, text)
    new_topics = detect_topics(text) if text else set()
    had_topics = set(prep.option_ids(slots.get("topics")))

    if answer is not None:
        qid = answer.get("questionId")
        if qid == "topics":
            add_topics(set(prep.option_ids(answer)))
        elif qid == LW_DONE:
            slots[LW_DONE] = answer
            if prep.has(answer, "yes"):
                slots["lw_status"] = {"questionId": "lw_status", "optionIds": ["made"]}
                say(t.chatLwDoneYes)
            else:
                say(t.chatLwDoneNotYet)
        else:
            slots[qid] = answer
    if new_topics:
        add_topics(new_topics)
    # "I worry about my mother" already says who.
    if "loved_one" in new_topics and "loved_one" not in slots:
        low = text.lower()
        for relation, words in RELATIONS.items():
            if any(w in low for w in words):
                slots["loved_one"] = {"questionId": "loved_one", "optionIds": [relation]}
                break

    asks_plan = _any(text, SHOW_PLAN)
    if answer is None and not new_topics and not asks_plan:
        say(t.chatAnythingElse if done else t.chatNotSure, question=prep.question("topics", t))
        return result()

    # A worry said in their own words is answered right away with what Mitr
    # can do about it; its follow-up question rides along as optional chips.
    raised = new_topics - had_topics
    if answer is None and raised:
        ordered = [x for x in prep.TOPIC_PRIORITY if x in raised]
        for topic in ordered:
            line, cards = _answer_for(t, topic, slots, text)
            slots[_card_sent(topic)] = _mark(_card_sent(topic))
            if topic == "living_will":
                slots[LW_LINK] = _mark(LW_LINK)
            qid = prep.follow_up_for(topic)
            pending = qid not in slots or not prep.answer_valid(slots[qid])
            ask = topic == ordered[-1] and pending
            say(line, question=prep.question(qid, t) if ask else None, cards=cards, quiet=ask)
        return result()

    topics_answer = slots.get("topics")
    if topics_answer is None or not prep.answer_valid(topics_answer):
        say(t.chatAskWorry, question=prep.question("topics", t))
        return result()
    chosen = prep.chosen_topics(topics_answer)

    for topic in prep.TOPIC_PRIORITY:
        if topic not in chosen:
            continue
        qid = prep.follow_up_for(topic)
        a = slots.get(qid)
        if a is None or not prep.answer_valid(a):
            say(t(_LEADS[topic]), question=prep.question(qid, t))
            return result()
        if _card_sent(topic) in slots:
            continue
        slots[_card_sent(topic)] = _mark(_card_sent(topic))
        if topic == "living_will" and not prep.has(a, "made"):
            slots[LW_LINK] = _mark(LW_LINK)
            say(t.chatLwExplain, cards=_lw_cards(t))
        elif (card := _card_for(t, topic, a)) is not None:
            say(card[0], cards=[card[1]])

    readiness = slots.get("readiness")
    if readiness is None or not prep.answer_valid(readiness):
        say(t.chatAskReadiness, question=prep.question("readiness", t))
        return result()

    s = prep.step(list(slots.values()), t)
    if s["question"] is None:
        done = True
        plan_card = _card("plan", t.planTitle, s["summary"])
        plan_card["items"] = s["plan"]
        say(t.chatPlanReady, cards=[plan_card])
    return result()


def last_patient_text(state: State) -> str:
    for m in reversed(state.get("messages") or []):
        if m.get("from") == "patient":
            return m.get("text") or ""
    return ""
