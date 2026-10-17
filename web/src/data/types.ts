/** Text kept in both languages; `en` falls back to `th`. */
export type Bilingual = { th: string; en?: string }

export type Lang = 'th' | 'en'

export const pick = (b: Bilingual | undefined, lang: Lang): string =>
  b ? (lang === 'en' ? (b.en ?? b.th) : b.th) : ''

export type FamilyContact = {
  name: string
  relation: Bilingual
  phone: string
}

export type Patient = {
  id: string
  name: Bilingual
  age: number
  family: FamilyContact[]
}

export type ShopKind = 'temple' | 'coffin' | 'flower' | 'food'
export const shopKinds: ShopKind[] = ['temple', 'coffin', 'flower', 'food']

export type Shop = {
  id: string
  kind: ShopKind
  name: Bilingual
  area: Bilingual
  detail: Bilingual
  /** Baht, package price. */
  price: number
  phone: string
  lat: number
  lng: number
}

export type PaymentMethod = 'card' | 'promptpay'

export type FuneralOrder = {
  patientId: string
  picks: Partial<Record<ShopKind, string>>
  paidAt?: string
  method?: PaymentMethod
  paymentRef?: string
}

export type RequestKind =
  | 'passing'
  | 'funeral_order'
  | 'lawyer'
  | 'cleaning'
  | 'organize'
export const requestKinds: RequestKind[] = [
  'passing',
  'funeral_order',
  'lawyer',
  'cleaning',
  'organize',
]

export type RequestStatus = 'new' | 'in_progress' | 'done'
export const requestStatuses: RequestStatus[] = ['new', 'in_progress', 'done']

export type AdminRequest = {
  id: string
  patientId: string
  kind: RequestKind
  status: RequestStatus
  /** ISO timestamp. */
  createdAt: string
  /** Who sent it: the patient, or a family member's name. */
  from?: string
  note?: string
}

/** A request with what the list and detail need already joined in. */
export type RequestView = AdminRequest & {
  patient: Patient
  order?: FuneralOrder
}

export type ChatMessage = {
  id: string
  shopId: string
  from: 'admin' | 'shop'
  text: string
  at: string
  requestId?: string
}

export type ChatThread = {
  shop: Shop
  last?: ChatMessage
  unread: number
}

export type RequestQuery = {
  q?: string
  kind?: RequestKind
  status?: RequestStatus
}

export type ShopQuery = { q?: string; kind?: ShopKind }
