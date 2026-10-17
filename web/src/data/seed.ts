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
    name: { th: 'วัดศานติธรรม (DEMO)', en: 'Wat Santitham (DEMO)' },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 18500,
    phone: '02-411-3087 (DEMO)',
    lat: 13.762,
    lng: 100.48,
  },
  {
    id: 'tp-02',
    kind: 'temple',
    name: { th: 'วัดร่มโพธิ์ทอง (DEMO)', en: 'Wat Rom Pho Thong (DEMO)' },
    area: { th: 'บางพลัด', en: 'Bang Phlat' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 15900,
    phone: '02-424-7716 (DEMO)',
    lat: 13.798,
    lng: 100.499,
  },
  {
    id: 'tp-03',
    kind: 'temple',
    name: { th: 'วัดสุขาวดีราม (DEMO)', en: 'Wat Sukhawadiram (DEMO)' },
    area: { th: 'จตุจักร', en: 'Chatuchak' },
    detail: {
      th: 'ศาลาใหญ่ 5 คืน พร้อมเมรุ',
      en: 'Large hall for 5 nights, with crematorium',
    },
    price: 22400,
    phone: '02-939-2851 (DEMO)',
    lat: 13.825,
    lng: 100.565,
  },
  {
    id: 'tp-04',
    kind: 'temple',
    name: { th: 'วัดแสงธรรมนนท์ (DEMO)', en: 'Wat Saeng Tham Non (DEMO)' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'ศาลาสวดอภิธรรม 3 คืน พร้อมเมรุ',
      en: 'Chanting hall for 3 nights, with crematorium',
    },
    price: 13800,
    phone: '02-525-0643 (DEMO)',
    lat: 13.868,
    lng: 100.52,
  },
  {
    id: 'tp-05',
    kind: 'temple',
    name: {
      th: 'โบสถ์พระหฤทัยศานติ (DEMO)',
      en: 'Sacred Heart Santi Church (DEMO)',
    },
    area: { th: 'ปทุมวัน', en: 'Pathum Wan' },
    detail: { th: 'พิธีมิสซาและสุสาน', en: 'Funeral Mass and cemetery' },
    price: 14200,
    phone: '02-252-9174 (DEMO)',
    lat: 13.742,
    lng: 100.528,
  },
  {
    id: 'tp-06',
    kind: 'temple',
    name: { th: 'มัสยิดอัลอิห์ซาน (DEMO)', en: 'Al-Ihsan Mosque (DEMO)' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'อาบน้ำศพ ละหมาด และกุโบร์',
      en: 'Washing, funeral prayer and burial ground',
    },
    price: 8600,
    phone: '02-377-5281 (DEMO)',
    lat: 13.76,
    lng: 100.655,
  },
  {
    id: 'cf-01',
    kind: 'coffin',
    name: {
      th: 'สงบสุข โลงศพและบริการรับศพ (DEMO)',
      en: 'Sangopsuk Coffins & Body Care (DEMO)',
    },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'โลงลายไทย รถรับศพ 24 ชม. และแต่งศพ',
      en: 'Thai-pattern coffin, 24-hour hearse and body preparation',
    },
    price: 12900,
    phone: '02-418-5530 (DEMO)',
    lat: 13.757,
    lng: 100.49,
  },
  {
    id: 'cf-02',
    kind: 'coffin',
    name: { th: 'ศานติ อนุสรณ์ (DEMO)', en: 'Santi Memorial (DEMO)' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'โลงไม้อัดเรียบ รถรับศพ และแต่งศพ',
      en: 'Plain plywood coffin, hearse and body preparation',
    },
    price: 9800,
    phone: '02-526-1847 (DEMO)',
    lat: 13.86,
    lng: 100.51,
  },
  {
    id: 'cf-03',
    kind: 'coffin',
    name: { th: 'บ้านโลงไม้สัก (DEMO)', en: 'Teak Coffin House (DEMO)' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'โลงไม้สักแกะสลัก รถรับศพ และแต่งศพ',
      en: 'Carved teak coffin, hearse and body preparation',
    },
    price: 16500,
    phone: '02-377-0914 (DEMO)',
    lat: 13.77,
    lng: 100.64,
  },
  {
    id: 'fl-01',
    kind: 'flower',
    name: { th: 'มาลัยขาว ดอกไม้ (DEMO)', en: 'Malai Khao Flowers (DEMO)' },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ดอกไม้หน้าศพ และพวงหรีด 5 พวง',
      en: 'Altar flowers and 5 wreaths',
    },
    price: 6400,
    phone: '089-604-2217 (DEMO)',
    lat: 13.76,
    lng: 100.487,
  },
  {
    id: 'fl-02',
    kind: 'flower',
    name: { th: 'บุปผาชาติ ฟลอรีส (DEMO)', en: 'Buppachat Florist (DEMO)' },
    area: { th: 'ปทุมวัน', en: 'Pathum Wan' },
    detail: {
      th: 'ดอกไม้สดโทนขาว และพวงหรีด 8 พวง',
      en: 'Fresh white flowers and 8 wreaths',
    },
    price: 7900,
    phone: '081-337-9025 (DEMO)',
    lat: 13.746,
    lng: 100.534,
  },
  {
    id: 'fl-03',
    kind: 'flower',
    name: { th: 'ดอกไม้นนท์ (DEMO)', en: 'Non Flowers (DEMO)' },
    area: { th: 'นนทบุรี', en: 'Nonthaburi' },
    detail: {
      th: 'ดอกไม้หน้าศพ และพวงหรีด 3 พวง',
      en: 'Altar flowers and 3 wreaths',
    },
    price: 4800,
    phone: '086-219-4473 (DEMO)',
    lat: 13.865,
    lng: 100.518,
  },
  {
    id: 'fd-01',
    kind: 'food',
    name: { th: 'ครัวป้าแจ่ม (DEMO)', en: "Auntie Jaem's Kitchen (DEMO)" },
    area: { th: 'บางกอกน้อย', en: 'Bangkok Noi' },
    detail: {
      th: 'ข้าวกล่องและของว่าง 3 คืน ประมาณ 150 ท่าน',
      en: 'Boxed meals and snacks, 3 nights, about 150 guests',
    },
    price: 9600,
    phone: '084-752-1390 (DEMO)',
    lat: 13.764,
    lng: 100.478,
  },
  {
    id: 'fd-02',
    kind: 'food',
    name: {
      th: 'เรือนข้าวหอม จัดเลี้ยง (DEMO)',
      en: 'Ruen Khao Hom Catering (DEMO)',
    },
    area: { th: 'บางพลัด', en: 'Bang Phlat' },
    detail: {
      th: 'บุฟเฟต์อาหารไทย 3 คืน ประมาณ 150 ท่าน',
      en: 'Thai buffet, 3 nights, about 150 guests',
    },
    price: 12300,
    phone: '02-433-8162 (DEMO)',
    lat: 13.793,
    lng: 100.51,
  },
  {
    id: 'fd-03',
    kind: 'food',
    name: { th: 'ฮาลาลคิทเช่น (DEMO)', en: 'Halal Kitchen (DEMO)' },
    area: { th: 'บางกะปิ', en: 'Bang Kapi' },
    detail: {
      th: 'อาหารฮาลาล 3 คืน ประมาณ 150 ท่าน',
      en: 'Halal meals, 3 nights, about 150 guests',
    },
    price: 10800,
    phone: '087-940-3356 (DEMO)',
    lat: 13.768,
    lng: 100.645,
  },
]

