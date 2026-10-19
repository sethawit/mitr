import type { Bilingual, FuneralKind } from '../data/types'

/** Reads "13.7563, 100.5018" or a Google Maps link (…@13.75,100.50… or
 * …q=13.75,100.50…). Null when there is no valid pair. */
export function parseLocation(text: string): { lat: number; lng: number } | null {
  const m = text.match(/(-?\d{1,3}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)/)
  if (!m) return null
  const lat = Number(m[1])
  const lng = Number(m[2])
  if (Math.abs(lat) > 90 || Math.abs(lng) > 180) return null
  return { lat, lng }
}

export const fmtLocation = (lat: number, lng: number) => `${lat}, ${lng}`

export const mapUrl = (lat: number, lng: number) => `https://www.google.com/maps?q=${lat},${lng}`

/** Tags the funeral matching reads, per kind; `budget` and `premium` fit all. */
export const vendorTags: Record<FuneralKind, string[]> = {
  temple: ['buddhist', 'christian', 'muslim'],
  coffin: ['simple', 'carved'],
  flower: ['white', 'colourful'],
  food: ['thai', 'halal', 'vegetarian'],
}
export const priceTags = ['budget', 'premium']

/** Thai and English, as typed; English left out when empty. */
export function bilingual(th: string, en: string): Bilingual {
  const t = th.trim()
  const e = en.trim()
  return e ? { th: t, en: e } : { th: t }
}

/** One item per line, Thai and English side by side; the English list may
 * be shorter. Blank Thai lines are dropped. */
export function linesToList(th: string, en: string): Bilingual[] {
  const ths = th.split('\n')
  const ens = en.split('\n')
  return ths
    .map((line, i) => bilingual(line, ens.at(i) ?? ''))
    .filter((b) => b.th !== '')
}

export function listToLines(list: Bilingual[]): { th: string; en: string } {
  return {
    th: list.map((b) => b.th).join('\n'),
    en: list.map((b) => b.en ?? '').join('\n').replace(/\n+$/, ''),
  }
}

export const toNumber = (text: string) => (text.trim() === '' ? NaN : Number(text))
