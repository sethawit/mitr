"""Rewords Mitr's rule-based replies with Claude so they answer the patient's
own words. The rules already decided what to say; Claude may only change how
it is said. Any failure keeps the rule text."""

from typing import Any

from .. import ai

SYSTEM = """You are Mitr, a gentle companion helping a person with a serious illness plan ahead
(Living Will, funeral, support for loved ones, belongings, messages).

You get what the person just said and the replies Mitr is about to send. Reword each reply so
it responds warmly and naturally to their words. Rules:
- Keep every reply's meaning, facts, offers and questions. Add no new facts, promises,
  prices, medical, legal or financial advice, and no diagnosis or prognosis.
- Never mention time left, dying soon, or statistics.
- Same language as the reply (Thai: polite, warm, uses ค่ะ; English: plain and kind).
- Each reply at most two short sentences, no lists, no emoji.
- If a reply asks a question, it must still ask it.
Return only a JSON array of strings, one per reply, in the same order."""


def personalize(patient_text: str, replies: list[str], lang: str) -> list[str]:
    if not patient_text.strip() or not replies:
        return replies
    out = ai.ask_json(
        SYSTEM, {"language": lang, "person_said": patient_text, "replies": replies}, "[", 800
    )
    if (
        not isinstance(out, list)
        or len(out) != len(replies)
        or not all(isinstance(x, str) and x.strip() for x in out)
    ):
        return replies
    return [x.strip() for x in out]


def personalize_turn(before: int, state: dict[str, Any], patient_text: str, lang: str) -> None:
    """Rewords, in place, the Mitr messages added after the first [before]."""
    new = [m for m in state["messages"][before:] if m.get("from") == "mitr" and m.get("text")]
    for m, text in zip(new, personalize(patient_text, [m["text"] for m in new], lang), strict=True):
        m["text"] = text
