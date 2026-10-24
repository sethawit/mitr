"""The assistant's source library: short articles the Mitr team reviewed.
Answers come only from these. Each says where to confirm the details;
nothing here is legal, medical or financial advice."""

from typing import Any

REVIEWED = "2026-10"

ARTICLES: list[dict[str, Any]] = [
    {
        "id": "ins-beneficiary",
        "title": {"th": "ผู้รับประโยชน์คืออะไร", "en": "What a beneficiary is"},
        "body": {
            "th": "ผู้รับประโยชน์คือคนที่ได้รับเงินเมื่อเกิดเหตุตามกรมธรรม์ เช่น เมื่อผู้เอาประกันเสียชีวิต "
            "ผู้ถือกรมธรรม์ระบุชื่อและสัดส่วนได้ และเปลี่ยนได้โดยแจ้งบริษัทประกันเป็นลายลักษณ์อักษร "
            "การระบุชื่อในมิตรเป็นเพียงบันทึก ชื่อที่มีผลคือชื่อในกรมธรรม์ ตรวจกับบริษัทประกันเสมอ",
            "en": "A beneficiary is the person who receives the money when the insured event happens, "
            "such as the death of the insured person. The policyholder names them and their shares, "
            "and can change them by writing to the insurer. Names recorded in Mitr are notes only; "
            "the names in the policy are the ones that count, so always check with the insurer.",
        },
        "tags": ["beneficiary", "beneficiaries", "ผู้รับประโยชน์", "รับเงิน", "share", "สัดส่วน"],
        "source": {
            "th": "สรุปโดยทีมมิตรจากเอกสารเผยแพร่ของ คปภ.",
            "en": "Summarised by the Mitr team from OIC public guidance",
        },
    },
    {
        "id": "ins-terms",
        "title": {"th": "คำที่เจอบ่อยในกรมธรรม์", "en": "Common policy terms"},
        "body": {
            "th": "ทุนประกันคือจำนวนเงินที่บริษัทจ่ายตามเงื่อนไข เบี้ยประกันคือเงินที่ผู้ถือกรมธรรม์จ่าย "
            "ระยะรอคอยคือช่วงแรกหลังเริ่มสัญญาที่บางโรคยังไม่คุ้มครอง ข้อยกเว้นคือสิ่งที่กรมธรรม์ไม่จ่าย "
            "อ่านหน้าตารางกรมธรรม์และเงื่อนไขทั่วไปเพื่อดูตัวเลขของคุณ",
            "en": "The sum insured is what the insurer pays under the conditions. The premium is what the "
            "policyholder pays. A waiting period is the first stretch after the start when some illnesses "
            "are not yet covered. Exclusions are what the policy does not pay for. Your own numbers are "
            "in the policy schedule and general conditions.",
        },
        "tags": [
            "sum insured",
            "premium",
            "waiting period",
            "exclusion",
            "ทุนประกัน",
            "เบี้ย",
            "ระยะรอคอย",
            "ข้อยกเว้น",
            "term",
            "คำศัพท์",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากเอกสารเผยแพร่ของ คปภ.",
            "en": "Summarised by the Mitr team from OIC public guidance",
        },
    },
    {
        "id": "ins-free-look",
        "title": {
            "th": "ยกเลิกกรมธรรม์ใหม่ภายในระยะพิจารณา",
            "en": "Cancelling a new policy in the free-look period",
        },
        "body": {
            "th": "กรมธรรม์ประกันชีวิตส่วนใหญ่มีระยะเวลาให้พิจารณาหลังได้รับกรมธรรม์ ถ้าไม่ต้องการก็ขอยกเลิกและรับเบี้ยคืนตามเงื่อนไข "
            "จำนวนวันขึ้นกับช่องทางที่ซื้อ ดูในกรมธรรม์หรือถามสายด่วน คปภ. 1186",
            "en": "Most life policies give a review period after you receive the policy. If you do not want it, "
            "you can cancel and get the premium back under the conditions. The number of days depends on how "
            "it was sold; check the policy or call the OIC hotline 1186.",
        },
        "tags": ["cancel", "free look", "free-look", "ยกเลิก", "คืนเบี้ย", "refund", "ระยะพิจารณา"],
        "source": {
            "th": "สรุปโดยทีมมิตรจากเอกสารเผยแพร่ของ คปภ.",
            "en": "Summarised by the Mitr team from OIC public guidance",
        },
    },
    {
        "id": "claim-death",
        "title": {"th": "เคลมประกันชีวิตเมื่อมีผู้เสียชีวิต", "en": "Claiming life insurance after a death"},
        "body": {
            "th": "ผู้รับประโยชน์แจ้งบริษัทประกันโดยเร็ว เตรียมแบบฟอร์มเรียกร้องสินไหม สำเนามรณบัตร หนังสือรับรองสาเหตุการเสียชีวิต "
            "สำเนาบัตรประชาชนและทะเบียนบ้านของผู้เสียชีวิต และบัตรประชาชนกับสมุดบัญชีของผู้รับประโยชน์ "
            "บริษัทอาจขอเอกสารเพิ่ม ในมิตรเริ่มเคลมจากหน้ากรมธรรม์เพื่อได้รายการเอกสารเป็นงานครอบครัว",
            "en": "The beneficiary tells the insurer as soon as possible and prepares the claim form, a copy of the "
            "death certificate, the doctor's certificate of the cause of death, the deceased's ID card and house "
            "registration, and their own ID card and bank book. The insurer may ask for more. In Mitr, start a "
            "claim from the policy to get the documents as family tasks.",
        },
        "tags": [
            "claim",
            "death",
            "died",
            "passed",
            "เคลม",
            "เสียชีวิต",
            "มรณกรรม",
            "สินไหม",
            "documents",
            "เอกสาร",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากแนวปฏิบัติทั่วไปของบริษัทประกัน",
            "en": "Summarised by the Mitr team from insurers' general practice",
        },
    },
    {
        "id": "claim-hospital",
        "title": {"th": "เคลมค่ารักษาพยาบาล", "en": "Claiming hospital costs"},
        "body": {
            "th": "ถ้าโรงพยาบาลเป็นคู่สัญญากับบริษัทประกัน มักใช้สิทธิ์ได้ที่โรงพยาบาลโดยแสดงบัตรประกันและบัตรประชาชน "
            "ถ้าสำรองจ่ายเอง เก็บใบเสร็จฉบับจริง ใบแสดงรายการค่าใช้จ่าย และใบรับรองแพทย์ แล้วยื่นกับบริษัทภายในเวลาที่กรมธรรม์กำหนด",
            "en": "If the hospital works with your insurer, you can usually claim at the hospital with your insurance "
            "card and ID card. If you paid yourself, keep the original receipts, the itemised bill and the doctor's "
            "certificate, and send them to the insurer within the time the policy sets.",
        },
        "tags": ["hospital", "receipt", "เคลม", "โรงพยาบาล", "ค่ารักษา", "ใบเสร็จ", "claim", "health"],
        "source": {
            "th": "สรุปโดยทีมมิตรจากแนวปฏิบัติทั่วไปของบริษัทประกัน",
            "en": "Summarised by the Mitr team from insurers' general practice",
        },
    },
    {
        "id": "living-will",
        "title": {"th": "Living Will คืออะไร", "en": "What a Living Will is"},
        "body": {
            "th": "Living Will หรือหนังสือแสดงเจตนาตามมาตรา 12 พ.ร.บ.สุขภาพแห่งชาติ คือการบอกล่วงหน้าว่าไม่ประสงค์จะรับบริการสาธารณสุข "
            "ที่เป็นไปเพียงเพื่อยืดการตายในวาระสุดท้ายของชีวิต ทำได้ผ่านระบบ e-Living Will ของ สช. "
            "และควรคุยกับแพทย์และครอบครัว Living Will ต่างจากพินัยกรรมที่เกี่ยวกับทรัพย์สิน",
            "en": "A Living Will, under section 12 of the National Health Act, says in advance that you do not want "
            "treatment that only prolongs dying at the end of life. You can make one through the NHCO e-Living Will "
            "service, and should talk it through with your doctor and family. It is different from a will about property.",
        },
        "tags": [
            "living will",
            "ลิฟวิ่งวิล",
            "หนังสือแสดงเจตนา",
            "มาตรา 12",
            "e-living will",
            "end of life",
            "วาระสุดท้าย",
            "ใส่ท่อ",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจาก สช. (e-livingwill.nationalhealth.or.th)",
            "en": "Summarised by the Mitr team from NHCO (e-livingwill.nationalhealth.or.th)",
        },
    },
    {
        "id": "after-loss",
        "title": {"th": "สิ่งที่ครอบครัวต้องทำหลังการสูญเสีย", "en": "What a family does after a death"},
        "body": {
            "th": "แจ้งตายภายใน 24 ชั่วโมงที่สำนักงานเขตหรืออำเภอเพื่อรับมรณบัตร แจ้งบริษัทประกันและธนาคาร "
            "ติดต่อวัดหรือสถานที่ประกอบพิธี และปรึกษาทนายเรื่องมรดกถ้าจำเป็น ในมิตรเพิ่มรายการหลังการสูญเสียเป็นงานครอบครัวได้",
            "en": "Register the death within 24 hours at the district office to get the death certificate, tell the "
            "insurers and banks, contact the temple or venue, and see a lawyer about the estate if needed. In Mitr, "
            "add the after-loss checklist as family tasks.",
        },
        "tags": [
            "after",
            "death certificate",
            "มรณบัตร",
            "แจ้งตาย",
            "หลังการสูญเสีย",
            "estate",
            "มรดก",
            "what to do",
            "ต้องทำอะไร",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากกรมการปกครองและแนวปฏิบัติทั่วไป",
            "en": "Summarised by the Mitr team from the Department of Provincial Administration and general practice",
        },
    },
    {
        "id": "grief",
        "title": {"th": "เมื่อความเศร้าหนักเกินไป", "en": "When grief feels too heavy"},
        "body": {
            "th": "ความเศร้าหลังการสูญเสียเป็นเรื่องปกติและแตกต่างกันในแต่ละคน ถ้ารู้สึกหนักจนใช้ชีวิตลำบาก คุยกับนักบำบัดที่มีใบอนุญาตได้ "
            "ในหน้าช่วยเหลือ ถ้าคิดทำร้ายตัวเองโทรสายด่วนสุขภาพจิต 1323 ได้ตลอด 24 ชั่วโมง",
            "en": "Grief after a loss is normal and different for everyone. If it makes daily life hard, you can talk to a "
            "licensed therapist from Support. If you think about harming yourself, call the mental health hotline 1323 at any hour.",
        },
        "tags": [
            "grief",
            "sad",
            "เศร้า",
            "เสียใจ",
            "therapy",
            "นักบำบัด",
            "depressed",
            "ซึมเศร้า",
            "1323",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากกรมสุขภาพจิต",
            "en": "Summarised by the Mitr team from the Department of Mental Health",
        },
    },
    {
        "id": "health-schemes",
        "title": {"th": "สิทธิการรักษาพยาบาลของคุณ", "en": "Which health scheme covers you"},
        "body": {
            "th": "คนไทยส่วนใหญ่มีสิทธิการรักษาหลักหนึ่งสิทธิ: บัตรทอง (หลักประกันสุขภาพแห่งชาติ ดูแลโดย สปสช.) "
            "ประกันสังคม (สำหรับลูกจ้าง ดูแลโดยสำนักงานประกันสังคม สายด่วน 1506) หรือสวัสดิการข้าราชการ (ข้าราชการและครอบครัว ดูแลโดยกรมบัญชีกลาง) "
            "ตรวจสิทธิของตัวเองได้ที่สายด่วน สปสช. 1330 หรือไลน์ @nhso โดยใช้เลขบัตรประชาชน 13 หลัก",
            "en": "Most Thai citizens have one main health scheme: the Gold Card (Universal Coverage, run by the NHSO), "
            "Social Security (for employees, run by the Social Security Office, hotline 1506) or the Civil Servant "
            "Medical Benefit (civil servants and their families, run by the Comptroller General's Department). "
            "Check yours with the NHSO hotline 1330 or LINE @nhso, using your 13-digit ID number.",
        },
        "tags": [
            "สิทธิ",
            "สิทธิการรักษา",
            "สิทธิรักษา",
            "health scheme",
            "coverage",
            "ประกันสังคม",
            "social security",
            "ข้าราชการ",
            "civil servant",
            "1330",
            "ตรวจสิทธิ",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากข้อมูลเผยแพร่ของ สปสช. และสำนักงานประกันสังคม",
            "en": "Summarised by the Mitr team from NHSO and Social Security Office public information",
        },
    },
    {
        "id": "health-uc",
        "title": {"th": "บัตรทอง ใช้อย่างไร", "en": "Using the Gold Card"},
        "body": {
            "th": "บัตรทองหรือสิทธิ 30 บาท เป็นสิทธิของคนไทยที่ไม่มีประกันสังคมหรือสวัสดิการข้าราชการ ใช้บัตรประชาชนใบเดียว "
            "ไปที่หน่วยบริการที่ลงทะเบียนไว้ หรือหน่วยบริการที่ร่วมโครงการ 30 บาทรักษาทุกที่ "
            "ถ้าป่วยฉุกเฉินวิกฤต เข้าโรงพยาบาลที่ใกล้ที่สุดได้ เปลี่ยนหน่วยบริการหรือถามสิทธิได้ที่ 1330",
            "en": "The Gold Card, or 30-baht scheme, covers Thai citizens without Social Security or the Civil Servant "
            "benefit. Bring your ID card to the clinic or hospital you registered with, or to one in the "
            "'30 baht anywhere' programme. In a life-threatening emergency, go to the nearest hospital. "
            "Change your registered unit or ask about cover at 1330.",
        },
        "tags": [
            "บัตรทอง",
            "30 บาท",
            "gold card",
            "universal coverage",
            "สปสช",
            "nhso",
            "หลักประกันสุขภาพ",
            "ฉุกเฉิน",
            "emergency",
            "หน่วยบริการ",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากข้อมูลเผยแพร่ของ สปสช. (nhso.go.th)",
            "en": "Summarised by the Mitr team from NHSO public information (nhso.go.th)",
        },
    },
    {
        "id": "health-palliative",
        "title": {"th": "การดูแลแบบประคับประคองตามสิทธิ", "en": "Palliative care under your scheme"},
        "body": {
            "th": "ผู้ป่วยระยะท้ายใช้สิทธิบัตรทองรับการดูแลแบบประคับประคองได้ ทั้งที่โรงพยาบาลและที่บ้าน "
            "เช่น ยาบรรเทาปวด การเยี่ยมบ้านโดยทีมสุขภาพ และในบางแห่งมีการยืมอุปกรณ์ เช่น เครื่องผลิตออกซิเจน "
            "ถามทีมดูแลแบบประคับประคองของโรงพยาบาลว่ามีบริการอะไรบ้าง และคุยเรื่อง Living Will ไปพร้อมกัน",
            "en": "People at the end of life can get palliative care under the Gold Card, in hospital and at home: "
            "pain relief, home visits by a care team and, in some places, equipment on loan such as an oxygen "
            "concentrator. Ask the hospital's palliative care team what they offer, and talk about a Living Will at the same time.",
        },
        "tags": [
            "ประคับประคอง",
            "palliative",
            "ระยะท้าย",
            "ดูแลที่บ้าน",
            "home care",
            "ยาแก้ปวด",
            "pain",
            "มอร์ฟีน",
            "morphine",
            "ออกซิเจน",
            "oxygen",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากข้อมูลเผยแพร่ของ สปสช.",
            "en": "Summarised by the Mitr team from NHSO public information",
        },
    },
    {
        "id": "elder-allowance",
        "title": {"th": "เบี้ยยังชีพผู้สูงอายุ", "en": "The old-age allowance"},
        "body": {
            "th": "คนไทยอายุ 60 ปีขึ้นไปลงทะเบียนรับเบี้ยยังชีพได้ที่ อบต. เทศบาล หรือสำนักงานเขต (กรุงเทพฯ) ตามทะเบียนบ้าน "
            "อัตราเป็นขั้นบันไดตามอายุ 600 ถึง 1,000 บาทต่อเดือน และโอนเข้าบัญชีทุกเดือน "
            "หลักเกณฑ์อาจเปลี่ยน ตรวจกับสำนักงานท้องถิ่นของคุณ",
            "en": "Thai citizens aged 60 or over register for the allowance at the local administration office "
            "(OrBorTor, municipality, or the district office in Bangkok) where their house is registered. "
            "It rises with age, from 600 to 1,000 baht a month, paid into a bank account monthly. "
            "Rules can change, so check with your local office.",
        },
        "tags": [
            "เบี้ยยังชีพ",
            "ผู้สูงอายุ",
            "allowance",
            "old-age",
            "elderly",
            "60 ปี",
            "อบต",
            "เทศบาล",
            "pension",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากข้อมูลเผยแพร่ของกรมส่งเสริมการปกครองท้องถิ่น",
            "en": "Summarised by the Mitr team from Department of Local Administration public information",
        },
    },
    {
        "id": "elder-rights",
        "title": {"th": "สิทธิผู้สูงอายุที่ควรรู้", "en": "Rights for older people"},
        "body": {
            "th": "ตาม พ.ร.บ.ผู้สูงอายุ พ.ศ. 2546 คนอายุ 60 ปีขึ้นไปได้รับความสะดวกในโรงพยาบาลรัฐ เช่น ช่องทางพิเศษ "
            "และส่วนลดค่าโดยสารขนส่งสาธารณะบางประเภท ใช้บัตรประชาชนแสดงอายุ "
            "ถ้าผู้สูงอายุที่ยากจนเสียชีวิต ญาติขอเงินสงเคราะห์จัดการศพตามประเพณีได้ที่สำนักงานพัฒนาสังคมฯ จังหวัด หรือสายด่วน 1300",
            "en": "Under the Older Persons Act 2003, people aged 60 or over get easier access at state hospitals, such as "
            "a separate queue, and discounts on some public transport; the ID card shows your age. If an older "
            "person in poverty dies, the family can ask for funeral assistance at the provincial social development "
            "office or the 1300 hotline.",
        },
        "tags": [
            "ผู้สูงอายุ",
            "บัตรผู้สูงอายุ",
            "สิทธิผู้สูงอายุ",
            "older",
            "elderly",
            "senior",
            "ส่วนลด",
            "discount",
            "จัดการศพ",
            "funeral assistance",
            "1300",
        ],
        "source": {
            "th": "สรุปโดยทีมมิตรจากข้อมูลเผยแพร่ของกรมกิจการผู้สูงอายุ",
            "en": "Summarised by the Mitr team from Department of Older Persons public information",
        },
    },
]

BY_ID = {a["id"]: a for a in ARTICLES}
