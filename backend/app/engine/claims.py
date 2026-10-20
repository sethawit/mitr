"""What a family usually gathers for an insurance claim in Thailand, by claim
kind. General guidance: each insurer's own claim form and list win."""

from .after_loss import Step

CHECK = {"th": "ตรวจรายการกับบริษัทประกันก่อนส่ง", "en": "Check the list with the insurer before sending"}


def _s(kind: str, key: str, th: str, en: str) -> Step:
    return Step(f"claim.{kind}.{key}", "claim", 7, {"th": th, "en": en}, CHECK)


CHECKLISTS: dict[str, tuple[Step, ...]] = {
    "death": (
        _s("death", "form", "กรอกแบบฟอร์มเรียกร้องสินไหมมรณกรรม", "Fill in the death claim form"),
        _s("death", "certificate", "สำเนามรณบัตร", "Copy of the death certificate"),
        _s(
            "death",
            "cause",
            "หนังสือรับรองสาเหตุการเสียชีวิตจากแพทย์",
            "Doctor's certificate of the cause of death",
        ),
        _s(
            "death",
            "insured_id",
            "สำเนาบัตรประชาชนและทะเบียนบ้านของผู้เสียชีวิต (ประทับตาย)",
            "Copy of the deceased's ID card and house registration, stamped deceased",
        ),
        _s(
            "death",
            "claimant_id",
            "สำเนาบัตรประชาชนและสมุดบัญชีธนาคารของผู้รับประโยชน์",
            "Beneficiary's ID card and bank book copies",
        ),
        _s("death", "policy", "กรมธรรม์ฉบับจริงหรือสำเนา", "The policy document or a copy"),
    ),
    "illness": (
        _s("illness", "form", "กรอกแบบฟอร์มเรียกร้องสินไหม", "Fill in the claim form"),
        _s(
            "illness",
            "diagnosis",
            "ใบรับรองแพทย์ระบุการวินิจฉัย",
            "Doctor's certificate with the diagnosis",
        ),
        _s(
            "illness",
            "results",
            "ผลตรวจที่ยืนยันการวินิจฉัย (เช่น ผลชิ้นเนื้อ)",
            "Test results confirming the diagnosis (such as pathology)",
        ),
        _s("illness", "id", "สำเนาบัตรประชาชนและสมุดบัญชีธนาคาร", "ID card and bank book copies"),
    ),
    "accident": (
        _s("accident", "form", "กรอกแบบฟอร์มเรียกร้องสินไหม", "Fill in the claim form"),
        _s(
            "accident",
            "medical",
            "ใบรับรองแพทย์และใบเสร็จค่ารักษา",
            "Doctor's certificate and medical receipts",
        ),
        _s("accident", "police", "บันทึกประจำวันของตำรวจ (ถ้ามี)", "Police report (if there is one)"),
        _s("accident", "id", "สำเนาบัตรประชาชนและสมุดบัญชีธนาคาร", "ID card and bank book copies"),
    ),
    "hospital": (
        _s(
            "hospital",
            "form",
            "กรอกแบบฟอร์มเรียกร้องสินไหม (หรือใช้สิทธิ์ที่โรงพยาบาล)",
            "Fill in the claim form (or claim at the hospital)",
        ),
        _s("hospital", "discharge", "สรุปการรักษาเมื่อออกจากโรงพยาบาล", "Discharge summary"),
        _s("hospital", "bill", "ใบเสร็จและรายการค่าใช้จ่ายแยกรายการ", "Receipts and the itemised bill"),
        _s("hospital", "id", "สำเนาบัตรประชาชน", "ID card copy"),
    ),
}

ALL_STEPS = tuple(s for steps in CHECKLISTS.values() for s in steps)
