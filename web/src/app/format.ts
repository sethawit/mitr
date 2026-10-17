import type { Lang } from '../data/types'
import type { Strings } from '../i18n/strings'

const thMonths = ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', 'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.']
const enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']

/** Bangkok time (UTC+7, no DST). */
const bkk = (iso: string) => new Date(new Date(iso).getTime() + 7 * 3600_000)

const hm = (d: Date) =>
  `${String(d.getUTCHours()).padStart(2, '0')}:${String(d.getUTCMinutes()).padStart(2, '0')}`

/** TH: 17 ต.ค. 2569 09:30 (Buddhist year). EN: 17 Oct 2026, 09:30. */
export function fmtDateTime(iso: string, lang: Lang) {
  const d = bkk(iso)
  return lang === 'en'
    ? `${d.getUTCDate()} ${enMonths[d.getUTCMonth()]} ${d.getUTCFullYear()}, ${hm(d)}`
    : `${d.getUTCDate()} ${thMonths[d.getUTCMonth()]} ${d.getUTCFullYear() + 543} ${hm(d)} น.`
}

export const fmtTime = (iso: string) => hm(bkk(iso))

export function timeAgo(iso: string, t: Strings, now = Date.now()) {
  const min = Math.floor((now - new Date(iso).getTime()) / 60_000)
  if (min < 1) return t.justNow
  if (min < 60) return t.minutesAgo(min)
  if (min < 60 * 24) return t.hoursAgo(Math.floor(min / 60))
  return t.daysAgo(Math.floor(min / 1440))
}

export const fmtBaht = (n: number, t: Strings) => t.baht(n.toLocaleString('en-US'))

/** `tel:` link from a display number like "02-418-5530 (DEMO)". */
export const telHref = (phone: string) => `tel:${phone.replace(/[^\d+]/g, '')}`
