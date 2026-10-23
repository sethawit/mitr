"""Creates notifications, and emails the ones that matter most."""

from typing import Any

from sqlalchemy import select
from sqlalchemy.orm import Session

from . import mailer
from .models import Account, FamilyMember, Notification, new_id

TEXT: dict[str, dict[str, str]] = {
    "invite_joined": {"th": "{name} เข้าร่วมครอบครัวของคุณแล้ว", "en": "{name} joined your family"},
    "share_granted": {"th": "{owner} แบ่งปันข้อมูลกับคุณ", "en": "{owner} shared with you"},
    "file_shared": {"th": "{owner} แชร์เอกสารให้คุณ", "en": "{owner} shared a document with you"},
    "task_assigned": {"th": "งานใหม่สำหรับคุณ: {title}", "en": "A task for you: {title}"},
    "task_changed": {
        "th": "มีการเปลี่ยนเวลาหรือสถานที่: {title}",
        "en": "Time or place changed: {title}",
    },
    "task_cancelled": {"th": "ยกเลิกแล้ว: {title}", "en": "Cancelled: {title}"},
    "task_claimed": {"th": "{name} รับทำ: {title}", "en": "{name} is taking care of: {title}"},
    "passing_reported": {
        "th": "มีการแจ้งว่า{name}จากไป ทีมมิตรกำลังตรวจสอบ",
        "en": "{name}'s passing was reported; the Mitr team is checking",
    },
    "passing_verified": {
        "th": "ทีมมิตรยืนยันการจากไปของ{name}แล้ว รายการสิ่งที่ต้องทำพร้อมแล้ว",
        "en": "The Mitr team verified {name}'s passing; the checklist is ready",
    },
    "passing_reported_to_you": {
        "th": "มีคนในครอบครัวแจ้งว่าคุณจากไปแล้ว หากไม่ใช่ความจริง แตะเพื่อแจ้งทีมมิตร",
        "en": "Someone in your family reported that you passed away. If that is a mistake, tap to tell the Mitr team",
    },
    "passing_withdrawn": {
        "th": "{name}แจ้งว่ารายงานการจากไปเป็นความผิดพลาด",
        "en": "{name} says the report of their passing was a mistake",
    },
    "passing_under_review": {
        "th": "ทีมมิตรเริ่มตรวจสอบการแจ้งเรื่อง{name}แล้ว",
        "en": "The Mitr team has started checking the report about {name}",
    },
    "passing_not_confirmed": {
        "th": "ทีมมิตรยืนยันการแจ้งเรื่อง{name}ไม่ได้ จึงปิดรายงานนี้",
        "en": "The Mitr team could not confirm the report about {name} and has closed it",
    },
    "passing_disputed": {
        "th": "มีคนแจ้งว่าการยืนยันเรื่อง{name}ไม่ถูกต้อง ทีมมิตรกำลังตรวจสอบ ระหว่างนี้จะยังไม่เปิดเผยอะไรเพิ่ม",
        "en": "Someone said the confirmation about {name} is wrong. The Mitr team is checking; nothing more is shared meanwhile",
    },
    "passing_upheld": {
        "th": "ทีมมิตรตรวจสอบแล้ว และยืนยันการจากไปของ{name}ตามเดิม",
        "en": "The Mitr team checked again and stands by its confirmation of {name}'s passing",
    },
    "case_step": {"th": "ความคืบหน้า: {step}", "en": "Progress: {step}"},
    "message_released": {"th": "{name} ฝากข้อความไว้ถึงคุณ", "en": "{name} left a message for you"},
    "renewal_due": {
        "th": "{policy} ครบกำหนดต่ออายุใน {days} วัน",
        "en": "{policy} renews in {days} days",
    },
    "inquiry_status": {
        "th": "คำขอประกัน {product}: {status}",
        "en": "Insurance request {product}: {status}",
    },
    "consent_needed": {
        "th": "{name} ขอให้คุณยินยอมเรื่องประกัน",
        "en": "{name} asked for your consent about insurance",
    },
    "claim_update": {"th": "เคลม {policy}: {status}", "en": "Claim {policy}: {status}"},
    "appointment_confirmed": {
        "th": "{therapist} ยืนยันนัดแรก {when}",
        "en": "{therapist} confirmed your first session: {when}",
    },
    "appointment_accepted": {
        "th": "{therapist} รับนัดแล้ว จะยืนยันวันเวลาอีกครั้ง",
        "en": "{therapist} accepted; they will confirm the time",
    },
    "appointment_declined": {
        "th": "{therapist} รับนัดไม่ได้ ทีมมิตรจะช่วยหานักบำบัดท่านอื่น",
        "en": "{therapist} cannot take this; the Mitr team will help find another",
    },
    "passing_reversed": {
        "th": "ทีมมิตรยกเลิกการยืนยันว่า{name}จากไป เพราะเป็นความผิดพลาด",
        "en": "The Mitr team withdrew its confirmation of {name}'s passing; it was a mistake",
    },
    "passing_reversed_to_you": {
        "th": "ทีมมิตรยกเลิกรายงานว่าคุณจากไปแล้ว ขออภัยในความผิดพลาด",
        "en": "The Mitr team has withdrawn the report that you had passed away. We are sorry",
    },
}

