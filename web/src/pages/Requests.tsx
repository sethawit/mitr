import { Phone, Tray, CheckCircle, ArrowCounterClockwise, Play, ArrowRight } from '@phosphor-icons/react'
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
  shopKinds,
  type RequestKind,
  type RequestStatus,
  type RequestView,
  type Shop,
} from '../data/types'

export function RequestsPage() {
  const { id } = useParams()
  const { t, lang } = useApp()
  // Filters live in the URL so a link or reload keeps them.
  const [params, setParams] = useSearchParams()
  const q = params.get('q') ?? ''
  const kind = (params.get('kind') as RequestKind | null) ?? undefined
  const status = (params.get('status') as RequestStatus | null) ?? undefined
  const set = (key: string, value: string | undefined) => {
    const next = new URLSearchParams(params)
    if (value) next.set(key, value)
    else next.delete(key)
    setParams(next, { replace: true })
  }

  const list = useData((repo) => repo.listRequests({ q, kind, status }), [q, kind, status])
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
  const saveNote = async () => {
    await repo.updateRequest(r.id, { note })
    setSavedAt(Date.now())
  }

  return (
    <div className="space-y-4">
      <Card>
        <div className="flex flex-wrap items-center gap-3">
          <KindBadge kind={r.kind} />
          <StatusDot status={r.status} />
          <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(r.createdAt, lang)}</span>
        </div>
        <h2 className="mt-4 text-2xl font-semibold tracking-tight">{pick(r.patient.name, lang)}</h2>
        <p className="text-sm text-muted">
          {t.age(r.patient.age)} · {r.patient.id}
          {r.from && (
            <>
              {' '}
              · {t.from} {r.from}
            </>
          )}
        </p>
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

      <div className="grid gap-4 lg:grid-cols-[1.4fr_1fr]">
        {r.order ? <OrderCard r={r} /> : <NoteCard note={note} setNote={setNote} save={saveNote} savedAt={savedAt} />}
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
      {r.order && <NoteCard note={note} setNote={setNote} save={saveNote} savedAt={savedAt} />}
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
          const picked = shopKinds.map((k) => [k, o.picks[k] ? byId.get(o.picks[k]!) : undefined] as const)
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
              <div className="mt-3 flex items-center justify-between border-t border-line pt-3">
                <span className="font-semibold">{t.total}</span>
                <span className="font-mono text-lg font-medium">{fmtBaht(total, t)}</span>
              </div>
              <p
                className={`mt-3 rounded-xl px-3 py-2 text-sm ${
                  o.paidAt ? 'bg-sage text-teal-dark' : 'bg-peach-soft text-peach-ink'
                }`}
              >
                {o.paidAt ? t.paid(fmtDateTime(o.paidAt, lang), t.method[o.method!]) : t.unpaid}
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
