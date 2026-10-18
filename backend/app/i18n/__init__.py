"""Mitr's own words (questions, replies, plan items) in Thai and English."""

import json
from functools import lru_cache
from pathlib import Path

from fastapi import Request

LANGS = ("th", "en")


@lru_cache
def _table(lang: str) -> dict[str, str]:
    return json.loads((Path(__file__).parent / f"{lang}.json").read_text("utf-8"))


class Text:
    """`t.chatGreeting`, or `t("chatTherapistCard", who="mother")`."""

    def __init__(self, lang: str):
        self.lang = lang if lang in LANGS else "th"
        self._t = _table(self.lang)

    def __getattr__(self, key: str) -> str:
        try:
            return self._t[key]
        except KeyError:
            raise AttributeError(key) from None

    def __call__(self, key: str, **args: str) -> str:
        return self._t[key].format(**args)


def lang_of(request: Request) -> str:
    header = request.headers.get("accept-language", "").strip().lower()
    return "en" if header.startswith("en") else "th"


def pick(text: dict[str, str] | None, lang: str) -> str:
    """The text in [lang], else Thai, else any language."""
    if not text:
        return ""
    return text.get(lang) or text.get("th") or next(iter(text.values()), "")