# These also go by email (to the outbox until a provider is chosen).
EMAILED = {
    "passing_verified",
    "message_released",
    "consent_needed",
    "passing_reported_to_you",
    "passing_reversed",
    "passing_reversed_to_you",
    "passing_disputed",
    "passing_upheld",
}


STEPS = {
    "transport": {"th": "รับร่างผู้เสียชีวิตแล้ว", "en": "the body has been collected"},
    "venue": {"th": "ยืนยันสถานที่และวันพิธีแล้ว", "en": "venue and dates confirmed"},
    "services": {"th": "ร้านค้ายืนยันครบแล้ว", "en": "all providers confirmed"},
    "paperwork": {"th": "แนะนำเรื่องเอกสารแล้ว", "en": "paperwork guided"},
    "closed": {"th": "ปิดเคสแล้ว", "en": "case closed"},
}

CLAIM_STATUS = {
    "preparing": {"th": "กำลังเตรียมเอกสาร", "en": "preparing documents"},
    "submitted": {"th": "ส่งแล้ว", "en": "submitted"},
    "more_documents": {"th": "บริษัทขอเอกสารเพิ่ม", "en": "more documents asked"},
    "paid": {"th": "ได้รับเงินแล้ว", "en": "paid"},
    "declined": {"th": "ถูกปฏิเสธ", "en": "declined"},
    "closed": {"th": "ปิดแล้ว", "en": "closed"},
}

INQUIRY_STATUS = {
    "sent": {"th": "ส่งถึงบริษัทประกันแล้ว", "en": "sent to the insurer"},
    "contacted": {"th": "บริษัทติดต่อแล้ว", "en": "the insurer got in touch"},
    "applying": {"th": "กำลังสมัคร", "en": "applying"},
    "issued": {
        "th": "ออกกรมธรรม์แล้ว ตรวจในหน้าการคุ้มครอง",
        "en": "policy issued; check it in Protection",
    },
    "declined": {"th": "บริษัทไม่รับประกัน", "en": "the insurer declined"},
    "withdrawn": {"th": "ยกเลิกแล้ว", "en": "withdrawn"},
}


def render(n: Notification, lang: str) -> str:
    template = TEXT.get(n.kind, {}).get(lang) or TEXT.get(n.kind, {}).get("th") or n.kind
    params = {k: str(v) for k, v in (n.params or {}).items()}
    if n.kind == "case_step" and params.get("step") in STEPS:
        params["step"] = STEPS[params["step"]].get(lang, STEPS[params["step"]]["th"])
    if n.kind == "inquiry_status" and params.get("status") in INQUIRY_STATUS:
        params["status"] = INQUIRY_STATUS[params["status"]].get(
            lang, INQUIRY_STATUS[params["status"]]["th"]
        )
    if n.kind == "claim_update" and params.get("status") in CLAIM_STATUS:
        params["status"] = CLAIM_STATUS[params["status"]].get(
            lang, CLAIM_STATUS[params["status"]]["th"]
        )
    try:
        return template.format(**params)
    except KeyError:
        return template


def notify(
    db: Session,
    person_id: str,
    kind: str,
    params: dict[str, Any] | None = None,
    link: str | None = None,
    dedupe_key: str | None = None,
) -> bool:
    """False when a notification with the same dedupe key was already sent."""
    if dedupe_key and db.scalar(
        select(Notification.id).where(
            Notification.person_id == person_id, Notification.dedupe_key == dedupe_key
        )
    ):
        return False
    n = Notification(
        id=new_id("ntf"),
        person_id=person_id,
        kind=kind,
        params=params or {},
        link=link,
        dedupe_key=dedupe_key,
    )
    db.add(n)
    if kind in EMAILED:
        account = db.scalar(select(Account).where(Account.patient_id == person_id))
        if account is not None:
            mailer.send(
                db, account.email, render(n, "en"), f"{render(n, 'th')}\n\n{render(n, 'en')}"
            )
    return True


def notify_circle(
    db: Session, owner_id: str, kind: str, params: dict[str, Any], link: str | None = None
) -> None:
    """Everyone who joined the owner's family circle."""
    for m in db.scalars(
        select(FamilyMember).where(
            FamilyMember.patient_id == owner_id, FamilyMember.person_id.is_not(None)
        )
    ):
        notify(db, m.person_id, kind, params, link)
