import { ChatsCircle, Check, ClipboardText, PaperPlaneRight, Plus, SealCheck, SignOut, Storefront, Trash, X } from '@phosphor-icons/react'
import { useCallback, useEffect, useMemo, useState, type ReactNode } from 'react'
import { NavLink, Navigate, Route, Routes } from 'react-router-dom'
import { storedToken, useLang } from '../app/context'
import { fmtBaht, fmtDateTime } from '../app/format'
import { BrandMark } from '../components/Shell'
import { SignInPage } from '../pages/SignIn'
import { BilingualField, Field, TextInput } from '../components/form'
import { Card, EmptyState, SectionTitle, Skeleton, btnPrimary, btnSecondary } from '../components/ui'
import type { Bilingual } from '../data/types'
import { PartnerApi } from './api'
import { InsurerPortal } from './Insurer'

type Job = {
  id: string
  kind: string
  who: string
  status: 'pending' | 'accepted' | 'declined'
  note?: string | null
  createdAt?: string
  // Funeral jobs
  wishes?: Record<string, string>
  price?: number
  active?: boolean
  // Therapy jobs
  age?: number
  sessions?: number
  mode?: 'now' | 'after_passing'
  dates?: string[]
}

type Profile = {
  id: string
  kind: string
  name: Bilingual
  detail: Partial<Bilingual>
  price: number
  phone: string
  availability: string
  items: { name: string; price: number }[]
  verified: boolean
  reviews: { author: string; rating: number; text: string }[]
}

type Message = { id: string; from: 'admin' | 'shop'; text: string; at: string }

const partnerToken = storedToken('mitr_partner_token')

export function PartnerApp() {
  const [token, setToken] = useState<string | null>(partnerToken.read)
  const signOut = useCallback(() => {
    partnerToken.write(null)
    setToken(null)
  }, [])
  const api = useMemo(() => (token ? new PartnerApi(token, signOut) : null), [token, signOut])
  if (!api) {
    return (
      <SignInPage
        who="partner"
        onToken={(tok) => {
          partnerToken.write(tok)
          setToken(tok)
        }}
      />
    )
  }
  return <PartnerHome api={api} signOut={signOut} />
}

/** Insurers get their leads; shops and therapists their jobs. */
function PartnerHome({ api, signOut }: { api: PartnerApi; signOut: () => void }) {
  const [kind, setKind] = useState<string>()
  useEffect(() => {
    void api.call<{ kind: string }>('/me').then((p) => setKind(p.kind))
  }, [api])
  if (!kind) return <Skeleton rows={4} />
  if (kind === 'insurer') {
    return (
      <PartnerShell signOut={signOut} insurer>
        <InsurerPortal api={api} />
      </PartnerShell>
    )
  }
  return (
    <PartnerShell signOut={signOut}>
      <Routes>
        <Route path="jobs" element={<Jobs api={api} />} />
        <Route path="profile" element={<ProfileEditor api={api} />} />
        <Route path="messages" element={<Messages api={api} />} />
        <Route path="*" element={<Navigate to="/partner/jobs" replace />} />
      </Routes>
    </PartnerShell>
  )
}

function PartnerShell({ children, signOut, insurer = false }: { children: ReactNode; signOut: () => void; insurer?: boolean }) {
  const { t, lang, setLang } = useLang()
  const tabs = [
    { to: '/partner/jobs', label: t.pJobs, icon: ClipboardText },
    { to: '/partner/profile', label: t.pProfile, icon: Storefront },
    { to: '/partner/messages', label: t.pMessages, icon: ChatsCircle },
  ]
  return (
    <div className="min-h-[100dvh]">
      <header className="flex items-center gap-3 border-b border-line bg-white px-4 py-3 md:px-8">
        <BrandMark size={30} />
        <p className="text-lg font-semibold text-teal">
          {t.brand} <span className="font-normal text-muted">· {t.partnerPortal}</span>
        </p>
        <button
          type="button"
          onClick={() => setLang(lang === 'th' ? 'en' : 'th')}
          className="ml-auto rounded-full border border-line px-2.5 py-1 font-mono text-xs uppercase text-muted"
        >
          {lang === 'th' ? 'en' : 'th'}
        </button>
        <button type="button" onClick={signOut} className="rounded-lg p-2 text-muted hover:bg-sunken" aria-label={t.signOut}>
          <SignOut size={20} />
        </button>
      </header>
      <nav className="mx-auto flex max-w-3xl gap-1 px-4 pt-4 md:px-8">
        {(insurer ? [] : tabs).map(({ to, label, icon: Icon }) => (
          <NavLink
            key={to}
            to={to}
            className={({ isActive }) =>
              `flex items-center gap-1.5 rounded-xl px-3 py-2 text-sm font-medium transition ${
                isActive ? 'bg-sage text-teal-dark' : 'text-muted hover:bg-sunken'
              }`
            }
          >
            <Icon size={18} /> {label}
          </NavLink>
        ))}
      </nav>
      <main className="mx-auto max-w-3xl px-4 py-6 md:px-8">{children}</main>
    </div>
  )
}

