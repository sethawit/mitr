import type {
  AdminRequest,
  ChatMessage,
  FuneralOrder,
  Patient,
  Shop,
} from './types'

/**
 * Fictional demo data. Shop ids, names, prices and the first patient match
 * the Flutter app's seed (flutter/lib/data/mock/seed.dart) so both demos tell
 * the same story.
 */
export const seedShops: Shop[] = [
  {
    id: 'tp-01',
    kind: 'temple',
    name: { th: 'วัดศานติธรรม', en: 'Wat Santitham' },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 18500,
    phone: '02-411-3087',
    lat: 13.762,
    lng: 100.48,
  },
  {
    id: 'tp-02',
    kind: 'temple',
    name: { th: 'วัดร่มโพธิ์ทอง', en: 'Wat Rom Pho Thong' },
    area: { th: 'บางพลัด', en: 'Bang Phlat' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 15900,
    phone: '02-424-7716',
    lat: 13.798,
    lng: 100.499,
  },
  {
    id: 'tp-03',
    kind: 'temple',
    name: { th: 'วัดสุขาวดีราม', en: 'Wat Sukhawadiram' },
    area: { th: 'จตุจักร', en: 'Chatuchak' },
    detail: {
      th: 'ศาลาใหญ่ 5 คืน พร้อมเมรุ',
      en: 'Large hall for 5 nights, with crematorium',
    },
    price: 22400,
    phone: '02-939-2851',
    lat: 13.825,
    lng: 100.565,
  },
  {
    id: 'tp-04',
    kind: 'temple',
    name: { th: 'วัดแสงธรรมนนท์', en: 'Wat Saeng Tham Non' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 13800,
    phone: '02-525-0643',
    lat: 13.868,
    lng: 100.52,
  },
  {
    id: 'tp-05',
    kind: 'temple',
    name: {
      th: 'โบสถ์พระหฤทัยศานติ',
      en: 'Sacred Heart Santi Church',
    },
    area: { th: 'ปทุมวัน', en: 'Pathum Wan' },
    detail: { th: 'พิธีมิสซาและสุสาน', en: 'Funeral Mass and cemetery' },
    price: 14200,
    phone: '02-252-9174',
    lat: 13.742,
    lng: 100.528,
  },
  {
    id: 'tp-06',
    kind: 'temple',
    name: { th: 'มัสยิดอัลอิห์ซาน', en: 'Al-Ihsan Mosque' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'อาบน้ำศพ ละหมาด และกุโบร์',
      en: 'Washing, funeral prayer and burial ground',
    },
    price: 8600,
    phone: '02-377-5281',
    lat: 13.76,
    lng: 100.655,
  },
  {
    id: 'cf-01',
    kind: 'coffin',
    name: {
      th: 'สงบสุข โลงศพและบริการรับศพ',
      en: 'Sangopsuk Coffins & Body Care',
    },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'โลงลายไทย รถรับศพ 24 ชม. และแต่งศพ',
      en: 'Thai-pattern coffin, 24-hour hearse and body preparation',
    },
    price: 12900,
    phone: '02-418-5530',
    lat: 13.757,
    lng: 100.49,
  },
  {
    id: 'cf-02',
    kind: 'coffin',
    name: { th: 'ศานติ อนุสรณ์', en: 'Santi Memorial' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'โลงไม้อัดเรียบ รถรับศพ และแต่งศพ',
      en: 'Plain plywood coffin, hearse and body preparation',
    },
    price: 9800,
    phone: '02-526-1847',
    lat: 13.86,
    lng: 100.51,
  },
  {
    id: 'cf-03',
    kind: 'coffin',
    name: { th: 'บ้านโลงไม้สัก', en: 'Teak Coffin House' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'โลงไม้สักแกะสลัก รถรับศพ และแต่งศพ',
      en: 'Carved teak coffin, hearse and body preparation',
    },
    price: 16500,
    phone: '02-377-0914',
    lat: 13.77,
    lng: 100.64,
  },
  {
    id: 'fl-01',
    kind: 'flower',
    name: { th: 'มาลัยขาว ดอกไม้', en: 'Malai Khao Flowers' },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ดอกไม้หน้าศพ และพวงหรีด 5 พวง',
      en: 'Altar flowers and 5 wreaths',
    },
    price: 6400,
    phone: '089-604-2217',
    lat: 13.76,
    lng: 100.487,
  },
  {
    id: 'fl-02',
    kind: 'flower',
    name: { th: 'บุปผาชาติ ฟลอรีส', en: 'Buppachat Florist' },
    area: { th: 'ปทุมวัน', en: 'Pathum Wan' },
    detail: {
      th: 'ดอกไม้สดโทนขาว และพวงหรีด 8 พวง',
      en: 'Fresh white flowers and 8 wreaths',
    },
    price: 7900,
    phone: '081-337-9025',
    lat: 13.746,
    lng: 100.534,
  },
  {
    id: 'fl-03',
    kind: 'flower',
    name: { th: 'ดอกไม้นนท์', en: 'Non Flowers' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'ดอกไม้หน้าศพ และพวงหรีด 3 พวง',
      en: 'Altar flowers and 3 wreaths',
    },
    price: 4800,
    phone: '086-219-4473',
    lat: 13.865,
    lng: 100.518,
  },
  {
    id: 'fd-01',
    kind: 'food',
    name: { th: 'ครัวป้าแจ่ม', en: "Auntie Jaem's Kitchen" },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ข้าวกล่องและของว่าง 3 คืน ประมาณ 150 ท่าน',
      en: 'Boxed meals and snacks, 3 nights, about 150 guests',
    },
    price: 9600,
    phone: '084-752-1390',
    lat: 13.764,
    lng: 100.478,
  },
  {
    id: 'fd-02',
    kind: 'food',
    name: {
      th: 'เรือนข้าวหอม จัดเลี้ยง',
      en: 'Ruen Khao Hom Catering',
    },
    area: { th: 'บางพลัด', en: 'Bang Phlat' },
    detail: {
      th: 'บุฟเฟต์อาหารไทย 3 คืน ประมาณ 150 ท่าน',
      en: 'Thai buffet, 3 nights, about 150 guests',
    },
    price: 12300,
    phone: '02-433-8162',
    lat: 13.793,
    lng: 100.51,
  },
  {
    id: 'fd-03',
    kind: 'food',
    name: { th: 'ฮาลาลคิทเช่น', en: 'Halal Kitchen' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'อาหารฮาลาล 3 คืน ประมาณ 150 ท่าน',
      en: 'Halal meals, 3 nights, about 150 guests',
    },
    price: 10800,
    phone: '087-940-3356',
    lat: 13.768,
    lng: 100.645,
  },
]

