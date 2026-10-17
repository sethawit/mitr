import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/account.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/vault.dart';
import 'mock_state.dart';

/// Stable IDs reused by every repository.
class DemoIds {
  const DemoIds._();
  static const patient = 'pt-001';
  static const patientAccount = 'acc-001';
  static const familyAccount = 'acc-002';
  static const son = 'fm-001';
  static const sister = 'fm-002';
}

/// Sign-in details shown on the sign-in screen so testers can try both sides.
class DemoLogins {
  const DemoLogins._();
  static const patientEmail = 'somsri@demo.mitr';
  static const familyEmail = 'witaya@demo.mitr';
  static const password = 'demo1234';

  /// A pending invitation a tester can use to sign up as family.
  static const inviteCode = 'MITR-4QX9';
}

/// Contact details of the team that arranges funerals, wills and belongings.
/// Fictional.
const teamPhone = '02-114-7728 (DEMO)';
const teamLine = '@mitr.demo';

/// DEMO store only: salted SHA-256 so typed passwords never sit in
/// shared_preferences as plain text. Not production password hashing.
String demoHash(String email, String secret) => sha256
    .convert(utf8.encode('mitr-demo:${email.trim().toLowerCase()}:$secret'))
    .toString();

String normalizeAnswer(String a) => a.trim().toLowerCase();

const seedAreas = [
  ServiceArea(
    id: 'bangkok_noi',
    name: 'บางกอกน้อย กรุงเทพฯ',
    lat: 13.7590,
    lng: 100.4855,
  ),
  ServiceArea(
    id: 'bang_phlat',
    name: 'บางพลัด กรุงเทพฯ',
    lat: 13.7935,
    lng: 100.5050,
  ),
  ServiceArea(
    id: 'pathum_wan',
    name: 'ปทุมวัน กรุงเทพฯ',
    lat: 13.7445,
    lng: 100.5300,
  ),
  ServiceArea(
    id: 'chatuchak',
    name: 'จตุจักร กรุงเทพฯ',
    lat: 13.8285,
    lng: 100.5600,
  ),
  ServiceArea(
    id: 'bang_kapi',
    name: 'บางกะปิ กรุงเทพฯ',
    lat: 13.7655,
    lng: 100.6470,
  ),
  ServiceArea(
    id: 'nonthaburi',
    name: 'เมืองนนทบุรี',
    lat: 13.8620,
    lng: 100.5140,
  ),
  ServiceArea(
    id: 'chiang_mai',
    name: 'เมืองเชียงใหม่',
    lat: 18.7900,
    lng: 98.9850,
  ),
];

