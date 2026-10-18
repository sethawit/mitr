import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/account.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/therapy.dart';
import '../models/vault.dart';
import 'mock_state.dart';

/// Stable IDs reused by every repository.
class DemoIds {
  const DemoIds._();
  static const patient = 'pt-001';
  static const patientAccount = 'acc-001';

  /// Mali: a single mother with a 9-year-old daughter, for the demo story.
  static const mali = 'pt-002';
  static const maliAccount = 'acc-003';
  static const familyAccount = 'acc-002';
  static const son = 'fm-001';
  static const sister = 'fm-002';
}

/// Sign-in details shown on the sign-in screen so testers can try both sides.
class DemoLogins {
  const DemoLogins._();
  static const patientEmail = 'somsri@demo.mitr';
  static const familyEmail = 'witaya@demo.mitr';
  static const maliEmail = 'mali@demo.mitr';
  static const password = 'demo1234';

  /// A pending invitation a tester can use to sign up as family.
  static const inviteCode = 'MITR-4QX9';
}

/// Contact details of the team that arranges funerals, wills and belongings.
/// Fictional.
const teamPhone = '02-114-7728';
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
    name: 'วัดศานติธรรม',
    area: 'บางกอกน้อย',
    price: 18500,
    lat: 13.7620,
    lng: 100.4800,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
    tags: {'buddhist'},
  ),
  Vendor(
    id: 'tp-02',
    kind: VendorKind.temple,
    name: 'วัดร่มโพธิ์ทอง',
    area: 'บางพลัด',
    price: 15900,
    lat: 13.7980,
    lng: 100.4990,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
    tags: {'buddhist'},
  ),
  Vendor(
    id: 'tp-03',
    kind: VendorKind.temple,
    name: 'วัดสุขาวดีราม',
    area: 'จตุจักร',
    price: 22400,
    lat: 13.8250,
    lng: 100.5650,
    detail: 'ศาลาใหญ่ 5 คืน พร้อมเมรุ',
    tags: {'buddhist', 'premium'},
  ),
  Vendor(
    id: 'tp-04',
    kind: VendorKind.temple,
    name: 'วัดแสงธรรมนนท์',
    area: 'นนทบุรี',
    price: 13800,
    lat: 13.8680,
    lng: 100.5200,
    detail: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
    tags: {'buddhist', 'budget'},
  ),
  Vendor(
    id: 'tp-05',
    kind: VendorKind.temple,
    name: 'โบสถ์พระหฤทัยศานติ',
    area: 'ปทุมวัน',
    price: 14200,
    lat: 13.7420,
    lng: 100.5280,
    detail: 'พิธีมิสซาและสุสาน',
    tags: {'christian'},
  ),
  Vendor(
    id: 'tp-06',
    kind: VendorKind.temple,
    name: 'มัสยิดอัลอิห์ซาน',
    area: 'บางกะปิ',
    price: 8600,
    lat: 13.7600,
    lng: 100.6550,
    detail: 'อาบน้ำศพ ละหมาด และกุโบร์',
    tags: {'muslim', 'budget'},
  ),
  Vendor(
    id: 'cf-01',
    kind: VendorKind.coffin,
    name: 'สงบสุข โลงศพและบริการรับศพ',
    area: 'บางกอกน้อย',
    price: 12900,
    lat: 13.7570,
    lng: 100.4900,
    detail: 'โลงลายไทย รถรับศพ 24 ชม. และแต่งศพ',
    phone: '02-418-5530',
    tags: {'carved'},
  ),
  Vendor(
    id: 'cf-02',
    kind: VendorKind.coffin,
    name: 'ศานติ อนุสรณ์',
    area: 'นนทบุรี',
    price: 9800,
    lat: 13.8600,
    lng: 100.5100,
    detail: 'โลงไม้อัดเรียบ รถรับศพ และแต่งศพ',
    phone: '02-526-1847',
    tags: {'simple', 'budget'},
  ),
  Vendor(
    id: 'cf-03',
    kind: VendorKind.coffin,
    name: 'บ้านโลงไม้สัก',
    area: 'บางกะปิ',
    price: 16500,
    lat: 13.7700,
    lng: 100.6400,
    detail: 'โลงไม้สักแกะสลัก รถรับศพ และแต่งศพ',
    phone: '02-377-0914',
    tags: {'carved', 'premium'},
  ),
  Vendor(
    id: 'fl-01',
    kind: VendorKind.flower,
    name: 'มาลัยขาว ดอกไม้',
    area: 'บางกอกน้อย',
    price: 6400,
    lat: 13.7600,
    lng: 100.4870,
    detail: 'ดอกไม้หน้าศพ และพวงหรีด 5 พวง',
    tags: {'white'},
  ),
  Vendor(
    id: 'fl-02',
    kind: VendorKind.flower,
    name: 'บุปผาชาติ ฟลอรีส',
    area: 'ปทุมวัน',
    price: 7900,
    lat: 13.7460,
    lng: 100.5340,
    detail: 'ดอกไม้สดโทนขาว และพวงหรีด 8 พวง',
    tags: {'white', 'premium'},
  ),
  Vendor(
    id: 'fl-03',
    kind: VendorKind.flower,
    name: 'ดอกไม้นนท์',
    area: 'นนทบุรี',
    price: 4800,
    lat: 13.8650,
    lng: 100.5180,
    detail: 'ดอกไม้หน้าศพ และพวงหรีด 3 พวง',
    tags: {'colourful', 'budget'},
  ),
  Vendor(
    id: 'fd-01',
    kind: VendorKind.food,
    name: 'ครัวป้าแจ่ม',
    area: 'บางกอกน้อย',
    price: 9600,
    lat: 13.7640,
    lng: 100.4780,
    detail: 'ข้าวกล่องและของว่าง 3 คืน ประมาณ 150 ท่าน',
    tags: {'thai', 'budget'},
  ),
  Vendor(
    id: 'fd-02',
    kind: VendorKind.food,
    name: 'เรือนข้าวหอม จัดเลี้ยง',
    area: 'บางพลัด',
    price: 12300,
    lat: 13.7930,
    lng: 100.5100,
    detail: 'บุฟเฟต์อาหารไทย 3 คืน ประมาณ 150 ท่าน',
    tags: {'thai', 'premium'},
  ),
  Vendor(
    id: 'fd-03',
    kind: VendorKind.food,
    name: 'ฮาลาลคิทเช่น',
    area: 'บางกะปิ',
    price: 10800,
    lat: 13.7680,
    lng: 100.6450,
    detail: 'อาหารฮาลาล 3 คืน ประมาณ 150 ท่าน',
    tags: {'halal'},
  ),
  Vendor(
    id: 'fd-04',
    kind: VendorKind.food,
    name: 'ครัวเจใจบุญ',
    area: 'บางพลัด',
    price: 8400,
    lat: 13.7900,
    lng: 100.5020,
    detail: 'อาหารเจและมังสวิรัติ 3 คืน ประมาณ 150 ท่าน',
    tags: {'vegetarian', 'budget'},
  ),
];

