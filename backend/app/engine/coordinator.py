"""The AI care coordinator: wishes drafted from the patient's own words, a
brief for the family, and a case summary for staff.

Claude drafts; people approve. Every function has a rule-based fallback,
so the feature works without an API key, only less personally.
"""

from typing import Any

from .. import ai
from . import preparation as prep

WISH_KEYS = ("care", "funeral", "people", "practical", "messages")

_WISHES_SYSTEM = """You help a person with a serious illness write down their wishes.
From the conversation, list ONLY wishes the person stated or clearly confirmed, in their
own terms, as short first-person sentences in the given language. Never add a wish they
did not express, never give medical, legal or financial advice, never mention prognosis.
Return JSON: {"care": [], "funeral": [], "people": [], "practical": [], "messages": []}
- care: treatment and comfort at the end of life
- funeral: ceremony, faith, place, music, food, flowers, budget
- people: who matters, who should be supported or decide
- practical: documents, assets, house, online accounts
- messages: things they want said to someone
Empty lists are fine."""

_BRIEF_SYSTEM = """You write a short, warm brief for a family member who will coordinate after a
loved one's illness or passing. Use only the facts given. Plain language in the given language,
no medical, legal or financial advice. Format: 3 to 6 short bullet lines starting with "- ",
most urgent first, each saying what to do and where to find it in the Mitr app."""

_CASE_SYSTEM = """You summarise a case for the Mitr operations team. Use only the facts given.
Write in the given language, at most 6 short lines: situation, what is done, what is open,
then one line "Next:" with the single most useful next action and which team should do it
(funeral, therapy, legal, concierge). Never invent facts. A staff member reviews before acting."""


def _say(lang: str, th: str, en: str) -> str:
    return en if lang == "en" else th


def wishes_from_answers(answers: list[dict[str, Any]], lang: str) -> dict[str, list[str]]:
    """What the plan answers already say, without AI."""
    a = {x["questionId"]: x for x in answers}
    w: dict[str, list[str]] = {k: [] for k in WISH_KEYS}
    if prep.has(a.get("lw_status"), "made"):
        w["care"].append(_say(lang, "ฉันทำ Living Will ไว้แล้ว", "I have made a Living Will."))
    elif "living_will" in prep.option_ids(a.get("topics")):
        w["care"].append(
            _say(
                lang,
                "ฉันอยากบันทึกเรื่องการรักษาที่ไม่ต้องการไว้ใน Living Will",
                "I want to record the treatments I do not want in a Living Will.",
            )
        )
    faith = (prep.option_ids(a.get("religion")) or [None])[0]
    faiths = {
        "buddhist": ("พิธีแบบพุทธ", "a Buddhist ceremony"),
        "christian": ("พิธีแบบคริสต์", "a Christian ceremony"),
        "muslim": ("พิธีแบบอิสลาม", "a Muslim ceremony"),
        "none": ("พิธีที่ไม่มีศาสนา", "a ceremony without religious rites"),
    }
    if faith in faiths:
        th, en = faiths[faith]
        w["funeral"].append(_say(lang, f"ฉันต้องการ{th}", f"I would like {en}."))
    who = (prep.option_ids(a.get("loved_one")) or [None])[0]
    if who:
        w["people"].append(
            _say(
                lang,
                "ฉันห่วงคนที่ฉันรัก และอยากให้มีคนดูแลใจเขา",
                "I worry about someone I love and want them supported.",
            )
        )
    topics = set(prep.option_ids(a.get("topics")))
    if "assets" in topics:
        w["practical"].append(
            _say(lang, "ฉันอยากจัดการเอกสารทรัพย์สินให้เรียบร้อย", "I want my asset papers in order.")
        )
    if "house" in topics:
        w["practical"].append(
            _say(
                lang,
                "ฉันอยากให้มีคนช่วยจัดการบ้านและข้าวของ",
                "I want help with the house and my belongings.",
            )
        )
    if "digital" in topics:
        w["practical"].append(
            _say(lang, "ฉันอยากให้จัดการบัญชีออนไลน์ของฉัน", "I want my online accounts taken care of.")
        )
    if (msg := a.get("message_to")) and (msg.get("text") or "").strip():
        w["messages"].append(
            _say(
                lang,
                f"ฉันอยากฝากข้อความถึง {msg['text'].strip()}",
                f"I want to leave a message for {msg['text'].strip()}.",
            )
        )
    return w


