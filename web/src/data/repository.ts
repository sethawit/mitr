import type {
  AdminRequest,
  ChatMessage,
  ChatThread,
  Lang,
  RequestQuery,
  RequestStatus,
  RequestView,
  Shop,
  ShopQuery,
} from './types'

/** Everything the admin console reads and writes. Mock and FastAPI
 * implementations are swapped by `VITE_API_MODE`. */
export interface AdminRepository {
  listRequests(query: RequestQuery): Promise<RequestView[]>
  getRequest(id: string): Promise<RequestView | undefined>
  updateRequest(
    id: string,
    patch: { status?: RequestStatus; note?: string },
  ): Promise<AdminRequest>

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

  /** Called when anything changes (a new shop reply, a status update). */
  subscribe(listener: () => void): () => void
}

/** Lower-case, no spaces, no "คุณ" honorific, so "สมศรี" or "somsri jai"
 * both find "คุณสมศรี ใจดี". */
export const normalize = (s: string) =>
  s.toLowerCase().replace(/คุณ/g, '').replace(/[\s.()-]/g, '')

export const matches = (q: string | undefined, ...texts: (string | undefined)[]) =>
  !q?.trim() || texts.some((t) => t && normalize(t).includes(normalize(q)))

export type { Lang }
