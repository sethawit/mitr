"""The after-loss checklist for Thailand: what a family has to do, in order.

General guidance, not legal advice; each detail says where to confirm it.
Tasks are created once per template key, so running it again adds only the
missing ones.
"""

from dataclasses import dataclass


@dataclass(frozen=True)
class Step:
    key: str
    category: str
    due_days: int
    title: dict[str, str]
    detail: dict[str, str]


STEPS: tuple[Step, ...] = (
    Step(
        "death_certificate",
        "admin",
        1,
        {"th": "แจ้งตายและรับมรณบัตร", "en": "Register the death and get the death certificate"},
        {
            "th": "แจ้งภายใน 24 ชั่วโมงที่สำนักงานเขตหรืออำเภอ (หรือจุดรับแจ้งของโรงพยาบาล) "
            "นำหนังสือรับรองการตายจากโรงพยาบาล บัตรประชาชนและทะเบียนบ้านของผู้เสียชีวิต "
            "และบัตรประชาชนของผู้แจ้ง สอบถามเอกสารที่ต้องใช้กับสำนักงานก่อนไป",
            "en": "Report it within 24 hours at the district office (or the hospital's registration "
            "point). Bring the hospital's death notice, the deceased's ID card and house "
            "registration, and your own ID card. Check the documents with the office first.",
        },
    ),
    Step(
        "funeral_confirm",
        "funeral",
        1,
        {
            "th": "ยืนยันสถานที่ การรับศพ และวันพิธี",
            "en": "Confirm the venue, body transport and ceremony dates",
        },
        {
            "th": "ทีมมิตรจะประสานกับวัดหรือศาสนสถานและบริษัทรับศพที่ผู้ป่วยเลือกไว้",
            "en": "The Mitr team coordinates with the place of worship and body-care company "
            "the patient chose.",
        },
    ),
    Step(
        "notify_family",
        "other",
        2,
        {"th": "แจ้งญาติและเพื่อนสนิท", "en": "Tell relatives and close friends"},
        {
            "th": "ส่งรายละเอียดพิธีให้ผู้ที่ควรทราบ",
            "en": "Share the ceremony details with the people who should know.",
        },
    ),
    Step(
        "employer",
        "admin",
        7,
        {"th": "แจ้งนายจ้างหรือหน่วยงานต้นสังกัด", "en": "Notify the employer"},
        {
            "th": "สอบถามเงินเดือนงวดสุดท้าย สวัสดิการ และเงินช่วยเหลือกรณีเสียชีวิต",
            "en": "Ask about final pay, benefits and any death benefit.",
        },
    ),
    Step(
        "social_security",
        "admin",
        30,
        {"th": "ยื่นเรื่องประกันสังคม", "en": "Claim Social Security benefits"},
        {
            "th": "หากผู้เสียชีวิตเป็นผู้ประกันตน ยื่นขอค่าทำศพและเงินสงเคราะห์กรณีเสียชีวิตที่สำนักงาน"
            "ประกันสังคม นำมรณบัตรไปด้วย ตรวจสอบสิทธิ์และเอกสารกับสำนักงาน",
            "en": "If they paid into Social Security, claim the funeral grant and survivor benefit at "
            "the Social Security Office with the death certificate. Confirm eligibility there.",
        },
    ),
    Step(
        "insurance",
        "admin",
        30,
        {"th": "เคลมประกันชีวิตและประกันสุขภาพ", "en": "Claim life and health insurance"},
        {
            "th": "ดูรายการกรมธรรม์ใน LifeVault ติดต่อบริษัทประกันพร้อมมรณบัตร กรมธรรม์ "
            "และบัตรประชาชนของผู้รับประโยชน์",
            "en": "See the policies in LifeVault. Contact each insurer with the death certificate, "
            "the policy and the beneficiary's ID card.",
        },
    ),
    Step(
        "banks",
        "admin",
        30,
        {"th": "แจ้งธนาคาร", "en": "Notify the banks"},
        {
            "th": "บัญชีมักถูกระงับจนกว่าจะมีผู้จัดการมรดก ดูรายการบัญชีใน LifeVault",
            "en": "Accounts are usually frozen until an estate administrator is appointed. "
            "See the accounts in LifeVault.",
        },
    ),
    Step(
        "estate",
        "admin",
        60,
        {"th": "ตั้งผู้จัดการมรดก (ถ้าจำเป็น)", "en": "Appoint an estate administrator (if needed)"},
        {
            "th": "ยื่นคำร้องต่อศาลเพื่อตั้งผู้จัดการมรดก ทีมมิตรช่วยหาทนายให้ได้",
            "en": "Petition the court to appoint an administrator. The Mitr team can find a lawyer.",
        },
    ),
    Step(
        "property",
        "admin",
        90,
        {"th": "โอนที่ดิน บ้าน และรถ", "en": "Transfer land, house and vehicles"},
        {
            "th": "หลังมีผู้จัดการมรดก ติดต่อสำนักงานที่ดินและกรมการขนส่งทางบก",
            "en": "Once there is an administrator, go to the Land Office and the Department of "
            "Land Transport.",
        },
    ),
    Step(
        "digital",
        "legacy",
        60,
        {"th": "ปิดหรือเปลี่ยนบัญชีออนไลน์เป็นบัญชีรำลึก", "en": "Close or memorialise online accounts"},
        {
            "th": "ทำตามคำแนะนำที่ผู้ป่วยบันทึกไว้ใน LifeVault",
            "en": "Follow the instructions the patient left in LifeVault.",
        },
    ),
    Step(
        "utilities",
        "admin",
        60,
        {
            "th": "โอนหรือยกเลิกค่าน้ำ ค่าไฟ โทรศัพท์ และบริการรายเดือน",
            "en": "Transfer or close utilities and subscriptions",
        },
        {
            "th": "ไฟฟ้า น้ำประปา โทรศัพท์ อินเทอร์เน็ต และสมาชิกรายเดือนต่าง ๆ",
            "en": "Electricity, water, phone, internet and other subscriptions.",
        },
    ),
    Step(
        "grief",
        "care",
        14,
        {"th": "ดูแลใจของกันและกัน", "en": "Look after each other"},
        {
            "th": "การบำบัดที่ผู้ป่วยจองไว้จะเริ่มขึ้น หากต้องการคนคุย ทีมมิตรช่วยจัดหาให้ได้",
            "en": "Therapy the patient booked will start. If anyone wants someone to talk to, "
            "the Mitr team can arrange it.",
        },
    ),
)