export const seedPatients: Patient[] = [
  {
    id: 'pt-001',
    name: { th: 'คุณสมศรี ใจดี (DEMO)', en: 'Somsri Jaidee (DEMO)' },
    age: 62,
    family: [
      {
        name: 'คุณวิทยา ใจดี (DEMO)',
        relation: { th: 'บุตรชาย', en: 'son' },
        phone: '081-947-2603 (DEMO)',
      },
      {
        name: 'คุณมาลี ใจดี (DEMO)',
        relation: { th: 'น้องสาว', en: 'younger sister' },
        phone: '089-312-7740 (DEMO)',
      },
    ],
  },
  {
    id: 'pt-002',
    name: { th: 'คุณประเสริฐ วงศ์ทอง (DEMO)', en: 'Prasert Wongthong (DEMO)' },
    age: 74,
    family: [
      {
        name: 'คุณธนา วงศ์ทอง (DEMO)',
        relation: { th: 'บุตรชาย', en: 'son' },
        phone: '082-516-0384 (DEMO)',
      },
    ],
  },
  {
    id: 'pt-003',
    name: { th: 'คุณนิภา แสงอรุณ (DEMO)', en: 'Nipa Saeng-arun (DEMO)' },
    age: 58,
    family: [
      {
        name: 'คุณพิมพ์ชนก แสงอรุณ (DEMO)',
        relation: { th: 'บุตรสาว', en: 'daughter' },
        phone: '086-723-4419 (DEMO)',
      },
    ],
  },
  {
    id: 'pt-004',
    name: {
      th: 'คุณอับดุลเลาะห์ หมัดอาหลี (DEMO)',
      en: 'Abdullah Madali (DEMO)',
    },
    age: 69,
    family: [
      {
        name: 'คุณฟาตีมะห์ หมัดอาหลี (DEMO)',
        relation: { th: 'ภรรยา', en: 'wife' },
        phone: '089-145-6602 (DEMO)',
      },
    ],
  },
  {
    id: 'pt-005',
    name: { th: 'คุณมยุรี ศรีสวัสดิ์ (DEMO)', en: 'Mayuree Srisawat (DEMO)' },
    age: 81,
    family: [
      {
        name: 'คุณกิตติ ศรีสวัสดิ์ (DEMO)',
        relation: { th: 'หลานชาย', en: 'grandson' },
        phone: '091-208-7735 (DEMO)',
      },
    ],
  },
]

export const seedOrders: FuneralOrder[] = [
  {
    patientId: 'pt-001',
    picks: { temple: 'tp-01', coffin: 'cf-01', flower: 'fl-01', food: 'fd-01' },
    method: 'promptpay',
    paymentRef: 'PAY-1007',
  },
  { patientId: 'pt-002', picks: { temple: 'tp-04', coffin: 'cf-02' } },
  {
    patientId: 'pt-004',
    picks: { temple: 'tp-06', coffin: 'cf-03', flower: 'fl-02', food: 'fd-03' },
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
    shops: seedShops,
    orders,
    requests: [
      {
        id: 'req-001',
        patientId: 'pt-004',
        kind: 'passing',
        status: 'new',
        createdAt: ago(38),
        from: 'คุณฟาตีมะห์ หมัดอาหลี (DEMO)',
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
        note: 'นัดทนายคุณวรรณา วันพฤหัส 14:00 (DEMO)',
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
