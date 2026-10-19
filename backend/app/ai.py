"""One Claude client for every AI feature. Each caller has a rule-based
fallback, so nothing depends on the API being set or reachable."""

import json
import logging
from typing import Any

from anthropic import Anthropic

from .config import get_settings

log = logging.getLogger(__name__)
_client: Anthropic | None = None


def client() -> Anthropic | None:
    global _client
    s = get_settings()
    if not s.anthropic_api_key:
        return None
    if _client is None:
        _client = Anthropic(api_key=s.anthropic_api_key, timeout=s.anthropic_timeout)
    return _client


def ask(system: str, payload: dict[str, Any], max_tokens: int = 900) -> str | None:
    c = client()
    if c is None:
        return None
    try:
        resp = c.messages.create(
            model=get_settings().anthropic_model,
            max_tokens=max_tokens,
            system=system,
            messages=[{"role": "user", "content": json.dumps(payload, ensure_ascii=False)}],
        )
    except Exception:  # noqa: BLE001 - callers fall back to rules
        log.warning("Claude call failed", exc_info=True)
        return None
    return "".join(b.text for b in resp.content if b.type == "text").strip()


def ask_json(system: str, payload: dict[str, Any], opener: str = "{", max_tokens: int = 900):
    """The first JSON value in Claude's reply, or None."""
    text = ask(system, payload, max_tokens)
    if not text:
        return None
    closer = "}" if opener == "{" else "]"
    try:
        return json.loads(text[text.index(opener) : text.rindex(closer) + 1])
    except ValueError:
        return None
