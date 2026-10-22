"""Fills a local database with demo data so every screen has something to show:
`uv run python -m app.demo`. All people, shops and therapists are fictional.

It goes through the real API (in-process), so the data follows the same
rules as real use. It refuses to run when ENVIRONMENT=production, and the
accounts it creates are listed in `DEMO_ACCOUNTS` below.
"""

import sys
from typing import Any

from fastapi.testclient import TestClient
from sqlalchemy import select

from .config import get_settings
from .db import SessionLocal
from .main import app
from .models import Account, AdminUser, new_id
from .security import admin_token, hash_secret

API = "/api/v1"
PASSWORD = "mitr-demo-2026"
# The vault accepts only real PDFs and photos, so the demo uploads a one-page PDF.
DEMO_PDF = (
    b"%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n"
    b"2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n"
    b"3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]>>endobj\n"
    b"trailer<</Root 1 0 R>>\n%%EOF\n"
)

# email, role in the story
DEMO_ACCOUNTS = [
    (
        "alex@example.com",
        "2.0: protects their family; policies, beneficiaries, a claim, a request for their father",
    ),
    ("ploy@example.com", "Alex's spouse, the family organiser; shares her own policy back"),
    ("prasert@example.com", "Alex's father; asked to consent to an insurance request"),
    ("mali@example.com", "patient: planning ahead, family invited, funeral and therapy arranged"),
    ("fah@example.com", "Mali's daughter, the coordinator"),
    ("ton@example.com", "Mali's brother, sees the funeral and tasks only"),
    ("somsri@example.com", "patient whose passing the team has verified"),
    ("namsai@example.com", "Somsri's daughter, coordinator during the after-loss case"),
    ("wat-pho-ngam@example.com", "partner portal: a temple"),
    ("dr-fon@example.com", "partner portal: a therapist"),
    ("insurer@demolife.example", "partner portal: Demo Life Assurance (insurer leads)"),
    ("demo-agent@example.com", "team console as an agent (own or unassigned work only)"),
]

ANSWERS = [
    {"questionId": "readiness", "optionIds": ["thought"]},
    {
        "questionId": "topics",
        "optionIds": ["living_will", "funeral", "loved_one", "assets", "message"],
    },
    {"questionId": "lw_status", "optionIds": ["not_made"]},
    {"questionId": "religion", "optionIds": ["buddhist"]},
    {"questionId": "loved_one", "optionIds": ["child"]},
    {"questionId": "assets_kind", "optionIds": ["property", "bank"]},
    {"questionId": "message_to", "optionIds": [], "text": "ฟ้า"},
]


def b(th: str, en: str) -> dict[str, str]:
    return {"th": th, "en": en}


