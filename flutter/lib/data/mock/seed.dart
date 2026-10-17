import '../models/care.dart';
import '../models/people.dart';
import '../models/wishes.dart';
import 'mock_state.dart';

/// Stable IDs reused by every repository (CLAUDE.md section 8).
class DemoIds {
  const DemoIds._();
  static const patient = 'pt-001';
  static const caregiver = 'cg-001';
  static const sister = 'cg-002';
  static const organizer = 'org-001';
  static const organizer2 = 'org-002';
  static const admin = 'admin-001';
}

/// Thai honorific prefix stripped when showing a contact's initial.
const thaiHonorific = 'คุณ';

/// Family display name shared with funeral organizers (fictional).
const demoFamilyName = 'ครอบครัวใจดี (DEMO)';

/// Demo personas for the role switcher. NOT authentication.
const demoUsers = [
  DemoUser(
    id: DemoIds.patient,
    name: 'คุณสมศรี ใจดี (DEMO)',
    role: UserRole.patient,
    patientId: DemoIds.patient,
    subtitle: 'ผู้ใช้หลัก อายุ 62 ปี — ข้อมูลสมมติ',
  ),
  DemoUser(
    id: DemoIds.caregiver,
    name: 'คุณวิทยา ใจดี (DEMO)',
    role: UserRole.caregiver,
    patientId: DemoIds.patient,
    contactId: DemoIds.caregiver,
    subtitle: 'บุตรชาย / ผู้ดูแลหลัก — ข้อมูลสมมติ',
  ),
  DemoUser(
    id: DemoIds.organizer,
    name: 'สงบสุข ฌาปนกิจ (DEMO)',
    role: UserRole.organizer,
    subtitle: 'ผู้จัดงานศพตัวอย่าง — ไม่ใช่บริษัทจริง',
  ),
  DemoUser(
    id: DemoIds.admin,
    name: 'ผู้ดูแลระบบสาธิต (DEMO)',
    role: UserRole.admin,
    subtitle: 'ควบคุมสถานการณ์จำลองเท่านั้น',
  ),
];

DemoUser demoUserFor(UserRole role) =>
    demoUsers.firstWhere((u) => u.role == role);

/// After-death checklist created only when the admin simulates a verified
/// death event. No invented government deadlines.
List<FamilyTask> afterDeathTasks(String patientId) =>
    [
          (
            'ad-docs',
            'ขอเอกสารรับรองการเสียชีวิตอย่างเป็นทางการ',
            'ติดต่อโรงพยาบาลหรือหน่วยงานที่เกี่ยวข้องตามขั้นตอนจริง (แอปไม่ได้แจ้งหน่วยงานใด ๆ)',
          ),
          (
            'ad-family',
            'แจ้งญาติและผู้เกี่ยวข้อง',
            'ดูรายชื่อผู้ติดต่อที่ผู้ป่วยเลือกไว้',
          ),
          (
            'ad-funeral',
            'ติดต่อผู้จัดงานศพ',
            'ขอใบเสนอราคาจากผู้จัดงานที่สนใจ (DEMO)',
          ),
          (
            'ad-policy',
            'ตรวจสอบรายชื่อผู้ติดต่อของกรมธรรม์',
            'ดูเฉพาะข้อมูลประกันที่ได้รับสิทธิ์',
          ),
          (
            'ad-claim',
            'รายการเอกสารเคลมประกัน',
            'รวบรวมเอกสาร แล้วติดต่อบริษัทประกันโดยตรง (นอกแอป)',
          ),
          (
            'ad-legal',
            'ปรึกษาที่ปรึกษากฎหมาย / จัดการมรดก',
            'แอปไม่ได้ให้คำแนะนำทางกฎหมาย',
          ),
        ]
        .map(
          (t) => FamilyTask(
            id: '${t.$1}-$patientId',
            patientId: patientId,
            title: t.$2,
            description: t.$3,
            category: 'after_death',
            isComplete: false,
          ),
        )
        .toList();