const seedHospitals = [
  Hospital(
    id: 'siriraj',
    name: 'โรงพยาบาลศิริราช',
    lat: 13.7590,
    lng: 100.4855,
  ),
  Hospital(
    id: 'ramathibodi',
    name: 'โรงพยาบาลรามาธิบดี',
    lat: 13.7655,
    lng: 100.5262,
  ),
  Hospital(
    id: 'chulalongkorn',
    name: 'โรงพยาบาลจุฬาลงกรณ์',
    lat: 13.7330,
    lng: 100.5363,
  ),
  Hospital(
    id: 'rajavithi',
    name: 'โรงพยาบาลราชวิถี',
    lat: 13.7651,
    lng: 100.5374,
  ),
];

/// Fictional licensed therapists; licence numbers are made up.
const seedTherapists = [
  Therapist(
    id: 'th-01',
    name: 'คุณณิชา วัฒนกุล',
    title: 'นักจิตวิทยาคลินิก',
    licenseNo: 'จต. 0418',
    specialties: {TherapySpecialty.child, TherapySpecialty.grief},
    languages: {'th', 'en'},
    clinic: 'คลินิกใจฟู บางกอกน้อย',
    phone: '02-412-6630',
    pricePerSession: 1500,
    lat: 13.7605,
    lng: 100.4830,
    yearsExperience: 9,
    currentWork: 'นักจิตวิทยาคลินิก คลินิกใจฟู บางกอกน้อย',
    bio:
        'ดูแลเด็กที่สูญเสียพ่อแม่หรือคนในครอบครัว ใช้การเล่นและการวาดรูปให้เด็กเล่าความรู้สึกในแบบของเขา',
    education: [
      'วท.ม. จิตวิทยาคลินิก มหาวิทยาลัยมหิดล',
      'วท.บ. จิตวิทยา จุฬาลงกรณ์มหาวิทยาลัย',
    ],
    approaches: [
      'การบำบัดด้วยการเล่น',
      'การดูแลความโศกเศร้าในเด็ก',
      'ศิลปะบำบัด',
    ],
    availability: 'จ. พ. ส. 10:00–18:00',
    rating: 4.9,
    reviewCount: 128,
    sessionsDone: 1460,
    reviews: [
      TherapistReview(
        author: 'แม่ของน้องภูมิ',
        rating: 5,
        text: 'ลูกกล้าพูดถึงพ่ออีกครั้งหลังพบคุณณิชาสามครั้ง',
      ),
      TherapistReview(
        author: 'ป้าของน้องใบเตย',
        rating: 5,
        text: 'ใจเย็นมาก เด็กอยากมาทุกสัปดาห์',
      ),
    ],
  ),
  Therapist(
    id: 'th-02',
    name: 'คุณภาคิน ศรีสุข',
    title: 'นักจิตวิทยาเด็กและวัยรุ่น',
    licenseNo: 'จต. 0732',
    specialties: {
      TherapySpecialty.child,
      TherapySpecialty.teen,
      TherapySpecialty.family,
    },
    languages: {'th'},
    clinic: 'ศูนย์ครอบครัวอุ่นใจ ราชเทวี',
    phone: '02-354-1187',
    pricePerSession: 1200,
    lat: 13.7680,
    lng: 100.5290,
    yearsExperience: 6,
    currentWork: 'นักจิตวิทยาเด็กและวัยรุ่น ศูนย์ครอบครัวอุ่นใจ',
    bio:
        'ช่วยทั้งครอบครัวปรับตัวเมื่อมีคนป่วยหนักในบ้าน ทั้งเด็กและผู้ปกครองคนใหม่',
    education: ['ศศ.ม. จิตวิทยาพัฒนาการ มหาวิทยาลัยธรรมศาสตร์'],
    approaches: ['ครอบครัวบำบัด', 'การปรึกษาวัยรุ่น'],
    availability: 'อ. พฤ. 13:00–20:00',
    rating: 4.7,
    reviewCount: 64,
    sessionsDone: 690,
    reviews: [
      TherapistReview(
        author: 'พ่อของน้องแพรว',
        rating: 5,
        text: 'ช่วยให้เราคุยกันในบ้านได้มากขึ้น',
      ),
    ],
  ),
  Therapist(
    id: 'th-03',
    name: 'คุณอรอุมา แก้วใส',
    title: 'นักจิตบำบัดด้วยการเล่น',
    licenseNo: 'จต. 0955',
    specialties: {TherapySpecialty.child, TherapySpecialty.grief},
    languages: {'th', 'en'},
    clinic: 'Little Steps Play Therapy สามย่าน',
    phone: '02-215-4479',
    pricePerSession: 1800,
    lat: 13.7350,
    lng: 100.5330,
    yearsExperience: 12,
    currentWork: 'ผู้ก่อตั้งและนักจิตบำบัด Little Steps Play Therapy',
    bio:
        'เชี่ยวชาญเด็กเล็กที่ยังพูดเรื่องความตายไม่ได้ ใช้ของเล่นและนิทานช่วยให้เข้าใจ',
    education: [
      'MA Play Therapy, University of Roehampton',
      'วท.บ. จิตวิทยา มหาวิทยาลัยเชียงใหม่',
    ],
    approaches: ['การบำบัดด้วยการเล่น', 'นิทานบำบัด'],
    availability: 'จ.–ศ. 09:00–17:00',
    rating: 4.8,
    reviewCount: 203,
    sessionsDone: 2380,
    reviews: [
      TherapistReview(
        author: 'แม่ของน้องข้าวหอม',
        rating: 5,
        text: 'ลูกนอนหลับได้อีกครั้ง',
      ),
    ],
  ),
  Therapist(
    id: 'th-04',
    name: 'คุณธีรภัทร์ มั่นคง',
    title: 'นักจิตวิทยาการปรึกษา',
    licenseNo: 'จต. 1102',
    specialties: {TherapySpecialty.teen, TherapySpecialty.grief},
    languages: {'th'},
    clinic: 'คลินิกฟังใจ อรุณอมรินทร์',
    phone: '02-433-7251',
    pricePerSession: 1300,
    lat: 13.7700,
    lng: 100.4770,
    yearsExperience: 7,
    currentWork: 'นักจิตวิทยาการปรึกษา คลินิกฟังใจ',
    bio:
        'ดูแลวัยรุ่นที่ต้องรับมือกับการสูญเสีย และเรื่องการเรียนที่ได้รับผลกระทบ',
    education: ['ศศ.ม. จิตวิทยาการปรึกษา มหาวิทยาลัยเกษตรศาสตร์'],
    approaches: ['CBT', 'การปรึกษาความโศกเศร้า'],
    availability: 'พ. ศ. 15:00–20:00, ส. 10:00–16:00',
    rating: 4.6,
    reviewCount: 41,
    sessionsDone: 410,
    reviews: [
      TherapistReview(
        author: 'ลุงของน้องต้น',
        rating: 4,
        text: 'น้องเปิดใจคุยมากขึ้น',
      ),
    ],
  ),
  Therapist(
    id: 'th-05',
    name: 'คุณวรรณวิภา ใจเย็น',
    title: 'นักจิตวิทยาผู้สูงอายุ',
    licenseNo: 'จต. 0587',
    specialties: {TherapySpecialty.elderly, TherapySpecialty.grief},
    languages: {'th'},
    clinic: 'บ้านพักใจ พญาไท',
    phone: '02-644-3318',
    pricePerSession: 1000,
    lat: 13.7620,
    lng: 100.5300,
    yearsExperience: 15,
    currentWork: 'นักจิตวิทยาผู้สูงอายุ บ้านพักใจ',
    bio: 'ดูแลผู้สูงอายุที่สูญเสียลูกหรือคู่ชีวิต เยี่ยมบ้านได้ในเขตพญาไท',
    education: ['ปร.ด. จิตวิทยา จุฬาลงกรณ์มหาวิทยาลัย'],
    approaches: ['การปรึกษาความโศกเศร้า', 'การเยี่ยมบ้าน'],
    availability: 'จ.–ส. 09:00–16:00',
    rating: 4.9,
    reviewCount: 176,
    sessionsDone: 3120,
    reviews: [
      TherapistReview(
        author: 'ลูกสาวของคุณยายบุญมา',
        rating: 5,
        text: 'แม่ยิ้มได้อีกครั้ง',
      ),
    ],
  ),
  Therapist(
    id: 'th-06',
    name: 'คุณปิยะนุช สุขสันต์',
    title: 'นักจิตวิทยาครอบครัว',
    licenseNo: 'จต. 0864',
    specialties: {
      TherapySpecialty.elderly,
      TherapySpecialty.adult,
      TherapySpecialty.family,
    },
    languages: {'th', 'en'},
    clinic: 'Family Room ปทุมวัน',
    phone: '02-252-0961',
    pricePerSession: 1400,
    lat: 13.7300,
    lng: 100.5400,
    yearsExperience: 10,
    currentWork: 'นักจิตวิทยาครอบครัว Family Room',
    bio:
        'ช่วยคู่ชีวิตและพ่อแม่ผู้สูงวัยหลังการจากไป ให้คำปรึกษาได้ทั้งไทยและอังกฤษ',
    education: ['MSc Family Therapy, King\'s College London'],
    approaches: ['ครอบครัวบำบัด', 'การปรึกษาคู่'],
    availability: 'อ. พฤ. ส. 10:00–19:00',
    rating: 4.7,
    reviewCount: 88,
    sessionsDone: 1040,
    reviews: [
      TherapistReview(
        author: 'ภรรยาของคุณอนันต์',
        rating: 5,
        text: 'ช่วยให้ผ่านปีแรกมาได้',
      ),
    ],
  ),
  Therapist(
    id: 'th-07',
    name: 'Sarah Lim',
    title: 'Grief counsellor',
    licenseNo: 'จต. 1290',
    specialties: {
      TherapySpecialty.adult,
      TherapySpecialty.grief,
      TherapySpecialty.family,
    },
    languages: {'en'},
    clinic: 'Sukhumvit Counselling Centre',
    phone: '02-662-5704',
    pricePerSession: 2500,
    lat: 13.7380,
    lng: 100.5600,
    yearsExperience: 14,
    currentWork: 'Grief counsellor, Sukhumvit Counselling Centre',
    bio:
        'Supports adults and families through bereavement; sessions in English.',
    education: ['MA Bereavement Studies, University of Nottingham'],
    approaches: ['Grief counselling', 'ACT'],
    availability: 'Mon–Fri 11:00–19:00',
    rating: 4.8,
    reviewCount: 97,
    sessionsDone: 1650,
    reviews: [
      TherapistReview(
        author: 'Daniel R.',
        rating: 5,
        text: 'Kind and practical.',
      ),
    ],
  ),
  Therapist(
    id: 'th-08',
    name: 'คุณกมลชนก พรหมมา',
    title: 'นักจิตวิทยาการปรึกษา',
    licenseNo: 'จต. 1043',
    specialties: {TherapySpecialty.adult, TherapySpecialty.grief},
    languages: {'th'},
    clinic: 'คลินิกใจสบาย บางกอกน้อย',
    phone: '02-418-2276',
    pricePerSession: 1100,
    lat: 13.7560,
    lng: 100.4900,
    yearsExperience: 5,
    currentWork: 'นักจิตวิทยาการปรึกษา คลินิกใจสบาย',
    bio: 'ดูแลผู้ใหญ่ที่เป็นผู้ดูแลหลักของผู้ป่วย ก่อนและหลังการจากไป',
    education: ['ศศ.ม. จิตวิทยาการปรึกษา มหาวิทยาลัยศรีนครินทรวิโรฒ'],
    approaches: ['การดูแลผู้ดูแล', 'การปรึกษาความโศกเศร้า'],
    availability: 'จ. พ. ศ. 17:00–21:00',
    rating: 4.5,
    reviewCount: 23,
    sessionsDone: 260,
    reviews: [
      TherapistReview(
        author: 'ลูกชายของคุณป้าสมใจ',
        rating: 4,
        text: 'ฟังเราจริง ๆ',
      ),
    ],
  ),
  Therapist(
    id: 'th-09',
    name: 'คุณศุภชัย ทองดี',
    title: 'นักจิตวิทยาเด็ก',
    licenseNo: 'จต. 0699',
    specialties: {TherapySpecialty.child, TherapySpecialty.grief},
    languages: {'th'},
    clinic: 'ศูนย์เด็กยิ้ม นนทบุรี',
    phone: '02-526-8845',
    pricePerSession: 900,
    lat: 13.8600,
    lng: 100.5150,
    yearsExperience: 8,
    currentWork: 'นักจิตวิทยาเด็ก ศูนย์เด็กยิ้ม',
    bio: 'ดูแลเด็กในนนทบุรี ราคาย่อมเยาสำหรับครอบครัวรายได้น้อย',
    education: ['วท.ม. จิตวิทยาคลินิก มหาวิทยาลัยมหิดล'],
    approaches: ['การบำบัดด้วยการเล่น'],
    availability: 'ส. อา. 09:00–15:00',
    rating: 4.6,
    reviewCount: 52,
    sessionsDone: 540,
    reviews: [
      TherapistReview(
        author: 'ยายของน้องมะปราง',
        rating: 5,
        text: 'ราคาเป็นมิตร และใส่ใจเด็กมาก',
      ),
    ],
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
          name: 'คุณสมศรี ใจดี',
          role: AccountRole.patient,
          patientId: DemoIds.patient,
        ),
        'น้ำใส',
      ),
      account(
        const Account(
          id: DemoIds.maliAccount,
          email: DemoLogins.maliEmail,
          name: 'คุณมะลิ ใจงาม',
          role: AccountRole.patient,
          patientId: DemoIds.mali,
        ),
        'ฟ้า',
      ),
      account(
        const Account(
          id: DemoIds.familyAccount,
          email: DemoLogins.familyEmail,
          name: 'คุณวิทยา ใจดี',
          role: AccountRole.family,
          patientId: DemoIds.patient,
          patientName: 'คุณสมศรี ใจดี',
        ),
        'แม่',
      ),
    ],
    members: [
      FamilyMember(
        id: DemoIds.son,
        patientId: DemoIds.patient,
        name: 'คุณวิทยา ใจดี',
        relation: 'บุตรชาย',
        code: 'MITR-K7P2',
        joined: true,
        createdAt: d(-40),
      ),
      FamilyMember(
        id: DemoIds.sister,
        patientId: DemoIds.patient,
        name: 'คุณมาลี ใจดี',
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
      // Mali wants a simple farewell within a small budget, with white
      // jasmine-like flowers.
      DemoIds.mali: const FuneralOrder(
        patientId: DemoIds.mali,
        areaId: 'bangkok_noi',
        preferences: FuneralPreferences(
          religion: 'buddhist',
          theme: 'simple',
          song: 'ค่าน้ำนม',
          flowers: 'white',
          coffin: 'simple',
          hospitalId: 'siriraj',
          budget: 'low',
        ),
      ),
      DemoIds.patient: const FuneralOrder(
        patientId: DemoIds.patient,
        areaId: 'bangkok_noi',
        preferences: FuneralPreferences(
          religion: 'buddhist',
          song: 'ลาวดวงเดือน',
          hospitalId: 'siriraj',
        ),
        picks: {VendorKind.temple: 'tp-01', VendorKind.coffin: 'cf-01'},
      ),
    },
    areas: [...seedAreas],
    vendors: [...seedVendors],
    files: {
      DemoIds.patient: [
        VaultFile(
          id: 'file-001',
          name: 'สำเนาทะเบียนบ้าน.pdf',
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
          body: 'ยายภูมิใจในตัวหลานทุกคน ขอให้ดูแลกันและกันนะ',
          updatedAt: d(-10),
        ),
      ],
    },
    requests: [],
    payments: {},
    hospitals: [...seedHospitals],
    therapists: [...seedTherapists],
    therapyPlans: [],
    counter: 1000,
  );
}
