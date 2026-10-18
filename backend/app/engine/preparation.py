"""The "prepare for when I am gone" questions and the plan built from them.

Answers are JSON dicts `{"questionId", "optionIds", "text"?}`, exactly as the
app sends them. Text comes from `app/i18n`.
"""

from dataclasses import dataclass, field
from typing import Any

from ..i18n import Text

Answer = dict[str, Any]


@dataclass(frozen=True)
class Node:
    id: str
    type: str  # single | multi | text
    options: tuple[str, ...]
    exclusive: frozenset[str] = field(default_factory=frozenset)
    optional: bool = False


READINESS = Node("readiness", "single", ("not_started", "thought", "started", "mostly"))
TOPICS = Node(
    "topics",
    "multi",
    (
        "living_will",
        "loved_one",
        "assets",
        "funeral",
        "lawyer",
        "house",
        "message",
        "digital",
        "unsure",
    ),
    exclusive=frozenset({"unsure"}),
)

# One follow-up per topic, asked in this order: Living Will and funeral first.
FOLLOW_UPS: dict[str, Node] = {
    "living_will": Node("lw_status", "single", ("never_heard", "not_made", "made")),
    "funeral": Node("religion", "single", ("buddhist", "christian", "muslim", "other", "none")),
    "loved_one": Node(
        "loved_one", "single", ("spouse", "child", "parent", "sibling", "friend", "other")
    ),
    "assets": Node("assets_kind", "multi", ("property", "bank", "vehicle", "investment")),
    "lawyer": Node("will_status", "single", ("has_will", "need_lawyer", "unsure")),
    "house": Node("house_help", "multi", ("cleaning", "move_items", "donate_items")),
    "digital": Node("digital_kind", "multi", ("social", "email", "banking", "subscriptions")),
    "message": Node("message_to", "text", (), optional=True),
}

TOPIC_PRIORITY = list(FOLLOW_UPS)
_NODES = {n.id: n for n in (READINESS, TOPICS, *FOLLOW_UPS.values())}


def follow_up_for(topic: str) -> str:
    return FOLLOW_UPS[topic].id


def option_ids(a: Answer | None) -> list[str]:
    return list((a or {}).get("optionIds") or [])


def has(a: Answer | None, option: str) -> bool:
    return option in option_ids(a)


def chosen_topics(topics: Answer) -> set[str]:
    """ "Not sure" still gets the two things that matter most."""
    ids = set(option_ids(topics))
    return {"living_will", "funeral"} if "unsure" in ids else ids


def valid(node: Node, a: Answer) -> bool:
    ids = option_ids(a)
    if node.type == "text":
        return node.optional or bool((a.get("text") or "").strip())
    if node.type == "single":
        return len(ids) == 1 and ids[0] in node.options
    return bool(ids) and all(i in node.options for i in ids)


def answer_valid(a: Answer) -> bool:
    node = _NODES.get(a.get("questionId", ""))
    return node is not None and valid(node, a)


def _path(by_id: dict[str, Answer]) -> list[Node]:
    topics = by_id.get("topics")
    if topics is None or not valid(TOPICS, topics):
        return [READINESS, TOPICS]
    chosen = chosen_topics(topics)
    return [READINESS, TOPICS, *(n for t, n in FOLLOW_UPS.items() if t in chosen)]


_QUESTION_TEXT = {
    "readiness": "qReadiness",
    "topics": "qTopics",
    "lw_status": "qLivingWill",
    "religion": "qReligion",
    "loved_one": "qLovedOne",
    "assets_kind": "qAssets",
    "will_status": "qWill",
    "house_help": "qHouse",
    "digital_kind": "qDigital",
    "message_to": "qMessage",
}
_QUESTION_HELP = {
    "readiness": "qReadinessHelp",
    "topics": "qTopicsHelp",
    "lw_status": "qLivingWillHelp",
    "assets_kind": "qPickAny",
    "house_help": "qPickAny",
    "digital_kind": "qPickAny",
    "message_to": "qMessageHelp",
}
_OPTION_LABEL = {
    "not_started": "optNotStarted",
    "thought": "optThought",
    "started": "optStarted",
    "mostly": "optMostly",
    "living_will": "optTopicLivingWill",
    "loved_one": "optTopicLovedOne",
    "assets": "optTopicAssets",
    "funeral": "optTopicFuneral",
    "lawyer": "optTopicLawyer",
    "house": "optTopicHouse",
    "message": "optTopicMessage",
    "digital": "optTopicDigital",
    "never_heard": "optNeverHeard",
    "not_made": "optNotMade",
    "made": "optMade",
    "buddhist": "optBuddhist",
    "christian": "optChristian",
    "muslim": "optMuslim",
    "other": "optOther",
    "none": "optNoReligion",
    "spouse": "optSpouse",
    "child": "optChild",
    "parent": "optParent",
    "sibling": "optSibling",
    "friend": "optFriend",
    "property": "optProperty",
    "bank": "optBank",
    "vehicle": "optVehicle",
    "investment": "optInvestment",
    "has_will": "optHasWill",
    "need_lawyer": "optNeedLawyer",
    "cleaning": "optCleaning",
    "move_items": "optMoveItems",
    "donate_items": "optDonateItems",
    "social": "optSocial",
    "email": "optEmail",
    "banking": "optBanking",
    "subscriptions": "optSubscriptions",
}


