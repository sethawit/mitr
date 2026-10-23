import type { AdminRepository } from './repository'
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
  RequestView,
  Shop,
  ShopQuery,
  PassingReversal,
  PaymentAttention,
  PaymentResolution,
  HelpWeek,
} from './types'

/** The Mitr API's admin routes (`../backend`, `/api/v1/admin`). */
export class RemoteRepository implements AdminRepository {
  private listeners = new Set<() => void>()
  private socket?: WebSocket
  private baseUrl: string
  private token?: string

  private onUnauthorized?: () => void

  constructor(baseUrl: string, token?: string, onUnauthorized?: () => void) {
    this.baseUrl = baseUrl
    this.token = token
    this.onUnauthorized = onUnauthorized
  }

  private async call<T>(path: string, init: RequestInit = {}): Promise<T> {
    const res = await fetch(`${this.baseUrl.replace(/\/$/, '')}/api/v1/admin${path}`, {
      ...init,
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        ...(this.token ? { Authorization: `Bearer ${this.token}` } : {}),
        ...init.headers,
      },
    })
    if (res.status === 401) this.onUnauthorized?.()
    if (!res.ok) {
      const body = await res.json().catch(() => ({}))
      throw new Error(body.detail ?? `HTTP ${res.status}`)
    }
    return res.status === 204 ? (undefined as T) : res.json()
  }

  private qs(params: Record<string, string | undefined>) {
    const p = new URLSearchParams()
    Object.entries(params).forEach(([k, v]) => v && p.set(k, v))
    const s = p.toString()
    return s ? `?${s}` : ''
  }

  listRequests({ mine, ...q }: RequestQuery) {
    return this.call<RequestView[]>(`/requests${this.qs({ ...q, mine: mine ? 'true' : undefined })}`)
  }
  async confirmAppointment(planId: string, confirmedAt: string) {
    await this.call<void>(`/therapy-plans/${planId}/confirm`, {
      method: 'POST',
      body: JSON.stringify({ confirmedAt }),
    })
  }
  whoAmI() {
    return this.call<Staff>('/auth/me')
  }
  dashboard() {
    return this.call<Dashboard>('/dashboard')
  }
  listStaff() {
    return this.call<Staff[]>('/staff')
  }
  addStaff(input: { email: string; name: string; password: string; role: StaffRole }) {
    return this.call<Staff>('/staff', { method: 'POST', body: JSON.stringify(input) })
  }
  listAudit() {
    return this.call<AuditEntry[]>('/audit')
  }
  listOutbox() {
    return this.call<OutboxEmail[]>('/outbox')
  }
  listPaymentsNeedingStaff() {
    return this.call<PaymentAttention[]>('/payments/attention')
  }
  async resolvePayment(ref: string, status: PaymentResolution, note: string) {
    await this.call(`/payments/${ref}/status`, { method: 'POST', body: JSON.stringify({ status, note }) })
  }
  helpMetrics(weeks: number) {
    return this.call<HelpWeek[]>(`/metrics/help?weeks=${weeks}`)
  }
  listClaimsNeedingHelp() {
    return this.call<ClaimHelp[]>('/claims')
  }
  getRequest(id: string) {
    return this.call<RequestView>(`/requests/${id}`)
  }
  updateRequest(id: string, patch: Partial<Pick<AdminRequest, 'status' | 'note'>> & { assignee?: string }) {
    return this.call<AdminRequest>(`/requests/${id}`, {
      method: 'PATCH',
      body: JSON.stringify(patch),
    })
  }
  listShops(q: ShopQuery) {
    return this.call<Shop[]>(`/shops${this.qs(q)}`)
  }
  getShop(id: string) {
    return this.call<Shop>(`/shops/${id}`)
  }
  requestsForShop(shopId: string) {
    return this.call<RequestView[]>(`/shops/${shopId}/requests`)
  }
  listThreads() {
    return this.call<ChatThread[]>('/chats')
  }
  listMessages(shopId: string) {
    return this.call<ChatMessage[]>(`/shops/${shopId}/messages`)
  }
  sendMessage(shopId: string, text: string, requestId?: string) {
    return this.call<ChatMessage>(`/shops/${shopId}/messages`, {
      method: 'POST',
      body: JSON.stringify({ text, requestId }),
    })
  }
  async markRead(shopId: string) {
    await this.call<void>(`/shops/${shopId}/messages/read`, { method: 'POST' })
  }

  private save<T>(path: string, id: string | undefined, input: unknown) {
    return this.call<T>(id ? `${path}/${id}` : path, {
      method: id ? 'PUT' : 'POST',
      body: JSON.stringify(input),
    })
  }
  private async remove(path: string) {
    await this.call<void>(path, { method: 'DELETE' })
  }

  listPlaces(kind: PlaceKind) {
    return this.call<Place[]>(`/${kind}`)
  }
  savePlace(kind: PlaceKind, id: string | undefined, input: PlaceInput) {
    return this.save<Place>(`/${kind}`, id, input)
  }
  hidePlace(kind: PlaceKind, id: string) {
    return this.remove(`/${kind}/${id}`)
  }
  listVendors() {
    return this.call<DirVendor[]>('/vendors')
  }
  saveVendor(id: string | undefined, input: VendorInput) {
    return this.save<DirVendor>('/vendors', id, input)
  }
  hideVendor(id: string) {
    return this.remove(`/vendors/${id}`)
  }
  listTherapists() {
    return this.call<DirTherapist[]>('/therapists')
  }
  saveTherapist(id: string | undefined, input: TherapistInput) {
    return this.save<DirTherapist>('/therapists', id, input)
  }
  hideTherapist(id: string) {
    return this.remove(`/therapists/${id}`)
  }
  addReview(therapistId: string, input: ReviewInput) {
    return this.call<DirTherapist>(`/therapists/${therapistId}/reviews`, {
      method: 'POST',
      body: JSON.stringify(input),
    })
  }
  removeReview(therapistId: string, reviewId: string) {
    return this.remove(`/therapists/${therapistId}/reviews/${reviewId}`)
  }

  async reviewPassing(patientId: string) {
    await this.call(`/patients/${patientId}/review-passing`, { method: 'POST' })
  }
  async verifyPassing(patientId: string, verified: boolean, note?: string) {
    await this.call(`/patients/${patientId}/verify-passing`, {
      method: 'POST',
      body: JSON.stringify({ verified, note }),
    })
  }
  reversePassing(patientId: string, note: string) {
    return this.call<PassingReversal>(`/patients/${patientId}/reverse-passing`, {
      method: 'POST',
      body: JSON.stringify({ note }),
    })
  }
  async setCaseStep(patientId: string, step: CaseStepKey, done: boolean) {
    await this.call(`/patients/${patientId}/case`, {
      method: 'PATCH',
      body: JSON.stringify({ step, done }),
    })
  }
  summarize(requestId: string, lang: Lang) {
    return this.call<{ summary: string; source: 'ai' | 'rules' }>(`/requests/${requestId}/summary?lang=${lang}`)
  }
  listPartners() {
    return this.call<PartnerLogin[]>('/partners')
  }
  createPartner(input: { email: string; name: string; shopId: string; password: string }) {
    return this.call<PartnerLogin>('/partners', { method: 'POST', body: JSON.stringify(input) })
  }
  listOrganizations() {
    return this.call<Organization[]>('/organizations')
  }
  createOrganization(input: { name: string; kind: OrgKind }) {
    return this.call<Organization>('/organizations', { method: 'POST', body: JSON.stringify(input) })
  }
  async rotateOrgKey(id: string) {
    return (await this.call<{ apiKey: string }>(`/organizations/${id}/rotate-key`, { method: 'POST' })).apiKey
  }

  /** One WebSocket for the whole console; the server pushes
   * `{shopId, message}` and every listener re-reads. */
  subscribe(listener: () => void) {
    this.listeners.add(listener)
    if (!this.socket) {
      const ws = this.baseUrl.replace(/^http/, 'ws').replace(/\/$/, '')
      this.socket = new WebSocket(
        `${ws}/api/v1/admin/chat${this.token ? `?token=${this.token}` : ''}`,
      )
      this.socket.onmessage = () => this.listeners.forEach((l) => l())
    }
    return () => {
      this.listeners.delete(listener)
    }
  }
}
