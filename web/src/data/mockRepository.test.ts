import { afterEach, describe, expect, it, vi } from 'vitest'
import { MockRepository, storageKey } from './mockRepository'

class MemoryStorage {
  private m = new Map<string, string>()
  getItem = (k: string) => this.m.get(k) ?? null
  setItem = (k: string, v: string) => void this.m.set(k, v)
  removeItem = (k: string) => void this.m.delete(k)
  clear = () => this.m.clear()
  key = () => null
  get length() {
    return this.m.size
  }
}

const make = (storage = new MemoryStorage() as unknown as Storage) =>
  new MockRepository({ storage, replyDelay: () => 1000 })

afterEach(() => vi.useRealTimers())

describe('requests', () => {
  it('finds a patient by partial Thai or English name, ignoring "คุณ" and spaces', async () => {
    const repo = make()
    for (const q of ['สมศรี', 'คุณสมศรี ใจดี', 'somsri', 'SOMSRI JAI']) {
      const rows = await repo.listRequests({ q })
      expect(rows.map((r) => r.patient.id), q).toEqual(['pt-001'])
    }
    expect(await repo.listRequests({ q: 'nobody' })).toEqual([])
  })

  it('puts open passing notices first and finished requests last', async () => {
    const rows = await make().listRequests({})
    expect(rows[0].kind).toBe('passing')
    expect(rows[0].status).toBe('new')
    expect(rows.at(-1)!.status).toBe('done')
  })

  it('filters by kind and status', async () => {
    const repo = make()
    const orders = await repo.listRequests({ kind: 'funeral_order' })
    expect(orders.length).toBeGreaterThan(0)
    expect(orders.every((r) => r.kind === 'funeral_order' && r.order)).toBe(true)
    const done = await repo.listRequests({ status: 'done' })
    expect(done.every((r) => r.status === 'done')).toBe(true)
  })

  it('status and note changes persist across reloads and notify listeners', async () => {
    const storage = new MemoryStorage() as unknown as Storage
    const repo = make(storage)
    const listener = vi.fn()
    repo.subscribe(listener)
    await repo.updateRequest('req-001', { status: 'in_progress', note: 'โทรหาภรรยาแล้ว' })
    expect(listener).toHaveBeenCalled()
    const again = await make(storage).getRequest('req-001')
    expect(again?.status).toBe('in_progress')
    expect(again?.note).toBe('โทรหาภรรยาแล้ว')
    expect(storage.getItem(storageKey)).toContain('โทรหาภรรยาแล้ว')
  })

  it('filters therapy bookings and links them to the therapist', async () => {
    const repo = make()
    const therapy = await repo.listRequests({ kind: 'therapy' })
    expect(therapy.map((r) => r.id).sort()).toEqual(['req-008', 'req-009'])
    expect((await repo.requestsForShop('th-01')).map((r) => r.id)).toEqual(['req-008'])
    expect((await repo.listShops({ kind: 'therapist' })).length).toBe(3)
  })

  it('links shops to the funerals that picked them', async () => {
    const rows = await make().requestsForShop('cf-01')
    expect(rows.map((r) => r.patient.id)).toEqual(['pt-001'])
  })
})

describe('shops', () => {
  it('searches by name or area in either language', async () => {
    const repo = make()
    expect((await repo.listShops({ q: 'มัสยิด' })).map((s) => s.id)).toEqual(['tp-06'])
    expect((await repo.listShops({ q: 'bang kapi', kind: 'food' })).map((s) => s.id)).toEqual(['fd-03'])
    expect((await repo.listShops({ kind: 'coffin' })).length).toBe(3)
  })
})

describe('chat', () => {
  it('stores the admin message, then the shop replies and the thread shows unread', async () => {
    vi.useFakeTimers()
    const repo = make()
    const listener = vi.fn()
    repo.subscribe(listener)
    await repo.sendMessage('fl-01', 'ขอพวงหรีดเพิ่ม 2 พวงได้ไหมคะ', 'req-002')
    let msgs = await repo.listMessages('fl-01')
    expect(msgs).toHaveLength(1)
    expect(msgs[0]).toMatchObject({ from: 'admin', requestId: 'req-002' })
    expect((await repo.listThreads()).find((x) => x.shop.id === 'fl-01')?.unread).toBe(0)

    vi.advanceTimersByTime(1000)
    msgs = await repo.listMessages('fl-01')
    expect(msgs.map((m) => m.from)).toEqual(['admin', 'shop'])
    expect(listener).toHaveBeenCalledTimes(2)
    const thread = (await repo.listThreads()).find((x) => x.shop.id === 'fl-01')
    expect(thread?.unread).toBe(1)
    expect((await repo.listThreads())[0].shop.id).toBe('fl-01')

    await repo.markRead('fl-01')
    expect((await repo.listThreads()).find((x) => x.shop.id === 'fl-01')?.unread).toBe(0)
  })
})