def draft_wishes(transcript: list[dict[str, Any]], answers: list[dict[str, Any]], lang: str):
    """Claude's draft from the conversation, else the answers alone."""
    said = [
        f"{'Person' if m.get('from') == 'patient' else 'Mitr'}: {m.get('text', '')}"
        for m in transcript[-60:]
        if m.get("text")
    ]
    if any(line.startswith("Person:") for line in said):
        out = ai.ask_json(_WISHES_SYSTEM, {"language": lang, "conversation": said})
        if isinstance(out, dict):
            return {
                k: [str(x).strip() for x in out.get(k, []) if str(x).strip()][:12]
                for k in WISH_KEYS
            }, "ai"
    return wishes_from_answers(answers, lang), "rules"


def family_brief(ctx: dict[str, Any], lang: str) -> tuple[str, str]:
    text = ai.ask(_BRIEF_SYSTEM, {"language": lang, **ctx}, 600)
    if text:
        return text, "ai"
    lines = []
    if ctx.get("passing_status") == "verified":
        lines.append(
            _say(
                lang,
                "- ทีมมิตรยืนยันการแจ้งแล้ว ดูขั้นตอนต่อไปในหน้าแรก",
                "- The Mitr team has confirmed; see the next steps on Home.",
            )
        )
    for t in ctx.get("open_tasks", [])[:4]:
        lines.append(f"- {t}")
    if ctx.get("funeral"):
        lines.append(_say(lang, f"- งานศพ: {ctx['funeral']}", f"- Funeral: {ctx['funeral']}"))
    for w in ctx.get("wishes", [])[:2]:
        lines.append(f"- {w}")
    if not lines:
        lines.append(
            _say(
                lang,
                "- ยังไม่มีงานค้าง ผู้ป่วยยังวางแผนอยู่",
                "- Nothing is open yet; the plan is still being made.",
            )
        )
    return "\n".join(lines), "rules"


def case_summary(ctx: dict[str, Any], lang: str) -> tuple[str, str]:
    text = ai.ask(_CASE_SYSTEM, {"language": lang, **ctx}, 500)
    if text:
        return text, "ai"
    th = lang != "en"
    lines = [f"{ctx.get('kind')} · {ctx.get('patient')} · {ctx.get('status')}"]
    if ctx.get("passing_status") not in (None, "none"):
        lines.append(f"{'การจากไป' if th else 'Passing'}: {ctx['passing_status']}")
    if ctx.get("order"):
        lines.append(f"{'งานศพ' if th else 'Order'}: {ctx['order']}")
    if ctx.get("open_tasks"):
        lines.append(f"{'งานค้าง' if th else 'Open'}: " + "; ".join(ctx["open_tasks"][:4]))
    if ctx.get("note"):
        lines.append(f"{'บันทึก' if th else 'Note'}: {ctx['note']}")
    routes = {
        "passing": (
            "ตรวจสอบการแจ้ง แล้วโทรหาผู้ประสานงาน (ผู้ดูแลส่วนตัว)",
            "verify the report, then call the coordinator (concierge)",
        ),
        "funeral_order": ("ยืนยันคำตอบจากแต่ละร้าน (งานศพ)", "confirm each shop's answer (funeral)"),
        "therapy": ("ยืนยันกับนักบำบัด (การบำบัด)", "confirm with the therapist (therapy)"),
        "lawyer": ("ส่งต่อทนาย (กฎหมาย)", "refer a lawyer (legal)"),
    }
    th_route, en_route = routes.get(
        ctx.get("kind", ""), ("โทรหาครอบครัว (ผู้ดูแลส่วนตัว)", "call the family (concierge)")
    )
    lines.append(f"{'ถัดไป' if th else 'Next'}: {th_route if th else en_route}")
    return "\n".join(lines), "rules"
