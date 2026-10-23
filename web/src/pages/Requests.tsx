import { Phone, Tray, CheckCircle, ArrowCounterClockwise, Play, ArrowRight, Warning, ShieldCheck, Sparkle, XCircle } from '@phosphor-icons/react'
import { motion } from 'motion/react'
import { useState } from 'react'
import { Link, useParams, useSearchParams } from 'react-router-dom'
import { useApp, useData } from '../app/context'
import { fmtBaht, fmtDateTime, telHref, timeAgo } from '../app/format'
import {
  Async,
  BackLink,
  Card,
  Chips,
  EmptyState,
  KindBadge,
  SearchBox,
  SectionTitle,
  StatusDot,
  btnPrimary,
  btnSecondary,
} from '../components/ui'
import { SplitView } from '../components/Shell'
import {
  pick,
  requestKinds,
  requestStatuses,
  funeralKinds,
  type RequestKind,
  type RequestStatus,
  type CaseStepKey,
  type PartnerAnswer,
  type RequestView,
  type Shop,
  type PassingReversal,
} from '../data/types'

export function RequestsPage() {
  const { id } = useParams()
  const { t, lang } = useApp()
  // Filters live in the URL so a link or reload keeps them.
  const [params, setParams] = useSearchParams()
  const q = params.get('q') ?? ''
  const kind = (params.get('kind') as RequestKind | null) ?? undefined
  const status = (params.get('status') as RequestStatus | null) ?? undefined
  const mine = params.get('mine') === '1'
  const set = (key: string, value: string | undefined) => {
    const next = new URLSearchParams(params)
    if (value) next.set(key, value)
    else next.delete(key)
    setParams(next, { replace: true })
  }

  const list = useData((repo) => repo.listRequests({ q, kind, status, mine }), [q, kind, status, mine])
  const query = params.toString() ? `?${params}` : ''

  return (
    <SplitView
      showDetail={!!id}
      list={
        <div className="space-y-3">
          <h1 className="text-2xl font-semibold tracking-tight">{t.requestsTitle}</h1>
          <SearchBox value={q} onChange={(v) => set('q', v)} placeholder={t.searchPatient} label={t.searchPatient} />
          <Chips
            label="kind"
            allLabel={t.all}
            value={kind}
            onChange={(v) => set('kind', v)}
            options={requestKinds.map((k) => ({ value: k, label: t.kind[k] }))}
          />
          <Chips
            label="assignee"
            allLabel={t.all}
            value={mine ? 'mine' : undefined}
            onChange={(v) => set('mine', v ? '1' : undefined)}
            options={[{ value: 'mine' as const, label: t.assignedToMe }]}
          />
          <Chips
            label="status"
            allLabel={t.all}
            value={status}
            onChange={(v) => set('status', v)}
            options={requestStatuses.map((s) => ({ value: s, label: t.status[s] }))}
          />
          <Async value={list}>
            {(rows) =>
              rows.length === 0 ? (
                <EmptyState
                  icon={<Tray size={20} />}
                  title={t.noRequests}
                  hint={t.noRequestsHint}
                  action={
                    <button type="button" className={btnSecondary} onClick={() => setParams({})}>
                      {t.clearFilters}
                    </button>
                  }
                />
              ) : (
                <>
                  <p className="font-mono text-xs text-muted">{t.requestsCount(rows.length)}</p>
                  <ul className="space-y-2">
                    {rows.map((r, i) => (
                      <motion.li
                        key={r.id}
                        initial={{ opacity: 0, y: 6 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ type: 'spring', stiffness: 220, damping: 26, delay: i * 0.03 }}
                      >
                        <Link
                          to={`/requests/${r.id}${query}`}
                          data-testid={`request-${r.id}`}
                          className={`block rounded-2xl border p-3.5 transition active:scale-[0.99] ${
                            r.id === id
                              ? 'border-teal bg-sage/50'
                              : 'border-line bg-white hover:border-faint'
                          }`}
                        >
                          <div className="flex items-start justify-between gap-3">
                            <p className="font-semibold">{pick(r.patient.name, lang)}</p>
                            <span className="shrink-0 font-mono text-xs text-muted">
                              {timeAgo(r.createdAt, t)}
                            </span>
                          </div>
                          <div className="mt-2 flex flex-wrap items-center gap-x-3 gap-y-1">
                            {r.urgent && <UrgentBadge />}
                            <KindBadge kind={r.kind} />
                            <StatusDot status={r.status} />
                          </div>
                        </Link>
                      </motion.li>
                    ))}
                  </ul>
                </>
              )
            }
          </Async>
        </div>
      }
      detail={
        id ? (
          <RequestDetail id={id} back={`/requests${query}`} />
        ) : (
          <div className="sticky top-6">
            <EmptyState icon={<Tray size={20} />} title={t.pickRequest} />
          </div>
        )
      }
    />
  )
}