/** Same fictional therapists as the app's seed. */
const seedTherapists: Shop[] = [
  {
    id: 'th-01',
    kind: 'therapist',
    name: { th: 'คุณณิชา วัฒนกุล', en: 'Nicha Wattanakul' },
    area: { th: 'คลินิกใจฟู บางกอกน้อย', en: 'Jaifoo Clinic, Bangkok Noi' },
    detail: {
      th: 'นักจิตวิทยาคลินิก · เด็ก (ไม่เกิน 12 ปี) · การสูญเสีย',
      en: 'Clinical psychologist · children up to 12 · grief',
    },
    price: 1500,
    phone: '02-412-6630',
    lat: 13.7605,
    lng: 100.483,
    license: 'จต. 0418',
  },
  {
    id: 'th-02',
    kind: 'therapist',
    name: { th: 'คุณภาคิน ศรีสุข', en: 'Phakin Srisuk' },
    area: { th: 'ศูนย์ครอบครัวอุ่นใจ ราชเทวี', en: 'Unjai Family Centre, Ratchathewi' },
    detail: {
      th: 'นักจิตวิทยาเด็กและวัยรุ่น · ครอบครัว',
      en: 'Child and adolescent psychologist · family',
    },
    price: 1200,
    phone: '02-354-1187',
    lat: 13.768,
    lng: 100.529,
    license: 'จต. 0732',
  },
  {
    id: 'th-05',
    kind: 'therapist',
    name: { th: 'คุณวรรณวิภา ใจเย็น', en: 'Wanwipa Jaiyen' },
    area: { th: 'บ้านพักใจ พญาไท', en: 'Baan Pakjai, Phaya Thai' },
    detail: {
      th: 'นักจิตวิทยาผู้สูงอายุ · การสูญเสีย',
      en: 'Geriatric psychologist · grief',
    },
    price: 1000,
    phone: '02-644-3318',
    lat: 13.762,
    lng: 100.53,
    license: 'จต. 0587',
  },
]

