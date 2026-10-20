"""Ask Mitr: answers drawn only from the reviewed library, with citations.
It does not read the person's records, does not give personal advice, and
hands over to a person when asked."""

import re
from typing import Any

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy.orm import Session

from .. import ai
from ..db import get_db
from ..i18n import lang_of
from ..library import ARTICLES, BY_ID, REVIEWED
from ..models import Account, ServiceRequest, new_id
from ..ratelimit import limit
from ..schemas import CamelModel
from ..security import current_account

router = APIRouter(prefix="/assistant", tags=["assistant"])

# Questions that ask Mitr to decide for the person.
ADVICE = re.compile(
    r"should i (buy|get|choose|cancel)|which (policy|plan|insurer) (should|is best)|how much (cover|insurance) (do|should)|"
    r"recommend|ควรซื้อ|ซื้อ.*ดีไหม|แนะนำ.*(ประกัน|แผน|บริษัท)|ควรทำประกัน|ทุนเท่าไหร่ดี|ยกเลิกดีไหม",
    re.IGNORECASE,
)

SAY = {
    "advice": {
        "th": 'มิตรตอบได้เฉพาะข้อมูลทั่วไป ไม่แนะนำว่าควรซื้อหรือเลือกแผนไหน เรื่องนี้ควรคุยกับผู้เชี่ยวชาญที่มีใบอนุญาต กด "คุยกับคน" ให้ทีมมิตรช่วยประสานได้',
        "en": 'Mitr can only give general information, not advice on what to buy or choose. Please talk to a licensed professional; tap "Talk to a person" and the Mitr team will help arrange it.',
    },
    "unknown": {
        "th": 'มิตรยังไม่มีแหล่งข้อมูลที่ตรวจแล้วสำหรับคำถามนี้ กด "คุยกับคน" ให้ทีมมิตรช่วยตอบได้',
        "en": 'Mitr does not have a reviewed source for this yet. Tap "Talk to a person" and the Mitr team will help.',
    },
}

SYSTEM = (
    "You are Mitr's assistant. Answer the question using ONLY the sources given, in the language "
    "requested, in at most 4 short sentences. Cite each fact with its source id in square brackets, "
    "like [living-will]. If the sources do not answer it, say so. Never give personal financial, "
    "legal or medical advice; never say which product to buy or whether a claim will be paid. "
    "Do not use any knowledge outside the sources."
)


class Question(CamelModel):
    question: str = Field(min_length=2, max_length=1000)


def retrieve(question: str, k: int = 3) -> list[dict[str, Any]]:
    """Keyword scoring: tags count double, title words once. Thai has no
    spaces, so tags match as substrings of the question; on a tie the longer
    tag wins, so "เบี้ยยังชีพ" beats the "เบี้ย" inside it."""
    q = question.lower()
    scored = []
    for a in ARTICLES:
        hits = [len(tag) for tag in a["tags"] if tag.lower() in q]
        score = 2 * len(hits)
        score += sum(
            w in q
            for w in re.findall(r"\w{4,}", (a["title"]["en"] + " " + a["title"]["th"]).lower())
        )
        if score:
            scored.append((score, max(hits, default=0), a))
    scored.sort(key=lambda x: (-x[0], -x[1]))
    return [a for _, _, a in scored[:k]]


def _cite(a: dict[str, Any], lang: str) -> dict[str, str]:
    return {"id": a["id"], "title": a["title"].get(lang, a["title"]["th"])}


def _extract(a: dict[str, Any], lang: str) -> str:
    """The first two sentences of the best source."""
    body = a["body"].get(lang, a["body"]["th"])
    parts = re.split(r"(?<=[.!?])\s+", body) if lang == "en" else body.split(" ")
    joined = " ".join(parts[:2]) if lang == "en" else " ".join(parts[:3])
    return f"{joined} [{a['id']}]"


@router.post("/ask", dependencies=[Depends(limit("assistant"))])
def ask(body: Question, account: Account = Depends(current_account), lang=Depends(lang_of)):
    """`account` only proves a signed-in caller; no records are read."""
    q = body.question.strip()
    if ADVICE.search(q):
        return {
            "answer": SAY["advice"][lang if lang in ("th", "en") else "th"],
            "sources": [],
            "refused": True,
            "mode": "rules",
        }
    sources = retrieve(q)
    if not sources:
        return {
            "answer": SAY["unknown"].get(lang, SAY["unknown"]["th"]),
            "sources": [],
            "refused": False,
            "mode": "rules",
        }
    payload = {
        "language": "Thai" if lang == "th" else "English",
        "question": q,
        "sources": [{"id": a["id"], "text": a["body"].get(lang, a["body"]["th"])} for a in sources],
    }
    answer = ai.ask(SYSTEM, payload, max_tokens=400)
    cited = [a for a in sources if answer and f"[{a['id']}]" in answer]
    if not answer or not cited:
        # No key, a failure, or an answer that cites nothing: quote the source.
        return {
            "answer": _extract(sources[0], lang),
            "sources": [_cite(sources[0], lang)],
            "refused": False,
            "mode": "extractive",
        }
    return {
        "answer": answer,
        "sources": [_cite(a, lang) for a in cited],
        "refused": False,
        "mode": "ai",
    }


@router.get("/articles/{article_id}")
def article(article_id: str, lang=Depends(lang_of)):
    a = BY_ID.get(article_id)
    if a is None:
        raise HTTPException(404, "unknown_article")
    return {
        "id": a["id"],
        "title": a["title"].get(lang, a["title"]["th"]),
        "body": a["body"].get(lang, a["body"]["th"]),
        "source": a["source"].get(lang, a["source"]["th"]),
        "reviewed": REVIEWED,
    }


@router.post("/escalate", status_code=201)
def talk_to_a_person(
    body: Question, account: Account = Depends(current_account), db: Session = Depends(get_db)
):
    r = ServiceRequest(
        id=new_id("req"),
        patient_id=account.person_id,
        kind="concierge",
        status="new",
        from_name=account.name,
        note=f"Assistant question: {body.question.strip()}",
    )
    db.add(r)
    db.commit()
    return {"id": r.id}