function RequestDetail({ id, back }: { id: string; back: string }) {
  const { t } = useApp()
  const value = useData((repo) => repo.getRequest(id), [id])
  return (
    <div>
      <BackLink to={back} />
      <Async value={value} rows={3}>
        {(r) => (r ? <DetailBody key={r.id} r={r} /> : <EmptyState icon={<Tray size={20} />} title={t.noRequests} />)}
      </Async>
    </div>
  )
}

function DetailBody({ r }: { r: RequestView }) {
  const { t, lang, repo } = useApp()
  const [note, setNote] = useState(r.note ?? '')
  const [savedAt, setSavedAt] = useState(0)

  const setStatus = (status: RequestStatus) => repo.updateRequest(r.id, { status })
  const me = useData((x) => x.whoAmI(), [])
  const staff = useData((x) => (me.state === 'ready' && me.data.role === 'admin' ? x.listStaff() : Promise.resolve([])), [me.state])
  const [assigned, setAssigned] = useState(r.assignedTo ?? null)
  const [reversal, setReversal] = useState<PassingReversal>()
  const assign = async (assignee: string) => {
    const updated = await repo.updateRequest(r.id, { assignee })
    setAssigned(updated.assignedTo ?? null)
  }
  const saveNote = async () => {
    await repo.updateRequest(r.id, { note })
    setSavedAt(Date.now())
  }

  return (
    <div className="space-y-4">
      <Card>
        <div className="flex flex-wrap items-center gap-3">
          {r.urgent && <UrgentBadge />}
          <KindBadge kind={r.kind} />
          <StatusDot status={r.status} />
          <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(r.createdAt, lang)}</span>
        </div>
        <h2 className="mt-4 text-2xl font-semibold tracking-tight">{pick(r.patient.name, lang)}</h2>
        <p className="text-sm text-muted">
          {r.patient.age ? t.age(r.patient.age) : t.noAge} · {r.patient.id}
          {r.from && (
            <>
              {' '}
              · {t.from} {r.from}
            </>
          )}
        </p>
        <div className="mt-4 flex flex-wrap items-center gap-2 text-sm">
          <span className="text-muted">{t.assignedTo}</span>
          <span className="font-medium">{assigned?.name ?? t.unassigned}</span>
          {me.state === 'ready' && assigned?.id !== me.data.id && (
            <button type="button" className={btnSecondary} onClick={() => void assign(me.data.id)}>
              {t.takeIt}
            </button>
          )}
          {me.state === 'ready' && assigned?.id === me.data.id && (
            <button type="button" className={btnSecondary} onClick={() => void assign('')}>
              {t.release}
            </button>
          )}
          {staff.state === 'ready' && staff.data.length > 0 && (
            <select
              aria-label={t.assignTo}
              className="rounded-xl border border-line bg-white px-3 py-2"
              value={assigned?.id ?? ''}
              onChange={(e) => void assign(e.target.value)}
            >
              <option value="">{t.unassigned}</option>
              {staff.data.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name}
                </option>
              ))}
            </select>
          )}
        </div>
        <div className="mt-5 flex flex-wrap gap-2">
          {r.status === 'new' && (
            <button type="button" className={btnPrimary} onClick={() => setStatus('in_progress')}>
              <Play size={16} weight="fill" /> {t.start}
            </button>
          )}
          {r.status !== 'done' && (
            <button type="button" className={r.status === 'new' ? btnSecondary : btnPrimary} onClick={() => setStatus('done')}>
              <CheckCircle size={16} weight="bold" /> {t.markDone}
            </button>
          )}
          {r.status === 'done' && (
            <button type="button" className={btnSecondary} onClick={() => setStatus('in_progress')}>
              <ArrowCounterClockwise size={16} weight="bold" /> {t.reopen}
            </button>
          )}
        </div>
      </Card>

      {r.case && r.case.passingStatus !== 'none' && (
        <CaseCard r={r} isAdmin={me.state === 'ready' && me.data.role === 'admin'} onReversed={setReversal} />
      )}
      {/* Shown here: once reversed the case card is gone, but staff still need the counts. */}
      {reversal && (
        <Card className="border-peach">
          <p className="max-w-[65ch] text-sm font-medium">{t.reversed(reversal)}</p>
        </Card>
      )}
      <SummaryCard id={r.id} />

      <div className="grid gap-4 lg:grid-cols-[1.4fr_1fr]">
        {r.therapy ? (
          <TherapyCard r={r} />
        ) : r.order ? (
          <OrderCard r={r} />
        ) : (
          <NoteCard note={note} setNote={setNote} save={saveNote} savedAt={savedAt} />
        )}
        <Card>
          <SectionTitle>{t.family}</SectionTitle>
          <ul className="divide-y divide-line">
            {r.patient.family.map((f) => (
              <li key={f.name} className="flex items-center justify-between gap-3 py-2.5">
                <div>
                  <p className="font-medium">{f.name}</p>
                  <p className="text-sm text-muted">
                    {pick(f.relation, lang)} · <span className="font-mono">{f.phone}</span>
                  </p>
                </div>
                <a href={telHref(f.phone)} className={btnSecondary} aria-label={`${t.call} ${f.name}`}>
                  <Phone size={16} weight="bold" /> {t.call}
                </a>
              </li>
            ))}
          </ul>
        </Card>
      </div>
      {(r.order || r.therapy) && <NoteCard note={note} setNote={setNote} save={saveNote} savedAt={savedAt} />}
    </div>
  )
}

