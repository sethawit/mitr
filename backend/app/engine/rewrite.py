"""Rewords Mitr's rule-based replies with Claude so they answer the patient's
own words. The rules already decided what to say; Claude may only change how
it is said. Any failure keeps the rule text."""

import json
import logging
from typing import Any

from anthropic import Anthropic

from ..config import get_settings

log = logging.getLogger(__name__)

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

_client: Anthropic | None = None


def _anthropic() -> Anthropic | None:
    global _client
    s = get_settings()
    if not s.anthropic_api_key:
        return None
    if _client is None:
        _client = Anthropic(api_key=s.anthropic_api_key, timeout=s.anthropic_timeout)
    return _client


def personalize(patient_text: str, replies: list[str], lang: str) -> list[str]:
    client = _anthropic()
    if client is None or not patient_text.strip() or not replies:
        return replies
    prompt = json.dumps(
        {"language": lang, "person_said": patient_text, "replies": replies}, ensure_ascii=False
    )
    try:
        resp = client.messages.create(
            model=get_settings().anthropic_model,
            max_tokens=800,
            system=SYSTEM,
            messages=[{"role": "user", "content": prompt}],
        )
        text = "".join(b.text for b in resp.content if b.type == "text").strip()
        out = json.loads(text[text.index("[") : text.rindex("]") + 1])
    except Exception:  # noqa: BLE001 - any failure falls back to the rule text
        log.warning("rewrite failed; keeping rule text", exc_info=True)
        return replies
    if len(out) != len(replies) or not all(isinstance(x, str) and x.strip() for x in out):
        return replies
    return [x.strip() for x in out]


def personalize_turn(before: int, state: dict[str, Any], patient_text: str, lang: str) -> None:
    """Rewords, in place, the Mitr messages added after the first [before]."""
    new = [m for m in state["messages"][before:] if m.get("from") == "mitr" and m.get("text")]
    for m, text in zip(new, personalize(patient_text, [m["text"] for m in new], lang), strict=True):
        m["text"] = text