AREAS = [
    (b("บางกอกน้อย", "Bangkok Noi"), 13.770, 100.476),
    (b("ปทุมวัน", "Pathum Wan"), 13.744, 100.522),
    (b("บางนา", "Bang Na"), 13.668, 100.605),
]
HOSPITALS = [
    (b("โรงพยาบาลศิริราช", "Siriraj Hospital"), 13.759, 100.485),
    (b("โรงพยาบาลจุฬาลงกรณ์", "King Chulalongkorn Memorial Hospital"), 13.732, 100.536),
]
# kind, name, area, detail, price, lat, lng, tags
VENDORS = [
    (
        "temple",
        b("วัดโพธิ์งาม (สาธิต)", "Wat Pho Ngam (demo)"),
        b("บางกอกน้อย", "Bangkok Noi"),
        b("ศาลาพร้อมพระสวด 3 คืน", "Hall with three nights of chanting"),
        18000,
        13.765,
        100.480,
        ["buddhist"],
    ),
    (
        "temple",
        b("วัดสันติธรรม (สาธิต)", "Wat Santitham (demo)"),
        b("ปทุมวัน", "Pathum Wan"),
        b("ศาลาขนาดเล็ก สวด 3 คืน", "Small hall, three nights"),
        12000,
        13.740,
        100.520,
        ["buddhist", "budget"],
    ),
    (
        "temple",
        b("โบสถ์แสงพระคุณ (สาธิต)", "Grace Light Church (demo)"),
        b("ปทุมวัน", "Pathum Wan"),
        b("พิธีนมัสการและห้องรับรอง", "Service and reception room"),
        15000,
        13.746,
        100.528,
        ["christian"],
    ),
    (
        "temple",
        b("มัสยิดนูรุลอิสลาม (สาธิต)", "Nurul Islam Mosque (demo)"),
        b("บางนา", "Bang Na"),
        b("ละหมาดและพิธีฝังตามหลักศาสนา", "Prayers and burial rites"),
        9000,
        13.670,
        100.600,
        ["muslim", "budget"],
    ),
    (
        "coffin",
        b("หีบศพสุขสงบ (สาธิต)", "Suk Sangob Coffins (demo)"),
        b("บางกอกน้อย", "Bangkok Noi"),
        b("โลงเรียบง่าย รถรับศพ และการดูแลร่าง", "Simple coffin, transport and body care"),
        12500,
        13.768,
        100.478,
        ["simple", "budget"],
    ),
    (
        "coffin",
        b("หีบศพศิลป์ไทย (สาธิต)", "Thai Art Coffins (demo)"),
        b("ปทุมวัน", "Pathum Wan"),
        b("โลงแกะสลักลายไทย รถรับศพ", "Carved Thai coffin and transport"),
        38000,
        13.738,
        100.525,
        ["carved", "premium"],
    ),
    (
        "flower",
        b("ดอกไม้ขาวบริสุทธิ์ (สาธิต)", "Pure White Flowers (demo)"),
        b("บางกอกน้อย", "Bangkok Noi"),
        b("พวงหรีดและดอกไม้หน้าศพโทนขาว", "White wreaths and casket flowers"),
        6200,
        13.761,
        100.481,
        ["white"],
    ),
    (
        "flower",
        b("สวนดอกไม้สดใส (สาธิต)", "Bright Garden Flowers (demo)"),
        b("บางนา", "Bang Na"),
        b("ดอกไม้หลากสี", "Colourful arrangements"),
        3900,
        13.672,
        100.610,
        ["colourful", "budget"],
    ),
    (
        "food",
        b("ครัวบ้านสวน (สาธิต)", "Baan Suan Kitchen (demo)"),
        b("บางกอกน้อย", "Bangkok Noi"),
        b("อาหารไทยสำหรับแขก 100 ท่าน 3 คืน", "Thai food for 100 guests, three nights"),
        14800,
        13.769,
        100.471,
        ["thai"],
    ),
    (
        "food",
        b("ครัวฮาลาลรวมใจ (สาธิต)", "Ruam Jai Halal Kitchen (demo)"),
        b("บางนา", "Bang Na"),
        b("อาหารฮาลาล 100 ท่าน", "Halal food for 100 guests"),
        15500,
        13.668,
        100.603,
        ["halal", "thai"],
    ),
    (
        "food",
        b("ครัวเจใจดี (สาธิต)", "Jai Dee Vegetarian (demo)"),
        b("ปทุมวัน", "Pathum Wan"),
        b("อาหารเจ 80 ท่าน", "Vegetarian food for 80 guests"),
        9800,
        13.742,
        100.530,
        ["vegetarian", "budget"],
    ),
]
THERAPISTS = [
    {
        "name": b("คุณฝน ใจเย็น (สาธิต)", "Fon Jaiyen (demo)"),
        "title": b("นักจิตวิทยาคลินิกเด็ก", "Child clinical psychologist"),
        "licenseNo": "DEMO-PSY-1042",
        "yearsExperience": 9,
        "currentWork": b("คลินิกใจดี บางกอกน้อย", "Jaidee Clinic, Bangkok Noi"),
        "bio": b(
            "ทำงานกับเด็กที่สูญเสียคนในครอบครัว ใช้การเล่นและศิลปะช่วยให้เด็กเล่าความรู้สึก",
            "Works with children who lost a family member, using play and art.",
        ),
        "education": [b("ปริญญาโท จิตวิทยาคลินิก", "MSc Clinical Psychology")],
        "approaches": [b("การบำบัดด้วยการเล่น", "Play therapy"), b("ศิลปะบำบัด", "Art therapy")],
        "availability": b("จันทร์ พุธ เสาร์ 10:00–18:00", "Mon, Wed, Sat 10:00–18:00"),
        "specialties": ["child", "teen", "grief"],
        "languages": ["th", "en"],
        "clinic": b("คลินิกใจดี", "Jaidee Clinic"),
        "area": b("บางกอกน้อย", "Bangkok Noi"),
        "phone": "02-000-1042",
        "pricePerSession": 1500,
        "lat": 13.763,
        "lng": 100.483,
        "reviews": [("แม่น้องเมย์", 5, "ลูกกลับมายิ้มได้อีกครั้ง"), ("พ่อน้องภูมิ", 5, "อธิบายให้เด็กเข้าใจง่ายมาก")],
    },
    {
        "name": b("คุณกานต์ สายใจ (สาธิต)", "Karn Saijai (demo)"),
        "title": b("นักให้คำปรึกษาด้านการสูญเสีย", "Grief counsellor"),
        "licenseNo": "DEMO-CSL-2210",
        "yearsExperience": 14,
        "currentWork": b("ศูนย์ดูแลใจปทุมวัน", "Pathum Wan Care Centre"),
        "bio": b(
            "ดูแลผู้ใหญ่และผู้สูงอายุหลังการสูญเสีย ทั้งรายบุคคลและครอบครัว",
            "Supports adults and older people after a loss, alone or as a family.",
        ),
        "education": [b("ปริญญาโท การปรึกษาครอบครัว", "MA Family Counselling")],
        "approaches": [
            b("การปรึกษาเรื่องความเศร้า", "Grief counselling"),
            b("ครอบครัวบำบัด", "Family therapy"),
        ],
        "availability": b("อังคาร–ศุกร์ 09:00–17:00", "Tue–Fri 09:00–17:00"),
        "specialties": ["adult", "elderly", "grief", "family"],
        "languages": ["th"],
        "clinic": b("ศูนย์ดูแลใจปทุมวัน", "Pathum Wan Care Centre"),
        "area": b("ปทุมวัน", "Pathum Wan"),
        "phone": "02-000-2210",
        "pricePerSession": 1800,
        "lat": 13.736,
        "lng": 100.533,
        "reviews": [("คุณวิไล", 4, "ช่วยให้ครอบครัวคุยกันได้อีกครั้ง")],
    },
]


