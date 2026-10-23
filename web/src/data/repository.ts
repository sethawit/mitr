import type {
  AdminRequest,
  AuditEntry,
  ClaimHelp,
  Dashboard,
  OutboxEmail,
  Staff,
  StaffRole,
  CaseStepKey,
  Lang,
  Organization,
  OrgKind,
  PartnerLogin,
  ChatMessage,
  ChatThread,
  DirTherapist,
  DirVendor,
  Place,
  PlaceInput,
  PlaceKind,
  ReviewInput,
  TherapistInput,
  VendorInput,
  RequestQuery,
  RequestStatus,
  RequestView,
  Shop,
  ShopQuery,
  PassingReversal,
  PaymentAttention,
  PaymentResolution,
  HelpWeek,
} from './types'

/** Everything the admin console reads and writes. */
export interface AdminRepository {
  listRequests(query: RequestQuery): Promise<RequestView[]>
  getRequest(id: string): Promise<RequestView | undefined>
  updateRequest(
    id: string,
    patch: { status?: RequestStatus; note?: string; assignee?: string },
  ): Promise<AdminRequest>

  /** Staff confirm the first session when the therapist has no login. */
  confirmAppointment(planId: string, confirmedAt: string): Promise<void>
  /** The signed-in staff member. */
  whoAmI(): Promise<Staff>
  dashboard(): Promise<Dashboard>
  listStaff(): Promise<Staff[]>
  addStaff(input: { email: string; name: string; password: string; role: StaffRole }): Promise<Staff>
  listAudit(): Promise<AuditEntry[]>
  listOutbox(): Promise<OutboxEmail[]>
  listClaimsNeedingHelp(): Promise<ClaimHelp[]>
  /** Paid twice, or still pending after the hourly job stopped asking 2C2P. */
  listPaymentsNeedingStaff(): Promise<PaymentAttention[]>
  /** Records what staff did in 2C2P's console. Admins only. */
  resolvePayment(ref: string, status: PaymentResolution, note: string): Promise<void>
  /** The pilot's north star, week by week, oldest first. */
  helpMetrics(weeks: number): Promise<HelpWeek[]>

  listShops(query: ShopQuery): Promise<Shop[]>
  getShop(id: string): Promise<Shop | undefined>
  /** Requests whose funeral order picked this shop. */
  requestsForShop(shopId: string): Promise<RequestView[]>

  listThreads(): Promise<ChatThread[]>
  listMessages(shopId: string): Promise<ChatMessage[]>
  sendMessage(
    shopId: string,
    text: string,
    requestId?: string,
  ): Promise<ChatMessage>
  markRead(shopId: string): Promise<void>

  /** The directory: every entry, hidden ones included. Saving an existing
   * entry also shows it again. */
  listPlaces(kind: PlaceKind): Promise<Place[]>
  savePlace(kind: PlaceKind, id: string | undefined, input: PlaceInput): Promise<Place>
  hidePlace(kind: PlaceKind, id: string): Promise<void>
  listVendors(): Promise<DirVendor[]>
  saveVendor(id: string | undefined, input: VendorInput): Promise<DirVendor>
  hideVendor(id: string): Promise<void>
  listTherapists(): Promise<DirTherapist[]>
  saveTherapist(id: string | undefined, input: TherapistInput): Promise<DirTherapist>
  hideTherapist(id: string): Promise<void>
  addReview(therapistId: string, input: ReviewInput): Promise<DirTherapist>
  removeReview(therapistId: string, reviewId: string): Promise<void>

  /** Tells the family someone is now checking a reported passing. */
  reviewPassing(patientId: string): Promise<void>
  /** A reported passing: confirm it (starts the case) or clear it. A disputed
   * one: confirm it again, or an admin reverses it. */
  verifyPassing(patientId: string, verified: boolean, note?: string): Promise<void>
  setCaseStep(patientId: string, step: CaseStepKey, done: boolean): Promise<void>
  /** Admins only: undoes a verification that was wrong, with the reason. */
  reversePassing(patientId: string, note: string): Promise<PassingReversal>
  /** An AI (or rule) draft for staff to read; it changes nothing. */
  summarize(requestId: string, lang: Lang): Promise<{ summary: string; source: 'ai' | 'rules' }>

  listPartners(): Promise<PartnerLogin[]>
  createPartner(input: { email: string; name: string; shopId: string; password: string }): Promise<PartnerLogin>

  listOrganizations(): Promise<Organization[]>
  createOrganization(input: { name: string; kind: OrgKind }): Promise<Organization>
  rotateOrgKey(id: string): Promise<string>

  /** Called when anything changes (a new shop reply, a status update). */
  subscribe(listener: () => void): () => void
}
