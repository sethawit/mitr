import type { ErrorEvent } from '@sentry/react'
import { describe, expect, it } from 'vitest'
import { scrub } from './errors'

describe('scrub', () => {
  it('keeps the stack and the page path, nothing personal', () => {
    const event = {
      type: undefined,
      exception: { values: [{ type: 'TypeError' }] },
      request: {
        url: 'https://console.mitr.example/memorial/somsri-1234?ref=line',
        headers: { Authorization: 'Bearer secret' },
        cookies: { s: '1' },
      },
      user: { email: 'staff@mitr.example' },
      breadcrumbs: [{ message: 'สมศรี ใจดี' }],
    } as ErrorEvent
    expect(scrub(event)).toEqual({
      type: undefined,
      exception: { values: [{ type: 'TypeError' }] },
      request: { url: 'https://console.mitr.example/memorial/:slug' },
    })
  })
})