function OrderCard({ r }: { r: RequestView }) {
  const { t, lang } = useApp()
  const shops = useData((repo) => repo.listShops({}), [])
  const o = r.order!
  return (
    <Card>
      <SectionTitle>{t.funeralOrder}</SectionTitle>
      <Async value={shops} rows={2}>
        {(all) => {
          const byId = new Map<string, Shop>(all.map((s) => [s.id, s]))
          const picked = funeralKinds.map((k) => [k, o.picks[k] ? byId.get(o.picks[k]!) : undefined] as const)
          const total = picked.reduce((s, [, shop]) => s + (shop?.price ?? 0), 0)
          return (
            <>
              <ul className="divide-y divide-line">
                {picked.map(([kind, shop]) => (
                  <li key={kind} className="py-2.5">
                    {shop ? (
                      <Link
                        to={`/shops/${shop.id}`}
                        className="group flex items-center justify-between gap-3"
                      >
                        <div className="min-w-0">
                          <p className="text-xs text-muted">{t.shopKind[kind]}</p>
                          <p className="truncate font-medium group-hover:text-teal">{pick(shop.name, lang)}</p>
                          {o.confirmedAt && <AnswerPill status={o.confirmations?.[kind]?.status ?? 'pending'} note={o.confirmations?.[kind]?.note} />}
                        </div>
                        <span className="flex shrink-0 items-center gap-2 font-mono text-sm">
                          {fmtBaht(shop.price, t)}
                          <ArrowRight size={14} className="text-faint group-hover:text-teal" />
                        </span>
                      </Link>
                    ) : (
                      <div className="flex justify-between">
                        <div>
                          <p className="text-xs text-muted">{t.shopKind[kind]}</p>
                          <p className="text-faint">{t.notPicked}</p>
                        </div>
                        <span className="font-mono text-sm text-faint">—</span>
                      </div>
                    )}
                  </li>
                ))}
              </ul>
              {o.preferences && <PrefsBlock prefs={o.preferences} />}
              <div className="mt-3 flex items-center justify-between border-t border-line pt-3">
                <span className="font-semibold">{t.total}</span>
                <span className="font-mono text-lg font-medium">{fmtBaht(total, t)}</span>
              </div>
              <p
                className={`mt-3 rounded-xl px-3 py-2 text-sm ${
                  o.paidAt ? 'bg-sage text-teal-dark' : 'bg-peach-soft text-peach-ink'
                }`}
              >
                {o.paidAt
                  ? t.paid(fmtDateTime(o.paidAt, lang), t.method[o.method!])
                  : o.confirmedAt
                    ? t.confirmedOrder(fmtDateTime(o.confirmedAt, lang))
                    : t.unpaid}
                {o.paymentRef && (
                  <span className="ml-2 font-mono text-xs">
                    {t.paymentRef} {o.paymentRef}
                  </span>
                )}
              </p>
            </>
          )
        }}
      </Async>
    </Card>
  )
}