def _option_label(t: Text, question: str, option: str) -> str:
    if option == "unsure":
        return t.optTopicUnsure if question == "topics" else t.optUnsure
    key = _OPTION_LABEL.get(option)
    return t(key) if key else option


def question(qid: str, t: Text) -> dict[str, Any]:
    n = _NODES[qid]
    help_key = _QUESTION_HELP.get(qid)
    return {
        "id": n.id,
        "type": n.type,
        "text": t(_QUESTION_TEXT[qid]),
        "help": t(help_key) if help_key else None,
        "optional": n.optional,
        "options": [
            {"id": o, "label": _option_label(t, qid, o), "exclusive": o in n.exclusive}
            for o in n.options
        ],
    }


def _summary(t: Text, readiness: Answer) -> str:
    return {
        "not_started": t.summaryNotStarted,
        "thought": t.summaryThought,
        "started": t.summaryStarted,
    }.get(option_ids(readiness)[0], t.summaryMostly)


def _item(item_id: str, title: str, detail: str, action: str | None) -> dict[str, Any]:
    return {"id": item_id, "title": title, "detail": detail, "action": action}


def build_plan(t: Text, answers: list[Answer]) -> list[dict[str, Any]]:
    a = {x["questionId"]: x for x in answers}
    topics = chosen_topics(a["topics"])
    items = [
        _item("living_will", t.itemShareLivingWill, t.itemShareLivingWillDetail, "living_will")
        if has(a.get("lw_status"), "made")
        else _item("living_will", t.itemLivingWill, t.itemLivingWillDetail, "living_will"),
        _item(
            "funeral",
            t.itemFuneral,
            t.itemFuneralMuslimDetail
            if has(a.get("religion"), "muslim")
            else t.itemFuneralChristianDetail
            if has(a.get("religion"), "christian")
            else t.itemFuneralDetail,
            "funeral",
        ),
    ]
    if "loved_one" in topics:
        items.append(_item("family", t.itemFamily, t.itemFamilyDetail, "family"))
        items.append(_item("therapy", t.itemTherapy, t.itemTherapyDetail, "therapy"))
    if "assets" in topics:
        items.append(_item("assets", t.itemAssets, t.itemAssetsDetail, "documents"))
    if "lawyer" in topics:
        items.append(
            _item("will", t.itemKeepWill, t.itemKeepWillDetail, "documents")
            if has(a.get("will_status"), "has_will")
            else _item("will", t.itemLawyer, t.itemLawyerDetail, "service:lawyer")
        )
    if "house" in topics:
        items.append(_item("house", t.itemHouse, t.itemHouseDetail, "service:cleaning"))
    if "digital" in topics:
        items.append(_item("digital", t.itemDigital, t.itemDigitalDetail, "documents"))
    if "message" in topics:
        items.append(_item("message", t.itemMessage, t.itemMessageDetail, "message"))
    items.append(_item("id_documents", t.itemIdDocs, t.itemIdDocsDetail, "documents"))
    return items


def step(answers: list[Answer], t: Text) -> dict[str, Any]:
    """Replays [answers] along the question path: the next question, or the
    finished plan. Answers off the path are dropped."""
    by_id = {a["questionId"]: a for a in answers}
    path = _path(by_id)
    kept: list[Answer] = []
    for node in path:
        a = by_id.get(node.id)
        if a is None or not valid(node, a):
            # Before topics are known, assume three follow-ups.
            total = 5 if len(kept) < 2 else len(path)
            return {
                "answers": kept,
                "question": question(node.id, t),
                "progress": len(kept) / total,
                "plan": [],
                "summary": None,
            }
        kept.append(a)
    return {
        "answers": kept,
        "question": None,
        "progress": 1.0,
        "plan": build_plan(t, kept),
        "summary": _summary(t, by_id["readiness"]),
    }
