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
  age: number | null
  family: FamilyContact[]
}

export type FuneralKind = 'temple' | 'coffin' | 'flower' | 'food'
export const funeralKinds: FuneralKind[] = ['temple', 'coffin', 'flower', 'food']

/** Funeral shops and the therapists patients book for their loved ones. */
export type ShopKind = FuneralKind | 'therapist'
export const shopKinds: ShopKind[] = [...funeralKinds, 'therapist']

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
  /** Therapists only. */
  license?: string
}

export type FuneralPreferences = {
  religion: 'buddhist' | 'christian' | 'muslim' | 'other' | 'none'
  theme: 'traditional' | 'simple' | 'celebration'
  song?: string
  food: 'thai' | 'halal' | 'vegetarian'
  budget: 'low' | 'standard' | 'premium'
}

export type PaymentMethod = 'card' | 'promptpay'

export type FuneralOrder = {
  patientId: string
  picks: Partial<Record<FuneralKind, string>>
  preferences?: FuneralPreferences
  /** Set when the patient confirmed (or paid); locked from then. */
  confirmedAt?: string | null
  paidAt?: string
  /** Each shop's answer, by kind. */
  confirmations?: Partial<Record<FuneralKind, { status: PartnerAnswer; note?: string | null; at?: string }>>
  method?: PaymentMethod
  paymentRef?: string
}

export type PartnerAnswer = 'pending' | 'accepted' | 'declined'

export type RequestKind =
  | 'passing'
  | 'passing_dispute'
  | 'funeral_order'
  | 'lawyer'
  | 'cleaning'
  | 'organize'
  | 'therapy'
  | 'grief'
  | 'concierge'
  | 'insurance'
export const requestKinds: RequestKind[] = [
  'passing',
  'passing_dispute',
  'funeral_order',
  'concierge',
  'lawyer',
  'cleaning',
  'organize',
  'therapy',
  'grief',
  'insurance',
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
  urgent?: boolean
  therapy?: TherapyBooking
  /** The staff member handling it. */
  assignedTo?: { id: string; name: string } | null
}

/** After a reported passing: staff verify it, then work through the steps. */
export type CaseStepKey = 'verified' | 'transport' | 'venue' | 'services' | 'paperwork' | 'closed'
export type CaseInfo = {
  passingStatus: 'none' | 'reported' | 'under_review' | 'verified' | 'disputed'
  reportedAt?: string | null
  verifiedAt?: string | null
  steps: { key: CaseStepKey; doneAt?: string | null }[]
  careManagerId?: string | null
}

/** Sessions a patient booked for someone they love. */
export type TherapyBooking = {
  recipient: string
  relation: Bilingual
  age: number
  therapistId: string
  sessions: number
  mode: 'now' | 'after_passing'
  status: 'scheduled' | 'waiting' | 'active'
  dates?: string[]
  partnerStatus?: PartnerAnswer
  planId: string
  /** The first session, once confirmed. */
  confirmedAt?: string | null
}

/** A request with what the list and detail need already joined in. */
export type RequestView = AdminRequest & {
  patient: Patient
  order?: FuneralOrder
  case?: CaseInfo
}

export type PartnerLogin = { id: string; email: string; name: string; shopId: string; createdAt: string }

export type OrgKind = 'insurer' | 'hospital' | 'employer' | 'care'
export const orgKinds: OrgKind[] = ['insurer', 'hospital', 'employer', 'care']
export type OrgStats = {
  members: number
  issuedInvitations: number
  plans: number
  livingWillsDone: number
  funeralsArranged: number
  therapyBookings: number
  casesSupported: number
}
export type Organization = {
  id: string
  name: string
  kind: OrgKind
  joinCode: string
  createdAt: string
  stats: OrgStats
  /** Present only in the reply that created it or rotated it. */
  apiKey?: string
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
  /** Only requests assigned to the signed-in staff member. */
  mine?: boolean
}