class Demo:
    def __init__(self) -> None:
        self.c = TestClient(app)
        with SessionLocal() as db:
            admin = db.scalar(select(AdminUser).where(AdminUser.email == "demo-staff@example.com"))
            if admin is None:
                admin = AdminUser(
                    id=new_id("adm"),
                    email="demo-staff@example.com",
                    name="Demo staff",
                    password_hash=hash_secret(PASSWORD),
                )
                db.add(admin)
                db.commit()
            self.adm = {"headers": {"Authorization": f"Bearer {admin_token(admin)}"}}

    def call(self, method: str, path: str, who=None, **kw) -> Any:
        """[who] is a session from sign_up: its headers, plus the `for` param
        when a family member acts on the person who invited them."""
        r = self.c.request(method, f"{API}{path}", **(who or {}), **kw)
        if r.status_code >= 400:
            raise SystemExit(f"{method} {path} -> {r.status_code} {r.text}")
        return r.json() if r.content else None

    def sign_up(self, email: str, name: str, **extra) -> dict[str, Any]:
        body = {
            "email": email,
            "password": PASSWORD,
            "name": name,
            "consents": ["terms", "privacy"],
            **extra,
        }
        s = self.call("POST", "/auth/signup", json=body)
        who: dict[str, Any] = {"headers": {"Authorization": f"Bearer {s['token']}"}}
        if s["account"]["caringFor"]:
            who["params"] = {"for": s["account"]["caringFor"][0]["personId"]}
        return who

    def run(self) -> None:
        a = self.adm
        areas = [
            self.call("POST", "/admin/areas", a, json={"name": n, "lat": la, "lng": ln})
            for n, la, ln in AREAS
        ]
        hosp = [
            self.call("POST", "/admin/hospitals", a, json={"name": n, "lat": la, "lng": ln})
            for n, la, ln in HOSPITALS
        ]
        shop: dict[str, str] = {}
        for kind, name, area, detail, price, la, ln, tags in VENDORS:
            v = self.call(
                "POST",
                "/admin/vendors",
                a,
                json={
                    "kind": kind,
                    "name": name,
                    "area": area,
                    "detail": detail,
                    "price": price,
                    "phone": "02-000-" + str(1000 + len(shop)),
                    "lat": la,
                    "lng": ln,
                    "tags": tags,
                },
            )
            shop[name["en"]] = v["id"]
        ther = []
        for t in THERAPISTS:
            body = {k: v for k, v in t.items() if k != "reviews"}
            x = self.call("POST", "/admin/therapists", a, json=body)
            for author, rating, text in t["reviews"]:
                self.call(
                    "POST",
                    f"/admin/therapists/{x['id']}/reviews",
                    a,
                    json={"author": author, "rating": rating, "text": text},
                )
            ther.append(x["id"])
        org = self.call(
            "POST",
            "/admin/organizations",
            a,
            json={"name": "ประกันชีวิตสาธิต (Demo Life)", "kind": "insurer"},
        )
        self.call(
            "POST",
            "/admin/partners",
            a,
            json={
                "email": "wat-pho-ngam@example.com",
                "name": "สำนักงานวัดโพธิ์งาม",
                "shopId": shop["Wat Pho Ngam (demo)"],
                "password": PASSWORD,
            },
        )
        self.call(
            "POST",
            "/admin/partners",
            a,
            json={
                "email": "dr-fon@example.com",
                "name": "คุณฝน",
                "shopId": ther[0],
                "password": PASSWORD,
            },
        )

        picks = {
            "temple": shop["Wat Pho Ngam (demo)"],
            "coffin": shop["Suk Sangob Coffins (demo)"],
            "flower": shop["Pure White Flowers (demo)"],
            "food": shop["Baan Suan Kitchen (demo)"],
        }
        prefs = {
            "religion": "buddhist",
            "theme": "simple",
            "song": "ลาวดวงเดือน",
            "food": "thai",
            "flowers": "white",
            "coffin": "simple",
            "budget": "standard",
            "hospitalId": hosp[0]["id"],
        }

        # Mali: still planning; her family is set up and helping.
        mali = self.sign_up(
            "mali@example.com", "คุณมะลิ ใจงาม", answers=ANSWERS, orgCode=org["joinCode"]
        )
        self.call(
            "PUT",
            "/me/funeral-order",
            mali,
            json={"areaId": areas[0]["id"], "picks": picks, "preferences": prefs},
        )
        self.call("POST", "/me/funeral-order/confirm", mali)
        need = {
            "recipientName": "ฟ้า",
            "relation": "child",
            "recipientAge": 9,
            "hospitalId": hosp[0]["id"],
        }
        tp = self.call(
            "POST",
            "/me/therapy-plans",
            mali,
            json={"therapistId": ther[0], "need": need, "sessions": 4, "mode": "after_passing"},
        )
        self.call("POST", f"/me/therapy-plans/{tp['id']}/confirm", mali)
        self.call(
            "PUT",
            "/me/wishes",
            mali,
            json={
                "care": ["ไม่ต้องการใส่ท่อช่วยหายใจ หากเป็นการยื้อความตายเท่านั้น", "อยากอยู่บ้านให้นานที่สุด"],
                "funeral": ["พิธีแบบพุทธ เรียบง่าย ดอกไม้สีขาว", "เปิดเพลงลาวดวงเดือนในวันสุดท้าย"],
                "people": ["อยากให้ฟ้ามีคนคุยด้วยหลังแม่จากไป"],
                "practical": ["โฉนดที่ดินอยู่ในตู้เซฟห้องนอน"],
                "messages": ["ฝากบอกฟ้าว่าแม่ภูมิใจในตัวลูกเสมอ"],
            },
        )
        fah_inv = self.call(
            "POST",
            "/me/family",
            mali,
            json={"name": "ฟ้า ใจงาม", "relation": "ลูกสาว", "role": "coordinator"},
        )
        ton_inv = self.call(
            "POST",
            "/me/family",
            mali,
            json={"name": "ต้น ใจงาม", "relation": "น้องชาย", "permissions": ["funeral", "tasks"]},
        )
        self.call(
            "POST",
            "/me/family",
            mali,
            json={"name": "ป้าแดง", "relation": "ป้า", "permissions": ["funeral"]},
        )
        self.sign_up("fah@example.com", "ฟ้า ใจงาม", inviteCode=fah_inv["code"])
        ton = self.sign_up("ton@example.com", "ต้น ใจงาม", inviteCode=ton_inv["code"])
        for item in (
            {
                "kind": "insurance",
                "title": "ประกันชีวิต",
                "provider": "ประกันชีวิตสาธิต",
                "reference": "DEMO-POL-88123",
                "instructions": "โทรหาตัวแทน คุณสมชาย 08-0000-0001 พร้อมมรณบัตร",
                "release": "after_passing",
            },
            {
                "kind": "bank",
                "title": "บัญชีออมทรัพย์",
                "provider": "ธนาคารสาธิต",
                "reference": "DEMO-123-4-56789",
                "instructions": "ต้องมีผู้จัดการมรดกก่อนถอน",
                "release": "after_passing",
            },
            {
                "kind": "property",
                "title": "บ้านและที่ดิน",
                "provider": "สำนักงานที่ดินบางกอกน้อย",
                "reference": "โฉนดเลขที่ DEMO-4521",
                "instructions": "โฉนดอยู่ในตู้เซฟห้องนอน",
                "release": "now",
            },
            {
                "kind": "digital",
                "title": "Facebook",
                "provider": "Meta",
                "instructions": "ขอให้เปลี่ยนเป็นบัญชีรำลึก",
                "release": "after_passing",
            },
        ):
            self.call("POST", "/me/vault", mali, json=item)
        self.call(
            "POST",
            "/me/files",
            mali,
            files={"file": ("สำเนาบัตรประชาชน (สาธิต).pdf", DEMO_PDF, "application/pdf")},
            data={"category": "identity", "release": "now"},
        )
        self.call(
            "POST",
            "/me/files",
            mali,
            files={"file": ("กรมธรรม์ (สาธิต).pdf", DEMO_PDF, "application/pdf")},
            data={"category": "insurance", "release": "after_passing"},
        )
        members = {m["name"]: m["id"] for m in self.call("GET", "/me/family", mali)}
        self.call(
            "POST",
            "/me/messages",
            mali,
            json={
                "recipients": "ฟ้า",
                "body": "แม่ภูมิใจในตัวลูกเสมอ ดูแลตัวเองดี ๆ นะลูก",
                "recipientMemberIds": [members["ฟ้า ใจงาม"]],
            },
        )
        self.call(
            "POST",
            "/me/messages",
            mali,
            json={
                "recipients": "ต้น",
                "body": "ขอบคุณที่อยู่ข้างพี่มาตลอด",
                "recipientMemberIds": [members["ต้น ใจงาม"]],
            },
        )
        for title, who, cat in (
            ("นัดคุยกับคุณหมอเรื่อง Living Will", "patient", "care"),
            ("ทำ Living Will ในระบบ e-Living Will", "patient", "care"),
            ("หาโฉนดตัวจริงและถ่ายสำเนาเก็บใน LifeVault", members["ฟ้า ใจงาม"], "admin"),
            ("โทรถามวัดเรื่องศาลาว่างช่วงเดือนหน้า", members["ต้น ใจงาม"], "funeral"),
        ):
            self.call(
                "POST", "/me/tasks", mali, json={"title": title, "assignee": who, "category": cat}
            )
        done = self.call("GET", "/me/tasks", ton)[-1]
        self.call("PATCH", f"/me/tasks/{done['id']}", ton, json={"status": "done"})
        self.call("POST", "/me/memories", mali, json={"text": "ปีนี้อยากพาฟ้าไปทะเลอีกสักครั้ง"})

        # Somsri: her daughter reported the passing and the team verified it.
        somsri = self.sign_up("somsri@example.com", "คุณสมศรี ใจดี", answers=ANSWERS)
        self.call(
            "PUT",
            "/me/funeral-order",
            somsri,
            json={
                "areaId": areas[1]["id"],
                "picks": {
                    "temple": shop["Wat Santitham (demo)"],
                    "coffin": shop["Suk Sangob Coffins (demo)"],
                    "flower": shop["Pure White Flowers (demo)"],
                    "food": shop["Jai Dee Vegetarian (demo)"],
                },
                "preferences": {**prefs, "food": "vegetarian", "budget": "low"},
            },
        )
        self.call("POST", "/me/funeral-order/confirm", somsri)
        ns_inv = self.call(
            "POST",
            "/me/family",
            somsri,
            json={"name": "น้ำใส ใจดี", "relation": "ลูกสาว", "role": "coordinator"},
        )
        ns_id = ns_inv["id"]
        self.call(
            "POST",
            "/me/messages",
            somsri,
            json={
                "recipients": "น้ำใส",
                "body": "แม่ขอบใจที่ลูกดูแลแม่จนวันสุดท้าย",
                "recipientMemberIds": [ns_id],
            },
        )
        self.call(
            "POST",
            "/me/vault",
            somsri,
            json={
                "kind": "insurance",
                "title": "ประกันชีวิต",
                "provider": "ประกันชีวิตสาธิต",
                "reference": "DEMO-POL-55021",
                "instructions": "ผู้รับประโยชน์คือน้ำใส",
            },
        )
        namsai = self.sign_up("namsai@example.com", "น้ำใส ใจดี", inviteCode=ns_inv["code"])
        self.call(
            "POST",
            "/me/service-requests",
            namsai,
            json={"kind": "passing", "note": "คุณแม่จากไปเมื่อเช้านี้ที่บ้าน", "urgent": True},
        )
        with SessionLocal() as db:
            pid = db.scalar(select(Account.patient_id).where(Account.email == "somsri@example.com"))
        self.call("POST", f"/admin/patients/{pid}/verify-passing", a, json={"verified": True})
        for step in ("transport", "venue"):
            self.call("PATCH", f"/admin/patients/{pid}/case", a, json={"step": step, "done": True})
        first = self.call("GET", "/me/tasks", namsai)[0]
        self.call("PATCH", f"/me/tasks/{first['id']}", namsai, json={"status": "done"})
        self.call("POST", "/me/memories", namsai, json={"text": "แม่ชอบทำขนมไทยให้หลาน ๆ ทุกวันอาทิตย์"})
        self.call(
            "PUT",
            "/me/memorial",
            namsai,
            json={
                "title": "คุณสมศรี ใจดี",
                "story": "ครูประถมผู้ใจดี สอนหนังสือ 32 ปี รักต้นไม้และหลาน ๆ",
                "published": True,
            },
        )

        # Somsri's life policy: Namsai, the beneficiary, has started the claim.
        pol = self.call(
            "POST",
            "/me/policies",
            somsri,
            json={
                "insurerId": "ins_ruamjai",
                "product": "ประกันชีวิตสะสมทรัพย์",
                "kind": "life",
                "number": "DEMO-POL-55021",
                "coverage": 500_000,
                "premium": 12_000,
                "beneficiaries": [{"name": "น้ำใส ใจดี", "relationship": "ลูกสาว", "share": 100}],
                "claimInstructions": "โทรหาตัวแทน คุณวีระ 081-000-0000",
            },
        )
        claim = self.call(
            "POST", "/me/claims", namsai, json={"policyId": pol["id"], "kind": "death"}
        )
        for t in claim["tasks"][:2]:
            self.call("PATCH", f"/me/tasks/{t['id']}", namsai, json={"status": "done"})
        self.call("POST", f"/me/claims/{claim['id']}/help", namsai)

        self.alex_family()

        # Requests for the console.
        self.call(
            "POST",
            "/me/service-requests",
            mali,
            json={"kind": "lawyer", "note": "อยากทำพินัยกรรมให้ถูกต้อง"},
        )
        self.call("POST", "/me/service-requests", ton, json={"kind": "grief"})

    def alex_family(self) -> None:
        """Mitr 2.0's family: Alex protects their spouse, parents and child."""
        from datetime import UTC, datetime, timedelta

        def days(n: int) -> str:
            return (datetime.now(UTC) + timedelta(days=n)).isoformat()

        alex = self.sign_up("alex@example.com", "อเล็กซ์ ศรีสุข")
        ploy_inv = self.call(
            "POST",
            "/me/family",
            alex,
            json={"name": "พลอย ศรีสุข", "relation": "คู่สมรส", "role": "coordinator"},
        )
        dad_inv = self.call(
            "POST",
            "/me/family",
            alex,
            json={"name": "ประเสริฐ ศรีสุข", "relation": "พ่อ", "permissions": ["policies", "plan"]},
        )
        self.call("POST", "/me/family", alex, json={"name": "แม่บุญมา ศรีสุข", "relation": "แม่"})
        self.call(
            "POST", "/me/family", alex, json={"name": "น้องข้าว ศรีสุข", "relation": "ลูก (8 ขวบ)"}
        )
        ploy = self.sign_up("ploy@example.com", "พลอย ศรีสุข", inviteCode=ploy_inv["code"])
        dad = self.sign_up("prasert@example.com", "ประเสริฐ ศรีสุข", inviteCode=dad_inv["code"])
        own = {"headers": ploy["headers"]}

        self.call(
            "POST",
            "/me/policies",
            alex,
            json={
                "insurerId": "ins_demo_life",
                "product": "Family Term 20 (demo)",
                "kind": "life",
                "number": "DL-2026-118804",
                "coverage": 3_000_000,
                "premium": 14_500,
                "frequency": "yearly",
                "renewsOn": days(200),
                "beneficiaries": [
                    {"name": "พลอย ศรีสุข", "relationship": "คู่สมรส", "share": 60},
                    {"name": "น้องข้าว ศรีสุข", "relationship": "ลูก", "share": 40},
                ],
                "claimInstructions": "Call Demo Life 02-000-1111 and quote the policy number.",
            },
        )
        health = self.call(
            "POST",
            "/me/policies",
            alex,
            json={
                "insurerId": "ins_sabai",
                "product": "Sabai Health 1M (demo)",
                "kind": "health",
                "number": "SB-77120",
                "coverage": 1_000_000,
                "premium": 2_350,
                "frequency": "monthly",
                "renewsOn": days(20),
            },
        )
        # A life policy from work with no beneficiary yet: a suggested step.
        self.call(
            "POST",
            "/me/policies",
            alex,
            json={
                "insurerName": "Group life via employer",
                "product": "Group Life",
                "kind": "life",
                "coverage": 500_000,
            },
        )
        self.call(
            "PUT",
            "/me/analysis/goals",
            alex,
            json={
                "goals": [
                    {"kind": "debts", "amount": 2_400_000, "note": "home loan"},
                    {"kind": "education", "amount": 1_500_000},
                    {"kind": "funeral", "amount": 200_000},
                    {"kind": "medical", "amount": 500_000},
                ]
            },
        )
        claim = self.call(
            "POST", "/me/claims", alex, json={"policyId": health["id"], "kind": "hospital"}
        )
        self.call("PATCH", f"/me/claims/{claim['id']}", alex, json={"status": "submitted"})
        # Ploy keeps her own policy and shares it back with Alex.
        self.call(
            "POST",
            "/me/policies",
            own,
            json={
                "insurerId": "ins_demo_life",
                "product": "Critical Care (demo)",
                "kind": "critical_illness",
                "coverage": 1_000_000,
                "renewsOn": days(90),
            },
        )
        # Ploy adds Alex to her own circle; Alex joins with the code.
        back = self.call(
            "POST",
            "/me/family",
            own,
            json={"name": "อเล็กซ์ ศรีสุข", "relation": "คู่สมรส", "permissions": ["policies"]},
        )
        self.call("POST", "/me/join", alex, json={"code": back["code"]})
        # Alex asks Demo Life about cover for their father; he has not answered yet.
        dad_id = self.call("GET", "/me", {"headers": dad["headers"]})["personId"]
        self.call(
            "POST",
            "/me/inquiries",
            alex,
            json={"productId": "prd_health_plus", "kind": "consultation", "forPersonId": dad_id},
        )
        # And one for themselves, which Demo Life has picked up.
        inq = self.call(
            "POST",
            "/me/inquiries",
            alex,
            json={"productId": "prd_ci_care", "kind": "quote", "consent": True},
        )
        self.call(
            "POST",
            "/admin/partners",
            self.adm,
            json={
                "email": "insurer@demolife.example",
                "name": "Demo Life team",
                "shopId": "ins_demo_life",
                "password": PASSWORD,
            },
        )
        tok = self.call(
            "POST",
            "/partner/auth/signin",
            json={"email": "insurer@demolife.example", "password": PASSWORD},
        )["token"]
        self.call(
            "PATCH",
            f"/partner/insurer/leads/{inq['id']}",
            {"headers": {"Authorization": f"Bearer {tok}"}},
            json={"status": "contacted", "note": "We will call on Tuesday afternoon."},
        )
        self.call(
            "POST",
            "/admin/staff",
            self.adm,
            json={
                "email": "demo-agent@example.com",
                "name": "Demo agent",
                "password": PASSWORD,
                "role": "agent",
            },
        )


def main() -> None:
    if get_settings().environment == "production":
        sys.exit("refusing to load demo data in production")
    with SessionLocal() as db:
        if db.scalar(select(Account.id).where(Account.email == "mali@example.com")):
            sys.exit("demo data is already loaded")
    Demo().run()
    print("demo data loaded; every demo account uses the password in app/demo.py (PASSWORD)")
    for email, role in DEMO_ACCOUNTS:
        print(f"  {email:28} {role}")
    print("  demo-staff@example.com       team console")


if __name__ == "__main__":
    main()