/** Loads [path] from the partner API; `reload` fetches again. */
function useLoad<T>(api: PartnerApi, path: string) {
  const [value, setValue] = useState<{ data?: T; error?: string }>({})
  const [tick, setTick] = useState(0)
  useEffect(() => {
    let live = true
    api.call<T>(path).then(
      (data) => live && setValue({ data }),
      (e: Error) => live && setValue({ error: e.message }),
    )
    return () => {
      live = false
    }
  }, [api, path, tick])
  const reload = useCallback(() => setTick((n) => n + 1), [])
  return { ...value, reload }
}

function Jobs({ api }: { api: PartnerApi }) {
  const { t } = useLang()
  const jobs = useLoad<Job[]>(api, '/jobs')
  if (jobs.error) return <p className="text-danger">{jobs.error}</p>
  if (!jobs.data) return <Skeleton rows={3} />
  if (jobs.data.length === 0)
    return <EmptyState icon={<ClipboardText size={20} />} title={t.noJobs} hint={t.noJobsHint} />
  return (
    <ul className="space-y-3">
      {jobs.data.map((j) => (
        <li key={j.id}>
          <JobCard api={api} job={j} done={jobs.reload} />
        </li>
      ))}
    </ul>
  )
}

/** An ISO time as the value of a datetime-local input, in local time. */
function toLocalInput(iso: string) {
  const d = new Date(iso)
  const pad = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`
}

function JobCard({ api, job, done }: { api: PartnerApi; job: Job; done: () => void }) {
  const { t, lang } = useLang()
  const [note, setNote] = useState(job.note ?? '')
  // A therapist accepting confirms the first session; starts at the date asked for.
  const [when, setWhen] = useState(job.dates?.[0] ? toLocalInput(job.dates[0]) : '')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  const answer = async (status: 'accepted' | 'declined') => {
    setBusy(true)
    setError(undefined)
    try {
      await api.call(`/jobs/${encodeURIComponent(job.id)}/respond`, {
        method: 'POST',
        body: JSON.stringify({
          status,
          note,
          confirmedAt: status === 'accepted' && when ? new Date(when).toISOString() : undefined,
        }),
      })
      done()
    } catch (e) {
      setError((e as Error).message)
    } finally {
      setBusy(false)
    }
  }
  const therapy = job.kind === 'therapy'
  const tone = { pending: 'bg-peach-soft text-peach-ink', accepted: 'bg-sage text-teal-dark', declined: 'bg-sunken text-muted' }
  const answers = therapy ? t.therapistAnswer : t.partnerAnswer
  return (
    <Card>
      <div className="flex flex-wrap items-center gap-2">
        <span className={`rounded-full px-2.5 py-0.5 text-xs font-semibold ${tone[job.status]}`}>{answers[job.status]}</span>
        {!therapy && (
          <span className="text-xs font-medium text-muted">{job.active ? t.jobActive : t.jobPlanned}</span>
        )}
        {job.createdAt && <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(job.createdAt, lang)}</span>}
      </div>
      <h2 className="mt-3 text-lg font-semibold">
        {therapy ? t.forTherapy(job.who, job.age ?? 0) : t.jobFor(job.who)}
      </h2>
      {therapy ? (
        <p className="mt-1 text-sm text-muted">
          {t.sessions(job.sessions ?? 0)} · {job.mode === 'now' ? t.modeNow : t.modeAfter}
          {job.dates && job.dates.length > 0 && ` · ${job.dates.map((d) => fmtDateTime(d, lang)).join(', ')}`}
        </p>
      ) : (
        <>
          <p className="mt-1 text-sm text-muted">{t.shopKind[job.kind as keyof typeof t.shopKind]} · {fmtBaht(job.price ?? 0, t)}</p>
          {job.wishes && Object.keys(job.wishes).length > 0 && (
            <dl className="mt-3 grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 rounded-2xl bg-sage/60 p-3 text-sm">
              {Object.entries(job.wishes).map(([k, v]) => (
                <div key={k} className="contents">
                  <dt className="text-muted">{t.pref[k as keyof typeof t.pref] ?? t.tag[k] ?? k}</dt>
                  <dd>{t.prefValue[v] ?? t.tag[v] ?? v}</dd>
                </div>
              ))}
            </dl>
          )}
        </>
      )}
      <div className="mt-4 space-y-3 border-t border-line pt-4">
        <Field label={t.answerNote}>
          <TextInput value={note} onChange={setNote} label={t.answerNote} />
        </Field>
        {therapy && (
          <Field label={t.firstSession} hint={t.firstSessionHint}>
            <input
              type="datetime-local"
              value={when}
              onChange={(e) => setWhen(e.target.value)}
              aria-label={t.firstSession}
              className="h-11 rounded-xl border border-line bg-white px-3 text-[15px]"
            />
          </Field>
        )}
        <div className="flex flex-wrap items-center gap-2">
          <button type="button" disabled={busy} onClick={() => answer('accepted')} className={btnPrimary}>
            <Check size={18} weight="bold" /> {t.accept}
          </button>
          <button type="button" disabled={busy} onClick={() => answer('declined')} className={btnSecondary}>
            <X size={18} weight="bold" /> {t.decline}
          </button>
          {error && <span className="text-sm text-danger">{error}</span>}
        </div>
      </div>
    </Card>
  )
}

function ProfileEditor({ api }: { api: PartnerApi }) {
  const p = useLoad<Profile>(api, '/me')
  if (p.error) return <p className="text-danger">{p.error}</p>
  if (!p.data) return <Skeleton rows={3} />
  return <ProfileForm key={p.data.id} api={api} profile={p.data} />
}

function ProfileForm({ api, profile }: { api: PartnerApi; profile: Profile }) {
  const { t, lang } = useLang()
  const [detailTh, setDetailTh] = useState(profile.detail.th ?? '')
  const [detailEn, setDetailEn] = useState(profile.detail.en ?? '')
  const [price, setPrice] = useState(String(profile.price))
  const [phone, setPhone] = useState(profile.phone)
  const [availability, setAvailability] = useState(profile.availability)
  const [items, setItems] = useState(profile.items.map((i) => ({ name: i.name, price: String(i.price) })))
  const [message, setMessage] = useState<{ ok: boolean; text: string }>()
  const [busy, setBusy] = useState(false)
  const therapist = profile.kind === 'therapist'

  const save = async () => {
    const amount = Number(price)
    const lines = items.filter((i) => i.name.trim())
    if (!(amount >= 0) || lines.some((i) => !(Number(i.price) >= 0))) {
      setMessage({ ok: false, text: t.errNumber })
      return
    }
    setBusy(true)
    try {
      await api.call('/me', {
        method: 'PUT',
        body: JSON.stringify({
          detailTh,
          detailEn,
          price: amount,
          phone,
          availability,
          items: lines.map((i) => ({ name: i.name.trim(), price: Number(i.price) })),
        }),
      })
      setMessage({ ok: true, text: t.saved })
    } catch (e) {
      setMessage({ ok: false, text: t.saveFailed((e as Error).message) })
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="space-y-4">
      <Card>
        <div className="flex items-center gap-2">
          <h1 className="text-2xl font-semibold tracking-tight">{lang === 'en' ? profile.name.en || profile.name.th : profile.name.th}</h1>
          {profile.verified && (
            <span className="inline-flex items-center gap-1 rounded-full bg-sage px-2.5 py-0.5 text-xs font-semibold text-teal-dark">
              <SealCheck size={14} weight="fill" /> {t.verifiedPartner}
            </span>
          )}
        </div>
        <form
          className="mt-5 space-y-5"
          onSubmit={(e) => {
            e.preventDefault()
            void save()
          }}
        >
          <BilingualField label={therapist ? t.fBio : t.fDetail} th={detailTh} en={detailEn} onTh={setDetailTh} onEn={setDetailEn} multiline />
          <div className="grid gap-5 sm:grid-cols-2">
            <Field label={therapist ? t.fPricePerSession : t.fPrice}>
              <TextInput value={price} onChange={setPrice} label={t.fPrice} inputMode="decimal" />
            </Field>
            <Field label={t.fPhone}>
              <TextInput value={phone} onChange={setPhone} label={t.fPhone} inputMode="tel" />
            </Field>
          </div>
          <Field label={t.availability}>
            <TextInput value={availability} onChange={setAvailability} label={t.availability} />
          </Field>
          {!therapist && (
            <Field label={t.packageItems}>
              <div className="space-y-2">
                {items.map((it, i) => (
                  <div key={i} className="grid grid-cols-[1fr_120px_auto] gap-2">
                    <TextInput
                      value={it.name}
                      onChange={(v) => setItems(items.map((x, j) => (j === i ? { ...x, name: v } : x)))}
                      label={t.itemName}
                      placeholder={t.itemName}
                    />
                    <TextInput
                      value={it.price}
                      onChange={(v) => setItems(items.map((x, j) => (j === i ? { ...x, price: v } : x)))}
                      label={t.itemPrice}
                      placeholder={t.itemPrice}
                      inputMode="decimal"
                    />
                    <button
                      type="button"
                      onClick={() => setItems(items.filter((_, j) => j !== i))}
                      className="rounded-lg p-2 text-muted hover:bg-sunken hover:text-danger"
                      aria-label={t.remove}
                    >
                      <Trash size={16} />
                    </button>
                  </div>
                ))}
                <button type="button" onClick={() => setItems([...items, { name: '', price: '' }])} className={btnSecondary}>
                  <Plus size={16} weight="bold" /> {t.addItem}
                </button>
              </div>
            </Field>
          )}
          <div className="flex items-center gap-2 border-t border-line pt-4">
            <button type="submit" disabled={busy} className={btnPrimary}>
              {busy ? t.saving : t.save}
            </button>
            {message && (
              <span role="status" className={`text-sm font-medium ${message.ok ? 'text-teal' : 'text-danger'}`}>
                {message.text}
              </span>
            )}
          </div>
        </form>
      </Card>
      {therapist && profile.reviews.length > 0 && (
        <Card>
          <SectionTitle>{t.reviews}</SectionTitle>
          <ul className="divide-y divide-line">
            {profile.reviews.map((r, i) => (
              <li key={i} className="py-2.5 text-sm">
                <span className="font-medium">{r.author}</span> <span className="font-mono text-peach-ink">★ {r.rating}</span>
                <p className="text-muted">{r.text}</p>
              </li>
            ))}
          </ul>
        </Card>
      )}
    </div>
  )
}

function Messages({ api }: { api: PartnerApi }) {
  const { t, lang } = useLang()
  const msgs = useLoad<Message[]>(api, '/messages')
  const [text, setText] = useState('')
  const [busy, setBusy] = useState(false)
  // No socket for partners yet; check for replies every 15 seconds.
  useEffect(() => {
    const id = setInterval(msgs.reload, 15000)
    return () => clearInterval(id)
  }, [msgs.reload])
  const send = async () => {
    if (!text.trim()) return
    setBusy(true)
    try {
      await api.call('/messages', { method: 'POST', body: JSON.stringify({ text }) })
      setText('')
      msgs.reload()
    } finally {
      setBusy(false)
    }
  }
  return (
    <Card className="flex flex-col">
      <div className="max-h-[60dvh] min-h-48 space-y-2 overflow-y-auto">
        {!msgs.data ? (
          <Skeleton rows={2} />
        ) : msgs.data.length === 0 ? (
          <p className="text-sm text-muted">{t.noThreads}</p>
        ) : (
          msgs.data.map((m) => (
            <div key={m.id} className={`flex ${m.from === 'shop' ? 'justify-end' : ''}`}>
              <div
                className={`max-w-[80%] rounded-2xl px-3.5 py-2 text-[15px] ${
                  m.from === 'shop' ? 'bg-teal text-white' : 'bg-sunken text-ink'
                }`}
              >
                {m.text}
                <span className={`mt-0.5 block text-[11px] ${m.from === 'shop' ? 'text-white/70' : 'text-muted'}`}>
                  {fmtDateTime(m.at, lang)}
                </span>
              </div>
            </div>
          ))
        )}
      </div>
      <form
        className="mt-4 flex gap-2 border-t border-line pt-4"
        onSubmit={(e) => {
          e.preventDefault()
          void send()
        }}
      >
        <div className="flex-1">
          <TextInput value={text} onChange={setText} label={t.typeMessage} placeholder={t.typeMessage} />
        </div>
        <button type="submit" disabled={busy || !text.trim()} className={btnPrimary} aria-label={t.send}>
          <PaperPlaneRight size={18} weight="fill" />
        </button>
      </form>
    </Card>
  )
}