const seedVendors = [
  Vendor(
    id: 'tp-01',
    kind: VendorKind.temple,
    name: 'วัดศานติธรรม (DEMO)',
    area: 'บางกอกน้อย',
    price: 18500,
    lat: 13.7620,
    lng: 100.4800,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
  ),
  Vendor(
    id: 'tp-02',
    kind: VendorKind.temple,
    name: 'วัดร่มโพธิ์ทอง (DEMO)',
    area: 'บางพลัด',
    price: 15900,
    lat: 13.7980,
    lng: 100.4990,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
  ),
  Vendor(
    id: 'tp-03',
    kind: VendorKind.temple,
    name: 'วัดสุขาวดีราม (DEMO)',
    area: 'จตุจักร',
    price: 22400,
    lat: 13.8250,
    lng: 100.5650,
    detail: 'ศาลาใหญ่ 5 คืน พร้อมเมรุ',
  ),
  Vendor(
    id: 'tp-04',
    kind: VendorKind.temple,
    name: 'วัดแสงธรรมนนท์ (DEMO)',
    area: 'นนทบุรี',
    price: 13800,
    lat: 13.8680,
    lng: 100.5200,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
  ),
  Vendor(
    id: 'tp-05',
    kind: VendorKind.temple,
    name: 'โบสถ์พระหฤทัยศานติ (DEMO)',
    area: 'ปทุมวัน',
    price: 14200,
    lat: 13.7420,
    lng: 100.5280,
    detail: 'พิธีมิสซาและสุสาน',
  ),
  Vendor(
    id: 'tp-06',
    kind: VendorKind.temple,
    name: 'มัสยิดอัลอิห์ซาน (DEMO)',
    area: 'บางกะปิ',
    price: 8600,
    lat: 13.7600,
    lng: 100.6550,
    detail: 'อาบน้ำศพ ละหมาด และกุโบร์',
  ),
  Vendor(
    id: 'cf-01',
    kind: VendorKind.coffin,
    name: 'สงบสุข โลงศพและบริการรับศพ (DEMO)',
    area: 'บางกอกน้อย',
    price: 12900,
    lat: 13.7570,
    lng: 100.4900,
    detail: 'โลงลายไทย รถรับศพ 24 ชม. และแต่งศพ',
    phone: '02-418-5530 (DEMO)',
  ),
  Vendor(
    id: 'cf-02',
    kind: VendorKind.coffin,
    name: 'ศานติ อนุสรณ์ (DEMO)',
    area: 'นนทบุรี',
    price: 9800,
    lat: 13.8600,
    lng: 100.5100,
    detail: 'โลงไม้อัดเรียบ รถรับศพ และแต่งศพ',
    phone: '02-526-1847 (DEMO)',
  ),
  Vendor(
    id: 'cf-03',
    kind: VendorKind.coffin,
    name: 'บ้านโลงไม้สัก (DEMO)',
    area: 'บางกะปิ',
    price: 16500,
    lat: 13.7700,
    lng: 100.6400,
    detail: 'โลงไม้สักแกะสลัก รถรับศพ และแต่งศพ',
    phone: '02-377-0914 (DEMO)',
  ),
  Vendor(
    id: 'fl-01',
    kind: VendorKind.flower,
    name: 'มาลัยขาว ดอกไม้ (DEMO)',
    area: 'บางกอกน้อย',
    price: 6400,
    lat: 13.7600,
    lng: 100.4870,
    detail: 'ดอกไม้หน้าศพ และพวงหรีด 5 พวง',
  ),
  Vendor(
    id: 'fl-02',
    kind: VendorKind.flower,
    name: 'บุปผาชาติ ฟลอรีส (DEMO)',
    area: 'ปทุมวัน',
    price: 7900,
    lat: 13.7460,
    lng: 100.5340,
    detail: 'ดอกไม้สดโทนขาว และพวงหรีด 8 พวง',
  ),
  Vendor(
    id: 'fl-03',
    kind: VendorKind.flower,
    name: 'ดอกไม้นนท์ (DEMO)',
    area: 'นนทบุรี',
    price: 4800,
    lat: 13.8650,
    lng: 100.5180,
    detail: 'ดอกไม้หน้าศพ และพวงหรีด 3 พวง',
  ),
  Vendor(
    id: 'fd-01',
    kind: VendorKind.food,
    name: 'ครัวป้าแจ่ม (DEMO)',
    area: 'บางกอกน้อย',
    price: 9600,
    lat: 13.7640,
    lng: 100.4780,
    detail: 'ข้าวกล่องและของว่าง 3 คืน ประมาณ 150 ท่าน',
  ),
  Vendor(
    id: 'fd-02',
    kind: VendorKind.food,
    name: 'เรือนข้าวหอม จัดเลี้ยง (DEMO)',
    area: 'บางพลัด',
    price: 12300,
    lat: 13.7930,
    lng: 100.5100,
    detail: 'บุฟเฟต์อาหารไทย 3 คืน ประมาณ 150 ท่าน',
  ),
  Vendor(
    id: 'fd-03',
    kind: VendorKind.food,
    name: 'ฮาลาลคิทเช่น (DEMO)',
    area: 'บางกะปิ',
    price: 10800,
    lat: 13.7680,
    lng: 100.6450,
    detail: 'อาหารฮาลาล 3 คืน ประมาณ 150 ท่าน',
  ),
];