function NoteCard({
  note,
  setNote,
  save,
  savedAt,
}: {
  note: string
  setNote: (v: string) => void
  save: () => void
  savedAt: number
}) {
  const { t } = useApp()
  return (
    <Card>
      <label>
        <SectionTitle>{t.note}</SectionTitle>
        <textarea
          value={note}
          onChange={(e) => setNote(e.target.value)}
          rows={4}
          placeholder={t.notePlaceholder}
          className="w-full resize-y rounded-xl border border-line bg-ivory p-3 text-[15px] outline-none focus:border-teal focus:ring-2 focus:ring-teal/15"
        />
      </label>
      <div className="mt-3 flex items-center gap-3">
        <button type="button" className={btnSecondary} onClick={save}>
          {t.saveNote}
        </button>
        {savedAt > 0 && <span className="text-sm text-teal">{t.saved}</span>}
      </div>
    </Card>
  )
}

function PrefsBlock({ prefs }: { prefs: NonNullable<RequestView['order']>['preferences'] }) {
  const { t } = useApp()
  if (!prefs) return null
  const rows: [string, string | undefined][] = [
    [t.pref.religion, t.prefValue[prefs.religion]],
    [t.pref.theme, t.prefValue[prefs.theme]],
    [t.pref.song, prefs.song],
    [t.pref.food, t.prefValue[prefs.food]],
    [t.pref.budget, t.prefValue[prefs.budget]],
  ]
  return (
    <div className="mt-3 rounded-2xl bg-sage/60 p-3" data-testid="order-prefs">
      <p className="mb-1 text-xs font-semibold text-teal-dark">{t.preferences}</p>
      <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm">
        {rows
          .filter(([, v]) => v)
          .map(([k, v]) => (
            <div key={k} className="contents">
              <dt className="text-muted">{k}</dt>
              <dd>{v}</dd>
            </div>
          ))}
      </dl>
    </div>
  )
}

function TherapyCard({ r }: { r: RequestView }) {
  const { t, lang, repo } = useApp()
  const b = r.therapy!
  const [when, setWhen] = useState('')
  const [confirmed, setConfirmed] = useState(b.confirmedAt ?? null)
  const confirm = async () => {
    if (!when) return
    const iso = new Date(when).toISOString()
    await repo.confirmAppointment(b.planId, iso)
    setConfirmed(iso)
  }
  const therapist = useData((repo) => repo.getShop(b.therapistId), [b.therapistId])
  const tone =
    b.status === 'waiting'
      ? 'bg-peach-soft text-peach-ink'
      : 'bg-sage text-teal-dark'
  return (
    <Card>
      <SectionTitle>{t.therapyBooking}</SectionTitle>
      <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-sm">
        <dt className="text-muted">{t.therapyFor}</dt>
        <dd className="font-medium">
          {b.recipient} ({pick(b.relation, lang)}, {t.ageYears(b.age)})
        </dd>
        <dt className="text-muted">{t.therapist}</dt>
        <dd>
          <Async value={therapist} rows={1}>
            {(s) =>
              s ? (
                <Link to={`/shops/${s.id}`} className="font-medium hover:text-teal">
                  {pick(s.name, lang)}
                  <span className="ml-2 font-mono text-xs text-muted">{s.license}</span>
                </Link>
              ) : (
                <span>{b.therapistId}</span>
              )
            }
          </Async>
        </dd>
        <dt className="text-muted">{t.sessions(b.sessions)}</dt>
        <dd>
          {t.startsWhen}: {b.mode === 'now' ? t.modeNow : t.modeAfter}
        </dd>
        {b.dates && b.dates.length > 0 && (
          <>
            <dt className="text-muted">{t.modeNow}</dt>
            <dd className="font-mono text-xs">
              {b.dates.map((d) => fmtDateTime(d, lang)).join(' · ')}
            </dd>
          </>
        )}
      </dl>
      <p className={`mt-4 rounded-xl px-3 py-2 text-sm ${tone}`} data-testid="therapy-status">
        {t.therapyStatus[b.status]}
      </p>
      {b.partnerStatus && (
        <p className="mt-2 text-sm text-muted">{t.therapistAnswer[b.partnerStatus]}</p>
      )}
      {confirmed ? (
        <p className="mt-2 text-sm font-medium text-teal">{t.confirmed(fmtDateTime(confirmed, lang))}</p>
      ) : (
        <div className="mt-3 flex flex-wrap items-center gap-2">
          <input
            type="datetime-local"
            value={when}
            onChange={(e) => setWhen(e.target.value)}
            aria-label={t.firstSession}
            className="h-10 rounded-xl border border-line bg-white px-3 text-sm"
          />
          <button type="button" className={btnSecondary} disabled={!when} onClick={() => void confirm()}>
            {t.confirmAppointment}
          </button>
        </div>
      )}
    </Card>
  )
}