export const seedPatients: Patient[] = [
  {
    id: 'pt-001',
    name: { th: 'คุณสมศรี ใจดี', en: 'Somsri Jaidee' },
    age: 62,
    family: [
      {
        name: 'คุณวิทยา ใจดี',
        relation: { th: 'บุตรชาย', en: 'son' },
        phone: '081-947-2603',
      },
      {
        name: 'คุณมาลี ใจดี',
        relation: { th: 'น้องสาว', en: 'younger sister' },
        phone: '089-312-7740',
      },
    ],
  },
  {
    id: 'pt-002',
    name: { th: 'คุณประเสริฐ วงศ์ทอง', en: 'Prasert Wongthong' },
    age: 74,
    family: [
      {
        name: 'คุณธนา วงศ์ทอง',
        relation: { th: 'บุตรชาย', en: 'son' },
        phone: '082-516-0384',
      },
    ],
  },
  {
    id: 'pt-003',
    name: { th: 'คุณนิภา แสงอรุณ', en: 'Nipa Saeng-arun' },
    age: 58,
    family: [
      {
        name: 'คุณพิมพ์ชนก แสงอรุณ',
        relation: { th: 'บุตรสาว', en: 'daughter' },
        phone: '086-723-4419',
      },
    ],
  },
  {
    id: 'pt-004',
    name: {
      th: 'คุณอับดุลเลาะห์ หมัดอาหลี',
      en: 'Abdullah Madali',
    },
    age: 69,
    family: [
      {
        name: 'คุณฟาตีมะห์ หมัดอาหลี',
        relation: { th: 'ภรรยา', en: 'wife' },
        phone: '089-145-6602',
      },
    ],
  },
  {
    id: 'pt-005',
    name: { th: 'คุณมยุรี ศรีสวัสดิ์', en: 'Mayuree Srisawat' },
    age: 81,
    family: [
      {
        name: 'คุณกิตติ ศรีสวัสดิ์',
        relation: { th: 'หลานชาย', en: 'grandson' },
        phone: '091-208-7735',
      },
    ],
  },
]

export const seedOrders: FuneralOrder[] = [
  {
    patientId: 'pt-001',
    picks: { temple: 'tp-01', coffin: 'cf-01', flower: 'fl-01', food: 'fd-01' },
    preferences: {
      religion: 'buddhist',
      theme: 'traditional',
      song: 'ลาวดวงเดือน',
      food: 'thai',
      budget: 'standard',
    },
    method: 'promptpay',
    paymentRef: 'PAY-1007',
  },
  { patientId: 'pt-002', picks: { temple: 'tp-04', coffin: 'cf-02' } },
  {
    patientId: 'pt-004',
    picks: { temple: 'tp-06', coffin: 'cf-03', flower: 'fl-02', food: 'fd-03' },
    preferences: {
      religion: 'muslim',
      theme: 'simple',
      food: 'halal',
      budget: 'standard',
    },
    method: 'card',
    paymentRef: 'PAY-1019',
  },
]

export type SeedState = {
  patients: Patient[]
  shops: Shop[]
  orders: FuneralOrder[]
  requests: AdminRequest[]
  messages: ChatMessage[]
  /** Per shop: the last message the admin has seen. */
  readUpTo: Record<string, string>
  counter: number
}

