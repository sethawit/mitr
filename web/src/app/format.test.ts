import { describe, expect, it } from 'vitest'
import { strings } from '../i18n/strings'
import { fmtDateTime, telHref, timeAgo } from './format'

describe('format', () => {
  const iso = '2026-10-17T02:30:00Z'

  it('shows Bangkok time with the Buddhist year in Thai', () => {
    expect(fmtDateTime(iso, 'th')).toBe('17 ต.ค. 2569 09:30 น.')
    expect(fmtDateTime(iso, 'en')).toBe('17 Oct 2026, 09:30')
  })

  it('counts minutes, hours and days ago', () => {
    const now = new Date(iso).getTime()
    expect(timeAgo(iso, strings.en, now)).toBe(strings.en.justNow)
    expect(timeAgo(iso, strings.en, now + 5 * 60_000)).toBe(strings.en.minutesAgo(5))
    expect(timeAgo(iso, strings.en, now + 3 * 3600_000)).toBe(strings.en.hoursAgo(3))
    expect(timeAgo(iso, strings.en, now + 2 * 86400_000)).toBe(strings.en.daysAgo(2))
  })

  it('keeps only digits and + in tel: links', () => {
    expect(telHref('02-418-5530')).toBe('tel:024185530')
  })
})
