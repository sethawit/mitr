"""Works before sign-up: the conversation and the plan preview."""

from typing import Any

from fastapi import APIRouter, Depends

from ..engine import chat, preparation, rewrite
from ..i18n import Text, lang_of
from ..schemas import CamelModel

router = APIRouter(tags=["onboarding"])


class Answers(CamelModel):
    answers: list[dict[str, Any]] = []


class ChatNext(CamelModel):
    state: dict[str, Any] = {}
    input: dict[str, Any] = {}


@router.post("/preparation/next")
def preparation_next(body: Answers, lang: str = Depends(lang_of)):
    return preparation.step(body.answers, Text(lang))


@router.post("/chat/next")
def chat_next(body: ChatNext, lang: str = Depends(lang_of)):
    before = len(body.state.get("messages") or [])
    state = chat.reply(body.state, body.input, Text(lang))
    text = (body.input.get("text") or "").strip()
    if text and state is not body.state:
        rewrite.personalize_turn(before, state, text, lang)
    return state
