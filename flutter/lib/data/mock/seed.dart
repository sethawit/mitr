import '../models/care.dart';
import '../models/people.dart';
import '../models/wishes.dart';
import 'mock_state.dart';

/// Stable IDs reused by every repository (CLAUDE.md section 8).
class DemoIds {
  const DemoIds._();
  static const patient = 'pt-001';
  static const patient2 = 'pt-002';
  static const patient3 = 'pt-003';
  static const caregiver = 'cg-001';
  static const sister = 'cg-002';
  static const careTeam = 'care-team';
  static const nurse = 'rn-001';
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
    subtitle: 'ผู้ป่วยมะเร็งลำไส้ใหญ่ อายุ 62 ปี — ข้อมูลสมมติ',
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
    id: DemoIds.nurse,
    name: 'พยาบาลกานดา (DEMO)',
    role: UserRole.clinician,
    contactId: DemoIds.careTeam,
    subtitle: 'พยาบาลหน่วยมะเร็งวิทยา — ข้อมูลสมมติ',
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
      demoHn: 'DEMO-0001',
      age: 62,
      diagnosis: 'มะเร็งลำไส้ใหญ่ (DEMO)',
      stage: 'ระยะที่ 4',
      treatmentType: 'chemotherapy',
      regimen: 'FOLFOX (DEMO) รอบที่ 4 จาก 12',
      nextVisitAt: d(3, 10),
      afterDeathNomineeId: DemoIds.caregiver,
    ),
    DemoIds.patient2: PatientSummary(
      id: DemoIds.patient2,
      displayName: 'คุณประเสริฐ สุขสงบ (DEMO)',
      demoHn: 'DEMO-0002',
      age: 70,
      diagnosis: 'มะเร็งปอด (DEMO)',
      stage: 'ระยะที่ 3',
      treatmentType: 'targeted',
      regimen: 'ยามุ่งเป้าชนิดรับประทาน (DEMO)',
      nextVisitAt: d(7, 13),
    ),
    DemoIds.patient3: PatientSummary(
      id: DemoIds.patient3,
      displayName: 'คุณอรุณี แสงทอง (DEMO)',
      demoHn: 'DEMO-0003',
      age: 54,
      diagnosis: 'มะเร็งเต้านม (DEMO)',
      stage: 'ไม่ระบุ',
      treatmentType: 'radiotherapy',
      regimen: 'รังสีรักษา 15 ครั้ง (DEMO)',
      nextVisitAt: d(1, 9),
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
        scopes: {ShareScope.symptoms, ShareScope.treatment},
        status: 'shared',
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
      AccessGrant(
        contactId: DemoIds.careTeam,
        contactName: 'ทีมรักษามะเร็ง (DEMO)',
        relation: 'ทีมแพทย์/พยาบาล',
        hasAppAccount: true,
        isCareTeam: true,
        scopes: const {},
        status: 'not_shared',
        updatedAt: d(-30),
      ),
    ],
    DemoIds.patient2: const [],
    DemoIds.patient3: const [],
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

  SymptomReport sr(
    String id,
    int day,
    SymptomType s,
    String text, {
    String sev = 'mild',
    String trend = 'same',
    String role = 'patient',
    double? temp,
  }) => SymptomReport(
    id: id,
    patientId: DemoIds.patient,
    reporterId: role == 'patient' ? DemoIds.patient : DemoIds.caregiver,
    reporterName: role == 'patient'
        ? 'คุณสมศรี ใจดี (DEMO)'
        : 'คุณวิทยา ใจดี (DEMO)',
    reporterRole: role == 'patient' ? UserRole.patient : UserRole.caregiver,
    reporterSource: role == 'patient'
        ? 'patient_self_report'
        : 'caregiver_observed',
    symptom: s,
    freeText: text,
    occurredAt: d(day, 8),
    submittedAt: d(day, 10),
    severity: sev,
    trend: trend,
    temperatureC: temp,
  );

  final symptoms = [
    sr(
      'sym-001',
      -60,
      SymptomType.fatigue,
      'เหนื่อยง่ายหลังให้ยา นอนกลางวันบ่อย',
    ),
    sr(
      'sym-002',
      -54,
      SymptomType.nausea,
      'คลื่นไส้ 2 วันหลังให้ยา กินยาแก้คลื่นไส้แล้วดีขึ้น',
      sev: 'moderate',
      trend: 'better',
    ),
    sr(
      'sym-003',
      -40,
      SymptomType.nausea,
      'คลื่นไส้ อาเจียน 1 ครั้ง',
      sev: 'moderate',
    ),
    sr(
      'sym-004',
      -26,
      SymptomType.other,
      'ปลายนิ้วชา โดยเฉพาะตอนจับของเย็น',
      trend: 'worse',
    ),
    sr(
      'sym-005',
      -12,
      SymptomType.pain,
      'ปวดท้องด้านขวา ระดับ 4/10 กินยาแก้ปวดแล้วพอทนได้',
      sev: 'moderate',
    ),
    sr(
      'sym-006',
      -3,
      SymptomType.fatigue,
      'แม่เดินในบ้านน้อยลง กินข้าวได้ครึ่งจาน',
      sev: 'moderate',
      trend: 'worse',
      role: 'caregiver',
    ),
  ];

  final checkIns = [
    CheckIn(
      id: 'ci-001',
      patientId: DemoIds.patient,
      status: 'comfortable',
      reportedBy: DemoIds.patient,
      reporterRole: UserRole.patient,
      recordedAt: d(-2, 8),
    ),
    CheckIn(
      id: 'ci-002',
      patientId: DemoIds.patient,
      status: 'some_symptoms',
      reportedBy: DemoIds.patient,
      reporterRole: UserRole.patient,
      note: 'อ่อนเพลียเล็กน้อย',
      recordedAt: d(-1, 8),
    ),
    CheckIn(
      id: 'ci-003',
      patientId: DemoIds.patient2,
      status: 'comfortable',
      reportedBy: DemoIds.patient2,
      reporterRole: UserRole.patient,
      recordedAt: d(-1, 9),
    ),
  ];

  TreatmentEvent te(
    String id,
    String type,
    String title, {
    int? cycle,
    int? planned,
    int? given,
    String status = 'administered',
    String source = 'mock_fhir',
    String? dose,
    String? details,
    String patientId = DemoIds.patient,
  }) => TreatmentEvent(
    id: id,
    patientId: patientId,
    type: type,
    title: title,
    cycle: cycle,
    plannedAt: planned == null ? null : d(planned),
    administeredAt: given == null ? null : d(given),
    status: status,
    source: source,
    dose: dose,
    details: details,
  );

  final treatment = [
    te(
      'tx-rt-1',
      'radiotherapy',
      'รังสีรักษาบริเวณอุ้งเชิงกราน (ประวัติ)',
      planned: -170,
      given: -170,
      status: 'completed',
      details: 'ครบ 25 ครั้ง (ข้อมูลสมมติ)',
    ),
    te(
      'tx-tg-1',
      'targeted',
      'Bevacizumab (DEMO) — หยุดใช้แล้ว',
      planned: -120,
      given: -120,
      status: 'completed',
      details: 'หยุดยาตามการพิจารณาของแพทย์ (ประวัติ, DEMO)',
    ),
    te(
      'tx-c1',
      'chemotherapy',
      'FOLFOX รอบที่ 1',
      cycle: 1,
      planned: -56,
      given: -56,
      dose: 'ตามแผนการรักษา (ไม่แสดงการคำนวณขนาดยา)',
    ),
    te(
      'tx-c2',
      'chemotherapy',
      'FOLFOX รอบที่ 2',
      cycle: 2,
      planned: -42,
      given: -42,
    ),
    te(
      'tx-delay3',
      'delay',
      'เลื่อนรอบที่ 3 ออกไป 3 วัน',
      cycle: 3,
      planned: -28,
      status: 'delayed',
      details: 'ANC ต่ำ — เลื่อนตามคำสั่งแพทย์ (ประวัติ, DEMO)',
    ),
    te(
      'tx-c3',
      'chemotherapy',
      'FOLFOX รอบที่ 3',
      cycle: 3,
      planned: -28,
      given: -25,
    ),
    te(
      'tx-dose4',
      'dose_change',
      'ปรับลดขนาด oxaliplatin (ประวัติ)',
      cycle: 4,
      planned: -11,
      given: -11,
      status: 'noted',
      source: 'clinician_confirmed',
      details:
          'แพทย์ปรับลดเนื่องจากอาการชาปลายนิ้ว (ประวัติ, DEMO) — แอปไม่คำนวณหรืออนุมัติขนาดยา',
    ),
    te(
      'tx-c4',
      'chemotherapy',
      'FOLFOX รอบที่ 4',
      cycle: 4,
      planned: -11,
      given: -11,
    ),
    te(
      'tx-sup1',
      'supportive_med',
      'Ondansetron (DEMO) ยาแก้คลื่นไส้',
      planned: -11,
      given: -11,
      details: 'รับประทานเมื่อมีอาการ',
    ),
    te(
      'tx-adr1',
      'adr',
      'สงสัย: อาการชาปลายประสาท (Suspected neuropathy)',
      cycle: 3,
      planned: -26,
      status: 'noted',
      source: 'patient_reported',
      details: 'ผู้ป่วยรายงาน — ยังไม่ใช่การยืนยัน ADR โดยแพทย์',
    ),
    te(
      'tx-adr2',
      'adr',
      'แพทย์ประเมิน: เม็ดเลือดขาวต่ำระดับ 2 (DEMO)',
      cycle: 3,
      planned: -28,
      status: 'noted',
      source: 'clinician_confirmed',
    ),
    te(
      'tx-c5',
      'chemotherapy',
      'FOLFOX รอบที่ 5',
      cycle: 5,
      planned: 3,
      status: 'planned',
    ),
    te(
      'tx-visit1',
      'visit',
      'นัดตรวจติดตาม OPD มะเร็ง',
      planned: 3,
      status: 'planned',
    ),
    te(
      'tx-p2-1',
      'targeted',
      'ยามุ่งเป้า (DEMO) เดือนที่ 3',
      planned: -20,
      given: -20,
      patientId: DemoIds.patient2,
    ),
    te(
      'tx-p3-1',
      'radiotherapy',
      'รังสีรักษาครั้งที่ 10/15',
      planned: -1,
      given: -1,
      patientId: DemoIds.patient3,
    ),
  ];

  LabResult lab(
    String id,
    int day,
    String name,
    double v,
    String unit,
    String range, [
    String? flag,
  ]) => LabResult(
    id: id,
    patientId: DemoIds.patient,
    name: name,
    value: v,
    unit: unit,
    measuredAt: d(day, 7),
    referenceRange: range,
    flag: flag,
  );

  final labs = [
    lab('lab-1', -57, 'ANC', 2.4, '×10³/µL', '1.5–8.0'),
    lab('lab-2', -43, 'ANC', 1.8, '×10³/µL', '1.5–8.0'),
    lab('lab-3', -29, 'ANC', 1.1, '×10³/µL', '1.5–8.0', 'low'),
    lab('lab-4', -26, 'ANC', 1.7, '×10³/µL', '1.5–8.0'),
    lab('lab-5', -12, 'ANC', 1.9, '×10³/µL', '1.5–8.0'),
    lab('lab-6', -12, 'Hemoglobin', 10.8, 'g/dL', '12–16', 'low'),
    lab('lab-7', -12, 'Platelets', 180, '×10³/µL', '150–400'),
  ];

  final alerts = [
    Alert(
      id: 'al-001',
      patientId: DemoIds.patient2,
      ruleId: 'checkin_need_help',
      severity: 'medium',
      status: 'new',
      message: 'ผู้ป่วยเช็กอิน "ต้องการความช่วยเหลือ" (DEMO)',
      createdAt: d(-1, 15),
    ),
  ];

  final tasks = [
    for (final t in [
      ('dc-water', 'ช่วยให้ดื่มน้ำอย่างน้อย 8 แก้ว'),
      ('dc-temp', 'วัดอุณหภูมิเช้า-เย็น และจดบันทึก'),
      ('dc-mouth', 'ตรวจช่องปาก และบ้วนปากหลังอาหาร'),
      ('dc-meds', 'จัดยาตามเวลาที่แพทย์สั่ง'),
      ('dc-walk', 'ชวนเดินเบา ๆ ในบ้าน 10 นาที'),
    ])
      FamilyTask(
        id: t.$1,
        patientId: DemoIds.patient,
        title: t.$2,
        category: 'daily_care',
        isComplete: false,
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
    symptoms: symptoms,
    checkIns: checkIns,
    treatment: treatment,
    labs: labs,
    alerts: alerts,
    notes: [],
    tasks: tasks,
    organizers: [...organizers],
    requests: [],
    counter: 1000,
  );
}