function UrgentBadge() {
  const { t } = useApp()
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-danger px-2.5 py-0.5 text-xs font-semibold text-white">
      <Warning size={12} weight="fill" /> {t.urgent}
    </span>
  )
}

function AnswerPill({ status, note }: { status: PartnerAnswer; note?: string | null }) {
  const { t } = useApp()
  const tone = { pending: 'text-peach-ink', accepted: 'text-teal', declined: 'text-danger' }
  return (
    <p className={`text-xs font-medium ${tone[status]}`}>
      {t.partnerAnswer[status]}
      {note && <span className="font-normal text-muted"> · {note}</span>}
    </p>
  )
}

/** A reported passing: verify it with the family, then work through the case. */
function CaseCard({
  r,
  isAdmin,
  onReversed,
}: {
  r: RequestView
  isAdmin: boolean
  onReversed: (r: PassingReversal) => void
}) {
  const { t, lang, repo } = useApp()
  const c = r.case!
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  const [reversing, setReversing] = useState(false)
  const [why, setWhy] = useState('')
  const act = async (f: () => Promise<void>) => {
    setBusy(true)
    setError(undefined)
    try {
      await f()
    } catch (e) {
      setError((e as Error).message)
    } finally {
      setBusy(false)
    }
  }
  const reported = c.passingStatus === 'reported' || c.passingStatus === 'under_review'
  const disputed = c.passingStatus === 'disputed'
  return (
    <Card className={reported || disputed ? 'border-peach ring-2 ring-peach/40' : ''}>
      <SectionTitle>{t.caseTitle}</SectionTitle>
      <p className="flex items-center gap-2 font-semibold">
        <ShieldCheck
          size={18}
          weight={reported || disputed ? 'regular' : 'fill'}
          className={reported || disputed ? 'text-peach-ink' : 'text-teal'}
        />
        {t.passingStatus[c.passingStatus]}
        {c.reportedAt && <span className="font-mono text-xs font-normal text-muted">{fmtDateTime(c.reportedAt, lang)}</span>}
      </p>
      {reported ? (
        <>
          <p className="mt-2 max-w-[65ch] text-sm text-muted">{t.verifyHint}</p>
          <div className="mt-4 flex flex-wrap gap-2">
            {c.passingStatus === 'reported' && (
              <button type="button" disabled={busy} className={btnSecondary} onClick={() => act(() => repo.reviewPassing(r.patientId))}>
                <Play size={18} weight="bold" /> {t.reviewPassing}
              </button>
            )}
            <button type="button" disabled={busy} className={btnPrimary} onClick={() => act(() => repo.verifyPassing(r.patientId, true))}>
              <ShieldCheck size={18} weight="bold" /> {t.verifyPassing}
            </button>
            <button type="button" disabled={busy} className={btnSecondary} onClick={() => act(() => repo.verifyPassing(r.patientId, false))}>
              <XCircle size={18} weight="bold" /> {t.clearReport}
            </button>
          </div>
        </>
      ) : disputed ? (
        <>
          <p className="mt-2 max-w-[65ch] text-sm text-muted">{t.disputeHint}</p>
          <div className="mt-4 flex flex-wrap gap-2">
            <button type="button" disabled={busy} className={btnPrimary} onClick={() => act(() => repo.verifyPassing(r.patientId, true))}>
              <ShieldCheck size={18} weight="bold" /> {t.upholdPassing}
            </button>
          </div>
        </>
      ) : (
        <ul className="mt-3 space-y-1.5">
          {c.steps.map((step) => (
            <li key={step.key}>
              <label className="flex items-center gap-3 rounded-xl px-2 py-1.5 hover:bg-sunken">
                <input
                  type="checkbox"
                  className="size-4 accent-teal"
                  checked={!!step.doneAt}
                  disabled={busy || step.key === 'verified'}
                  onChange={(e) =>
                    act(() => repo.setCaseStep(r.patientId, step.key as CaseStepKey, e.target.checked))
                  }
                />
                <span className={step.doneAt ? 'text-ink' : 'text-muted'}>{t.caseStep[step.key]}</span>
                {step.doneAt && <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(step.doneAt, lang)}</span>}
              </label>
            </li>
          ))}
        </ul>
      )}
      {isAdmin && (c.passingStatus === 'verified' || disputed) && (
        <div className="mt-4 border-t border-line pt-4">
          {reversing ? (
            <>
              <p className="max-w-[65ch] text-sm text-muted">{t.reverseHint}</p>
              <label className="mt-3 block">
                <span className="text-sm font-medium">{t.reverseNote}</span>
                <textarea
                  value={why}
                  onChange={(e) => setWhy(e.target.value)}
                  rows={3}
                  className="mt-1 w-full resize-y rounded-xl border border-line bg-ivory p-3 text-[15px] outline-none focus:border-teal focus:ring-2 focus:ring-teal/15"
                />
              </label>
              <div className="mt-3 flex flex-wrap gap-2">
                <button
                  type="button"
                  disabled={busy || why.trim().length < 10}
                  className={`${btnSecondary} text-danger`}
                  onClick={() => act(async () => onReversed(await repo.reversePassing(r.patientId, why.trim())))}
                >
                  <ArrowCounterClockwise size={18} weight="bold" /> {t.reverseConfirm}
                </button>
                <button type="button" disabled={busy} className={btnSecondary} onClick={() => setReversing(false)}>
                  {t.reverseKeep}
                </button>
              </div>
            </>
          ) : (
            <button type="button" className={`${btnSecondary} text-danger`} onClick={() => setReversing(true)}>
              <ArrowCounterClockwise size={18} weight="bold" /> {t.reversePassing}
            </button>
          )}
        </div>
      )}
      {error && <p className="mt-2 text-sm text-danger">{error}</p>}
    </Card>
  )
}