/** Dates are relative to [now] so the demo always looks recent. */
export function seedState(now = new Date()): SeedState {
  const ago = (minutes: number) =>
    new Date(now.getTime() - minutes * 60_000).toISOString()
  const orders = seedOrders.map((o) =>
    o.paymentRef ? { ...o, paidAt: ago(o.patientId === 'pt-001' ? 2880 : 4320) } : o,
  )
  return {
    patients: seedPatients,
    shops: [...seedShops, ...seedTherapists],
    orders,
    requests: [
      {
        id: 'req-001',
        patientId: 'pt-004',
        kind: 'passing',
        status: 'new',
        createdAt: ago(38),
        from: 'คุณฟาตีมะห์ หมัดอาหลี',
        note: 'ครอบครัวขอให้โทรกลับด่วน พิธีต้องจัดภายใน 24 ชั่วโมง',
      },
      {
        id: 'req-002',
        patientId: 'pt-001',
        kind: 'funeral_order',
        status: 'new',
        createdAt: ago(2880),
      },
      {
        id: 'req-003',
        patientId: 'pt-003',
        kind: 'lawyer',
        status: 'in_progress',
        createdAt: ago(1500),
        note: 'นัดทนายคุณวรรณา วันพฤหัส 14:00',
      },
      {
        id: 'req-004',
        patientId: 'pt-005',
        kind: 'cleaning',
        status: 'new',
        createdAt: ago(310),
      },
      {
        id: 'req-005',
        patientId: 'pt-004',
        kind: 'funeral_order',
        status: 'in_progress',
        createdAt: ago(4320),
      },
      {
        id: 'req-006',
        patientId: 'pt-002',
        kind: 'organize',
        status: 'done',
        createdAt: ago(10080),
        note: 'ส่งรายการสิ่งที่ต้องเตรียมให้ครอบครัวทางอีเมลแล้ว',
      },
      {
        id: 'req-008',
        patientId: 'pt-003',
        kind: 'therapy',
        status: 'new',
        createdAt: ago(95),
        therapy: {
          recipient: 'น้องฟ้า',
          relation: { th: 'ลูกสาว', en: 'daughter' },
          age: 9,
          therapistId: 'th-01',
          sessions: 4,
          mode: 'after_passing',
          status: 'waiting',
        },
        note: 'แม่เลี้ยงเดี่ยว ขอให้นักบำบัดติดต่อป้าของน้องฟ้าเมื่อถึงเวลา',
      },
      {
        id: 'req-009',
        patientId: 'pt-002',
        kind: 'therapy',
        status: 'in_progress',
        createdAt: ago(2100),
        therapy: {
          recipient: 'คุณสมพร วงศ์ทอง',
          relation: { th: 'ภรรยา', en: 'wife' },
          age: 72,
          therapistId: 'th-05',
          sessions: 8,
          mode: 'now',
          status: 'scheduled',
          dates: [ago(-4320), ago(-14400)],
        },
      },
      {
        id: 'req-007',
        patientId: 'pt-002',
        kind: 'funeral_order',
        status: 'new',
        createdAt: ago(720),
        note: 'ยังเลือกไม่ครบ: ขาดดอกไม้และอาหาร',
      },
    ],
    messages: [
      {
        id: 'msg-001',
        shopId: 'cf-01',
        from: 'admin',
        text: 'สวัสดีค่ะ งานของคุณสมศรี ใจดี ชำระเงินแล้ว ขอยืนยันโลงลายไทยและรถรับศพค่ะ',
        at: ago(2700),
        requestId: 'req-002',
      },
      {
        id: 'msg-002',
        shopId: 'cf-01',
        from: 'shop',
        text: 'รับทราบครับ บันทึกไว้แล้ว พร้อมออกรถภายใน 1 ชั่วโมงเมื่อครอบครัวแจ้งครับ',
        at: ago(2690),
      },
      {
        id: 'msg-003',
        shopId: 'tp-06',
        from: 'shop',
        text: 'มัสยิดพร้อมรับเรื่องค่ะ รบกวนแจ้งเวลาที่ครอบครัวจะมาถึง',
        at: ago(25),
      },
    ],
    readUpTo: { 'cf-01': 'msg-002' },
    counter: 100,
  }
}