MockState seedState(DateTime now) {
  DateTime d(int days, [int hour = 9]) =>
      DateTime(now.year, now.month, now.day, hour).add(Duration(days: days));

  final patients = {
    DemoIds.patient: PatientSummary(
      id: DemoIds.patient,
      displayName: 'คุณสมศรี ใจดี (DEMO)',
      age: 62,
      afterDeathNomineeId: DemoIds.caregiver,
    ),
  };

  final grants = {
    DemoIds.patient: [
      AccessGrant(
        contactId: DemoIds.caregiver,
        contactName: 'คุณวิทยา ใจดี (DEMO)',
        relation: 'บุตรชาย',
        phone: '081-947-2603 (DEMO)',
        hasAppAccount: true,
        scopes: const {},
        status: 'not_shared',
        updatedAt: d(-30),
      ),
      AccessGrant(
        contactId: DemoIds.sister,
        contactName: 'คุณมาลี ใจดี (DEMO)',
        relation: 'น้องสาว',
        phone: '089-312-7740 (DEMO)',
        scopes: const {},
        status: 'not_shared',
        updatedAt: d(-30),
      ),
    ],
  };

  final wishVersions = {
    DemoIds.patient: [
      Wish(
        id: 'wish-001',
        patientId: DemoIds.patient,
        rawAnswers: const {
          'matters_most':
              'ได้อยู่บ้าน ได้เห็นหลานไปโรงเรียน กินข้าวเย็นกับครอบครัว',
          'comfort_beliefs': 'อยากให้พระมาเยี่ยมบ้าง ไม่อยากเจ็บปวดมาก',
        },
        summary: '',
        summarySource: 'template',
        version: 1,
        status: 'draft',
        updatedAt: d(-14),
      ),
    ],
  };

  final livingWills = {
    DemoIds.patient: LivingWill(
      patientId: DemoIds.patient,
      status: LivingWillStatus.draft,
      updatedAt: d(-14),
    ),
  };

  final funerals = {
    DemoIds.patient: FuneralPreference(
      patientId: DemoIds.patient,
      ceremonyType: 'พิธีทางพุทธศาสนา สวดอภิธรรม 3 คืน',
      disposition: 'cremation',
      religion: 'พุทธ',
      venue: 'วัดใกล้บ้าน เขตบางกอกน้อย (DEMO)',
      budgetRange: '100,000–200,000 บาท',
      status: 'draft',
      updatedAt: d(-14),
    ),
  };

  final documents = [
    DocumentRecord(
      id: 'doc-001',
      patientId: DemoIds.patient,
      type: DocumentType.insurance,
      title: 'สำเนากรมธรรม์ประกันชีวิต (DEMO)',
      reference: 'mock://documents/insurance-policy-demo',
      fileStatus: 'mock_attachment',
      updatedAt: d(-40),
    ),
    DocumentRecord(
      id: 'doc-002',
      patientId: DemoIds.patient,
      type: DocumentType.identityChecklist,
      title: 'รายการเอกสารประจำตัวที่ครอบครัวต้องใช้ (DEMO)',
      note: 'บัตรประชาชน ทะเบียนบ้าน — เก็บไว้ในลิ้นชักห้องนอน (ข้อมูลสมมติ)',
      updatedAt: d(-40),
    ),
  ];

  final insurance = [
    const InsuranceRecord(
      id: 'ins-001',
      patientId: DemoIds.patient,
      provider: 'บริษัท ตัวอย่างประกันชีวิต จำกัด (DEMO)',
      policyNickname: 'ประกันชีวิตหลัก',
      policyNumber: 'DEMO-POL-12345',
      beneficiary: 'คุณวิทยา ใจดี (DEMO)',
      contact: 'ตัวแทน: คุณสมชาย (DEMO) 02-418-6239',
    ),
  ];

  const organizers = [
    FuneralOrganizer(
      id: DemoIds.organizer,
      name: 'สงบสุข ฌาปนกิจ (DEMO)',
      area: 'กรุงเทพฯ ฝั่งธนบุรี',
      services: 'จัดพิธีทางพุทธ สวดอภิธรรม ฌาปนกิจ ดอกไม้',
    ),
    FuneralOrganizer(
      id: DemoIds.organizer2,
      name: 'ศานติ อนุสรณ์ (DEMO)',
      area: 'นนทบุรี / กรุงเทพฯ',
      services: 'พิธีหลายศาสนา ประสานวัด/โบสถ์/มัสยิด',
    ),
  ];

  return MockState(
    patients: patients,
    grants: grants.map((k, v) => MapEntry(k, [...v])),
    wishVersions: wishVersions,
    livingWills: livingWills,
    funerals: funerals,
    documents: documents,
    insurance: insurance,
    preparation: {},
    tasks: [],
    organizers: [...organizers],
    requests: [],
    counter: 1000,
  );
}