/** admin: everything. agent: requests and chats, their own or unassigned. */
export type StaffRole = 'admin' | 'agent'
export type Staff = { id: string; name: string; email: string; role: StaffRole }

export type Dashboard = {
  new: number
  insuranceInquiries: number
  consultations: number
  funeral: number
  grief: number
  followUp: number
  completed: number
  mine: number
  unassigned: number
  claimsNeedingHelp: number
}

export type AuditEntry = {
  id: string
  actor: string
  action: string
  patientId?: string | null
  target?: string | null
  at: string
}

export type OutboxEmail = {
  id: string
  to: string
  subject: string
  body: string
  at: string
  sentAt: string | null
  attempts: number
  lastError: string | null
}

/** A claim whose family asked the team for help. */
export type ClaimHelp = {
  id: string
  ownerId: string
  ownerName: string
  policyName: string
  insurerName: string
  kind: 'death' | 'illness' | 'accident' | 'hospital'
  status: string
  claimantName: string
  tasks: { id: string; title: string; status: 'todo' | 'done' }[]
  updatedAt: string
}

export type ShopQuery = { q?: string; kind?: ShopKind }

/** The directory staff maintain: where things are, and who patients can pick. */
export type PlaceKind = 'areas' | 'hospitals'

export type Place = {
  id: string
  name: Bilingual
  lat: number
  lng: number
  /** False once hidden; hidden entries stay on past orders. */
  active: boolean
}

export type DirVendor = {
  id: string
  kind: FuneralKind
  name: Bilingual
  area: Bilingual
  detail: Partial<Bilingual>
  price: number
  phone: string
  lat: number
  lng: number
  tags: string[]
  active: boolean
}

export type DirReview = { id: string; author: string; rating: number; text: string }

export type TherapySpecialty = 'child' | 'teen' | 'adult' | 'elderly' | 'grief' | 'family'
export const therapySpecialties: TherapySpecialty[] = [
  'child',
  'teen',
  'adult',
  'elderly',
  'grief',
  'family',
]

export type DirTherapist = {
  id: string
  name: Bilingual
  title: Partial<Bilingual>
  licenseNo: string
  photoUrl?: string | null
  yearsExperience: number
  currentWork: Partial<Bilingual>
  bio: Partial<Bilingual>
  education: Bilingual[]
  approaches: Bilingual[]
  availability: Partial<Bilingual>
  specialties: TherapySpecialty[]
  languages: string[]
  clinic: Partial<Bilingual>
  area: Partial<Bilingual>
  phone: string
  pricePerSession: number
  lat: number
  lng: number
  active: boolean
  reviews: DirReview[]
}

/** What a save sends: everything but the server's own fields. */
export type PlaceInput = Omit<Place, 'id' | 'active'>
export type VendorInput = Omit<DirVendor, 'id' | 'active'>
export type TherapistInput = Omit<DirTherapist, 'id' | 'active' | 'reviews'>
export type ReviewInput = Omit<DirReview, 'id'>

/** What a reversal locked again; what people already saw stays seen. */
export interface PassingReversal {
  passingStatus: 'none'
  messagesRelocked: number
  tasksCancelled: number
  memorialUnpublished: number
}

/** A payment someone may have been charged for that needs a person. */
/** One week of help between people in a circle, demo data left out. */
export interface HelpWeek {
  week: string
  requestsCreated: number
  claimedByOther: number
  completedByOther: number
  circlesAccepted: number
  circlesFulfilled: number
  circlesHelped: number
  medianHoursToClaim: number | null
}

export type PaymentResolution = 'refunded' | 'expired' | 'disputed' | 'paid'

export interface PaymentAttention {
  ref: string
  patientId: string
  patientName: string
  purpose: 'funeral' | 'therapy'
  method: 'card' | 'promptpay'
  amount: number
  status: 'refund_due' | 'pending' | 'disputed'
  providerCode: string | null
  createdAt: string
  paidAt: string | null
}