/// The demo patient's onboarding answers; the plan is rebuilt from these.
const seedPlanAnswers = [
  PrepAnswer(questionId: 'readiness', optionIds: ['thought']),
  PrepAnswer(
    questionId: 'topics',
    optionIds: ['living_will', 'loved_one', 'assets', 'funeral', 'message'],
  ),
  PrepAnswer(questionId: 'lw_status', optionIds: ['not_made']),
  PrepAnswer(questionId: 'religion', optionIds: ['buddhist']),
  PrepAnswer(questionId: 'loved_one', optionIds: ['child']),
  PrepAnswer(questionId: 'assets_kind', optionIds: ['property', 'bank']),
  PrepAnswer(questionId: 'message_to', text: 'หลาน ๆ'),
];

MockState seedState(DateTime now) {
  DateTime d(int days) => now.add(Duration(days: days));
  MockAccount account(
    Account a,
    String answer, [
    SecurityQuestion q = SecurityQuestion.careMost,
  ]) => MockAccount(
    account: a,
    passwordHash: demoHash(a.email, DemoLogins.password),
    question: q,
    answerHash: demoHash(a.email, normalizeAnswer(answer)),
  );

  return MockState(
    accounts: [
      account(
        const Account(
          id: DemoIds.patientAccount,
          email: DemoLogins.patientEmail,
          name: 'คุณสมศรี ใจดี (DEMO)',
          role: AccountRole.patient,
          patientId: DemoIds.patient,
        ),
        'น้ำใส',
      ),
      account(
        const Account(
          id: DemoIds.familyAccount,
          email: DemoLogins.familyEmail,
          name: 'คุณวิทยา ใจดี (DEMO)',
          role: AccountRole.family,
          patientId: DemoIds.patient,
          patientName: 'คุณสมศรี ใจดี (DEMO)',
        ),
        'แม่',
      ),
    ],
    members: [
      FamilyMember(
        id: DemoIds.son,
        patientId: DemoIds.patient,
        name: 'คุณวิทยา ใจดี (DEMO)',
        relation: 'บุตรชาย',
        code: 'MITR-K7P2',
        joined: true,
        createdAt: d(-40),
      ),
      FamilyMember(
        id: DemoIds.sister,
        patientId: DemoIds.patient,
        name: 'คุณมาลี ใจดี (DEMO)',
        relation: 'น้องสาว',
        code: DemoLogins.inviteCode,
        joined: false,
        createdAt: d(-3),
      ),
    ],
    plans: {
      DemoIds.patient: CarePlan(
        items: const [],
        answers: seedPlanAnswers,
        createdAt: d(-45),
        done: const {'family'},
      ),
    },
    orders: {
      DemoIds.patient: const FuneralOrder(
        patientId: DemoIds.patient,
        areaId: 'bangkok_noi',
        picks: {VendorKind.temple: 'tp-01', VendorKind.coffin: 'cf-01'},
      ),
    },
    areas: [...seedAreas],
    vendors: [...seedVendors],
    files: {
      DemoIds.patient: [
        VaultFile(
          id: 'file-001',
          name: 'สำเนาทะเบียนบ้าน (DEMO).pdf',
          sizeBytes: 245760,
          uploadedAt: d(-20),
        ),
      ],
    },
    messages: {
      DemoIds.patient: [
        LastMessage(
          id: 'msg-001',
          recipients: 'หลาน ๆ',
          body: 'ยายภูมิใจในตัวหลานทุกคน ขอให้ดูแลกันและกันนะ (DEMO)',
          updatedAt: d(-10),
        ),
      ],
    },
    requests: [],
    payments: {},
    counter: 1000,
  );
}
