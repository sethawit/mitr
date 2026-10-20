"""Demo Life Assurance's catalogue: fictional products for the pilot.
Premiums are illustrative ranges, never quotes; the insurer decides."""

from typing import Any

PRODUCTS: list[dict[str, Any]] = [
    {
        "id": "prd_term20",
        "insurerId": "ins_demo_life",
        "category": "life",
        "name": {"th": "ประกันชีวิตครอบครัว 20 ปี (สาธิต)", "en": "Family Term 20 (demo)"},
        "summary": {
            "th": "เงินก้อนให้ครอบครัวหากผู้เอาประกันเสียชีวิตภายใน 20 ปี",
            "en": "A lump sum for the family if the insured person dies within 20 years",
        },
        "benefits": [
            {"th": "ทุนประกัน 1–5 ล้านบาท", "en": "Cover of 1–5 million baht"},
            {"th": "เบี้ยคงที่ตลอดสัญญา", "en": "The premium stays the same for the whole term"},
        ],
        "conditions": [
            {"th": "อายุ 20–60 ปีเมื่อสมัคร", "en": "Aged 20–60 when applying"},
            {
                "th": "ตอบคำถามสุขภาพ อาจต้องตรวจสุขภาพ",
                "en": "Health questions; a check-up may be needed",
            },
        ],
        "exclusions": [
            {"th": "การฆ่าตัวตายภายใน 1 ปีแรก", "en": "Suicide within the first year"},
            {"th": "โรคที่เป็นมาก่อนและไม่ได้แถลง", "en": "Undisclosed pre-existing conditions"},
        ],
        "premiumRange": {"min": 6000, "max": 32000, "per": "year"},
    },
    {
        "id": "prd_health_plus",
        "insurerId": "ins_demo_life",
        "category": "health",
        "name": {"th": "สุขภาพพลัส (สาธิต)", "en": "Health Plus (demo)"},
        "summary": {
            "th": "ค่ารักษาผู้ป่วยในตามจริง สูงสุดตามแผน",
            "en": "In-patient costs as charged, up to the plan limit",
        },
        "benefits": [
            {"th": "วงเงินต่อปี 1–10 ล้านบาท", "en": "1–10 million baht a year"},
            {"th": "ค่าห้องตามแผนที่เลือก", "en": "Room cost by the chosen plan"},
        ],
        "conditions": [
            {"th": "อายุ 15 วัน–70 ปีเมื่อสมัคร", "en": "Aged 15 days to 70 years when applying"},
            {
                "th": "ระยะรอคอย 30 วัน (บางโรค 120 วัน)",
                "en": "30-day waiting period (120 days for some illnesses)",
            },
        ],
        "exclusions": [
            {"th": "โรคที่เป็นมาก่อนสมัคร", "en": "Conditions from before applying"},
            {"th": "ศัลยกรรมเพื่อความงาม", "en": "Cosmetic surgery"},
        ],
        "premiumRange": {"min": 12000, "max": 85000, "per": "year"},
    },
    {
        "id": "prd_ci_care",
        "insurerId": "ins_demo_life",
        "category": "critical_illness",
        "name": {"th": "โรคร้ายแรงแคร์ (สาธิต)", "en": "Critical Care (demo)"},
        "summary": {
            "th": "เงินก้อนเมื่อตรวจพบโรคร้ายแรงตามที่กรมธรรม์ระบุ",
            "en": "A lump sum on diagnosis of a listed serious illness",
        },
        "benefits": [
            {"th": "คุ้มครองโรคร้ายแรง 40 กลุ่ม", "en": "Covers 40 serious illnesses"},
            {"th": "จ่ายเต็มทุนเมื่อตรวจพบระยะรุนแรง", "en": "Pays the full cover at a severe stage"},
        ],
        "conditions": [
            {"th": "อายุ 18–55 ปีเมื่อสมัคร", "en": "Aged 18–55 when applying"},
            {"th": "ระยะรอคอย 90 วัน", "en": "90-day waiting period"},
        ],
        "exclusions": [
            {
                "th": "โรคที่ตรวจพบก่อนสมัครหรือในระยะรอคอย",
                "en": "Illness found before applying or in the waiting period",
            }
        ],
        "premiumRange": {"min": 4000, "max": 28000, "per": "year"},
    },
    {
        "id": "prd_pa_safe",
        "insurerId": "ins_demo_life",
        "category": "accident",
        "name": {"th": "อุบัติเหตุเซฟ (สาธิต)", "en": "Accident Safe (demo)"},
        "summary": {
            "th": "คุ้มครองการบาดเจ็บและเสียชีวิตจากอุบัติเหตุ",
            "en": "Cover for injury and death from an accident",
        },
        "benefits": [
            {"th": "ค่ารักษาจากอุบัติเหตุต่อครั้ง", "en": "Treatment costs per accident"},
            {"th": "ชดเชยเมื่อทุพพลภาพหรือเสียชีวิต", "en": "A payment for disability or death"},
        ],
        "conditions": [{"th": "อายุ 1–75 ปี", "en": "Aged 1–75"}],
        "exclusions": [{"th": "กีฬาอันตรายบางประเภท", "en": "Some dangerous sports"}],
        "premiumRange": {"min": 900, "max": 5000, "per": "year"},
    },
]

BY_ID = {p["id"]: p for p in PRODUCTS}


def localized(p: dict[str, Any], lang: str) -> dict[str, Any]:
    def t(v: dict[str, str]) -> str:
        return v.get(lang) or v["th"]

    return {
        "id": p["id"],
        "insurerId": p["insurerId"],
        "category": p["category"],
        "name": t(p["name"]),
        "summary": t(p["summary"]),
        "benefits": [t(x) for x in p["benefits"]],
        "conditions": [t(x) for x in p["conditions"]],
        "exclusions": [t(x) for x in p["exclusions"]],
        "premiumRange": p["premiumRange"],
        "illustrative": True,
    }
