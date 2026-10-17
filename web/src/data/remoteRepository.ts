import type { AdminRepository } from './repository'
import type {
  AdminRequest,
  ChatMessage,
  ChatThread,
  RequestQuery,
  RequestView,
  Shop,
  ShopQuery,
} from './types'

/**
 * FastAPI implementation of the PROPOSED admin contract (see README). None
 * of these endpoints exist yet; adjust paths here once the teammate's
 * OpenAPI spec lands.
 */
export class RemoteRepository implements AdminRepository {
  private listeners = new Set<() => void>()
  private socket?: WebSocket
  private baseUrl: string
  private token?: string

  constructor(baseUrl: string, token?: string) {
    this.baseUrl = baseUrl
    this.token = token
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

  listRequests(q: RequestQuery) {
    return this.call<RequestView[]>(`/requests${this.qs(q)}`)
  }
  getRequest(id: string) {
    return this.call<RequestView>(`/requests/${id}`)
  }
  updateRequest(id: string, patch: Partial<Pick<AdminRequest, 'status' | 'note'>>) {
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