function SummaryCard({ id }: { id: string }) {
  const { t, lang, repo } = useApp()
  const [result, setResult] = useState<{ summary: string; source: 'ai' | 'rules' }>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  const draft = async () => {
    setBusy(true)
    setError(undefined)
    try {
      setResult(await repo.summarize(id, lang))
    } catch (e) {
      setError((e as Error).message)
    } finally {
      setBusy(false)
    }
  }
  return (
    <Card>
      <div className="flex flex-wrap items-center gap-3">
        <div className="min-w-0 flex-1">
          <SectionTitle>{t.aiSummary}</SectionTitle>
          <p className="-mt-2 text-sm text-muted">{t.aiSummaryHint}</p>
        </div>
        <button type="button" disabled={busy} onClick={draft} className={btnSecondary}>
          <Sparkle size={18} weight="bold" /> {busy ? t.drafting : t.draftSummary}
        </button>
      </div>
      {result && (
        <div className="mt-4 rounded-2xl bg-sunken p-4">
          <p className="whitespace-pre-line text-[15px] leading-relaxed">{result.summary}</p>
          <p className="mt-2 text-xs text-muted">{result.source === 'ai' ? t.fromAi : t.fromRules}</p>
        </div>
      )}
      {error && <p className="mt-2 text-sm text-danger">{error}</p>}
    </Card>
  )
}
