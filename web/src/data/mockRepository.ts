import { matches, type AdminRepository } from './repository'
import { seedState, type SeedState } from './seed'
import type {
  ChatMessage,
  ChatThread,
  RequestQuery,
  RequestView,
  Shop,
  ShopKind,
  ShopQuery,
} from './types'

export const storageKey = 'mitr_admin_v3'

const replies: Record<ShopKind, string[]> = {
  temple: [
    'รับทราบค่ะ จะเตรียมสถานที่ให้ตามวันเวลาที่แจ้ง',
    'ได้ค่ะ รบกวนแจ้งจำนวนผู้มาร่วมพิธีโดยประมาณด้วยนะคะ',
  ],
  coffin: [
    'รับทราบครับ รถรับศพพร้อมออกภายใน 1 ชั่วโมงหลังครอบครัวยืนยัน',
    'ได้ครับ ขอเบอร์ญาติที่ติดต่อได้ตอนรับศพด้วยครับ',
  ],
  flower: [
    'ได้ค่ะ จะจัดดอกไม้โทนขาวตามแพ็กเกจ ส่งถึงศาลาก่อน 16:00',
    'รับทราบค่ะ ต้องการเขียนชื่อบนพวงหรีดว่าอะไรคะ',
  ],
  food: [
    'รับทราบครับ ยืนยันอาหาร 3 คืน ประมาณ 150 ท่าน',
    'ได้ครับ มีแขกที่ทานมังสวิรัติไหมครับ',
  ],
  therapist: [
    'รับทราบค่ะ จะติดต่อครอบครัวเพื่อนัดครั้งแรกภายในสัปดาห์นี้',
    'ได้ค่ะ ขอเบอร์ผู้ปกครองที่ติดต่อสะดวกด้วยนะคะ',
  ],
}

type Options = {
  storage?: Storage | null
  /** Shop reply delay in ms; tests pass 0. */
  replyDelay?: () => number
  now?: () => Date
}

/** Offline repository: seeded data kept in localStorage. */
export class MockRepository implements AdminRepository {
  private state: SeedState
  private listeners = new Set<() => void>()
  private storage: Storage | null
  private replyDelay: () => number
  private now: () => Date

  constructor(opts: Options = {}) {
    this.storage = opts.storage === undefined ? globalThis.localStorage ?? null : opts.storage
    this.replyDelay = opts.replyDelay ?? (() => 1200 + Math.random() * 1600)
    this.now = opts.now ?? (() => new Date())
    this.state = this.load()
  }

  private load(): SeedState {
    const raw = this.storage?.getItem(storageKey)
    if (raw) {
      try {
        return JSON.parse(raw) as SeedState
      } catch {
        // Corrupt demo data: reseed.
      }
    }
    return seedState(this.now())
  }

  private save() {
    this.storage?.setItem(storageKey, JSON.stringify(this.state))
    this.listeners.forEach((l) => l())
  }

  private nextId(prefix: string) {
    this.state.counter += 1
    return `${prefix}-${String(this.state.counter).padStart(4, '0')}`
  }

  reset() {
    this.state = seedState(this.now())
    this.save()
  }

  private view(id: string): RequestView | undefined {
    const r = this.state.requests.find((x) => x.id === id)
    const patient = r && this.state.patients.find((p) => p.id === r.patientId)
    if (!r || !patient) return undefined
    const order =
      r.kind === 'funeral_order' || r.kind === 'passing'
        ? this.state.orders.find((o) => o.patientId === r.patientId)
        : undefined
    return { ...r, patient, order }
  }

  async listRequests({ q, kind, status }: RequestQuery) {
    const rank = (r: RequestView) =>
      (r.status === 'done' ? 2 : 0) + (r.kind === 'passing' ? 0 : 1)
    return this.state.requests
      .map((r) => this.view(r.id)!)
      .filter(
        (r) =>
          (!kind || r.kind === kind) &&
          (!status || r.status === status) &&
          matches(q, r.patient.name.th, r.patient.name.en),
      )
      .sort((a, b) => rank(a) - rank(b) || b.createdAt.localeCompare(a.createdAt))
  }

  async getRequest(id: string) {
    return this.view(id)
  }

  async updateRequest(id: string, patch: { status?: RequestView['status']; note?: string }) {
    const i = this.state.requests.findIndex((r) => r.id === id)
    if (i < 0) throw new Error(`Request not found: ${id}`)
    this.state.requests[i] = { ...this.state.requests[i], ...patch }
    this.save()
    return this.state.requests[i]
  }

  async listShops({ q, kind }: ShopQuery) {
    return this.state.shops.filter(
      (s) =>
        (!kind || s.kind === kind) &&
        matches(q, s.name.th, s.name.en, s.area.th, s.area.en),
    )
  }

  async getShop(id: string): Promise<Shop | undefined> {
    return this.state.shops.find((s) => s.id === id)
  }

  async requestsForShop(shopId: string) {
    const patients = new Set(
      this.state.orders
        .filter((o) => Object.values(o.picks).includes(shopId))
        .map((o) => o.patientId),
    )
    return (await this.listRequests({})).filter(
      (r) =>
        (r.kind === 'funeral_order' && patients.has(r.patientId)) ||
        r.therapy?.therapistId === shopId,
    )
  }

  async listThreads(): Promise<ChatThread[]> {
    return this.state.shops
      .map((shop) => {
        const msgs = this.state.messages.filter((m) => m.shopId === shop.id)
        const readAt = msgs.findIndex((m) => m.id === this.state.readUpTo[shop.id])
        const unread = msgs.slice(readAt + 1).filter((m) => m.from === 'shop').length
        return { shop, last: msgs.at(-1), unread }
      })
      .filter((t) => t.last)
      .sort((a, b) => b.last!.at.localeCompare(a.last!.at))
  }

  async listMessages(shopId: string) {
    return this.state.messages.filter((m) => m.shopId === shopId)
  }

  async markRead(shopId: string) {
    const last = this.state.messages.filter((m) => m.shopId === shopId).at(-1)
    if (last && this.state.readUpTo[shopId] !== last.id) {
      this.state.readUpTo[shopId] = last.id
      this.save()
    }
  }

  async sendMessage(shopId: string, text: string, requestId?: string) {
    const shop = this.state.shops.find((s) => s.id === shopId)
    if (!shop) throw new Error(`Shop not found: ${shopId}`)
    const msg: ChatMessage = {
      id: this.nextId('msg'),
      shopId,
      from: 'admin',
      text: text.trim(),
      at: this.now().toISOString(),
      requestId,
    }
    this.state.messages.push(msg)
    this.state.readUpTo[shopId] = msg.id
    this.save()
    // DEMO: the shop answers on its own after a moment.
    setTimeout(() => {
      const options = replies[shop.kind]
      const sent = this.state.messages.filter((m) => m.shopId === shopId && m.from === 'shop')
      this.state.messages.push({
        id: this.nextId('msg'),
        shopId,
        from: 'shop',
        text: options[sent.length % options.length],
        at: this.now().toISOString(),
      })
      this.save()
    }, this.replyDelay())
    return msg
  }

  subscribe(listener: () => void) {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }
}
