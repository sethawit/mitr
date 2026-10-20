import { apiBase } from '../app/context'

/** The partner API (`/api/v1/partner`), signed in as one shop, therapist or insurer. */
export class PartnerApi {
  private token: string
  private onUnauthorized: () => void

  constructor(token: string, onUnauthorized: () => void) {
    this.token = token
    this.onUnauthorized = onUnauthorized
  }

  async call<T>(path: string, init: RequestInit = {}): Promise<T> {
    const res = await fetch(`${apiBase}/api/v1/partner${path}`, {
      ...init,
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${this.token}` },
    })
    if (res.status === 401) this.onUnauthorized()
    if (!res.ok) throw new Error((await res.json().catch(() => ({}))).detail ?? `HTTP ${res.status}`)
    return res.json()
  }
}
