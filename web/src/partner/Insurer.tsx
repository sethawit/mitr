import { ChartBar, UsersThree } from '@phosphor-icons/react'
import { useEffect, useState } from 'react'
import { useLang } from '../app/context'
import { fmtDateTime } from '../app/format'
import { Field, TextInput } from '../components/form'
import { Card, EmptyState, SectionTitle, Skeleton, btnPrimary } from '../components/ui'
import type { Bilingual } from '../data/types'
import type { PartnerApi } from './api'

export type LeadStatus = 'sent' | 'contacted' | 'applying' | 'issued' | 'declined' | 'withdrawn'
const leadStatuses: LeadStatus[] = ['contacted', 'applying', 'issued', 'declined', 'withdrawn']

export type Lead = {
  id: string
  productName: Bilingual
  category: string
  kind: 'consultation' | 'quote'
  forSelf: boolean
  /** Only what the insured person agreed to share. */
  contact: { name?: string; email?: string }
  status: LeadStatus
  note: string
  consentedAt: string
  updatedAt: string
}

type Metrics = { inquiries: number; handoffs: number; issued: number }

/** An insurer's view: consented leads, their status, and pilot counts. */
export function InsurerPortal({ api }: { api: PartnerApi }) {
  const { t, lang } = useLang()
  const [leads, setLeads] = useState<Lead[]>()
  const [metrics, setMetrics] = useState<Metrics>()
  const [tick, setTick] = useState(0)

  useEffect(() => {
    void api.call<Lead[]>('/insurer/leads').then(setLeads)
    void api.call<Metrics>('/insurer/metrics').then(setMetrics)
  }, [api, tick])

  return (
    <div className="mx-auto max-w-[1100px] space-y-6 px-4 py-6 md:px-8">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">{t.insLeadsTitle}</h1>
        <p className="mt-1 max-w-[75ch] text-sm text-muted">{t.insLeadsHint}</p>
      </div>
      {metrics && (
        <ul className="grid grid-cols-3 gap-3">
          {(['inquiries', 'handoffs', 'issued'] as const).map((k) => (
            <li key={k} className="rounded-3xl border border-line bg-white p-5">
              <p className="flex items-center gap-1.5 text-sm text-muted">
                <ChartBar size={16} /> {t.insMetric[k]}
              </p>
              <p className="mt-2 font-mono text-3xl font-semibold">{metrics[k]}</p>
            </li>
          ))}
        </ul>
      )}
      <section className="space-y-3">
        <SectionTitle>{t.insLeads}</SectionTitle>
        {!leads ? (
          <Skeleton rows={3} />
        ) : leads.length === 0 ? (
          <EmptyState icon={<UsersThree size={20} />} title={t.insNoLeads} />
        ) : (
          <ul className="space-y-3">
            {leads.map((l) => (
              <li key={l.id}>
                <LeadCard lead={l} api={api} lang={lang} onSaved={() => setTick((n) => n + 1)} />
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  )
}

function LeadCard({ lead, api, lang, onSaved }: { lead: Lead; api: PartnerApi; lang: 'th' | 'en'; onSaved: () => void }) {
  const { t } = useLang()
  const [status, setStatus] = useState<LeadStatus>(lead.status === 'sent' ? 'contacted' : lead.status)
  const [note, setNote] = useState(lead.note)
  const [number, setNumber] = useState('')
  const [coverage, setCoverage] = useState('')
  const [premium, setPremium] = useState('')
  const [error, setError] = useState<string>()
  const closed = ['issued', 'declined', 'withdrawn'].includes(lead.status)

  const save = async () => {
    setError(undefined)
    try {
      await api.call(`/insurer/leads/${lead.id}`, {
        method: 'PATCH',
        body: JSON.stringify({
          status,
          note,
          policyNumber: number,
          coverage: Number(coverage) || 0,
          premium: Number(premium) || 0,
        }),
      })
      onSaved()
    } catch (e) {
      setError(t.saveFailed((e as Error).message))
    }
  }

  return (
    <Card>
      <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
        <p className="font-semibold">{lead.contact.name}</p>
        <p className="text-sm text-muted">{lead.contact.email}</p>
        <span className="ml-auto rounded-full bg-sage px-2.5 py-0.5 text-xs font-medium text-teal-dark">
          {t.insStatus[lead.status]}
        </span>
      </div>
      <p className="mt-2 text-sm">
        {lead.productName[lang]} · {lead.kind === 'quote' ? t.insQuote : t.insConsultation} ·{' '}
        {lead.forSelf ? t.insForSelf : t.insForSomeone}
      </p>
      <p className="mt-1 font-mono text-xs text-muted">
        {t.insConsented} {fmtDateTime(lead.consentedAt, lang)}
      </p>
      {!closed && (
        <form
          className="mt-4 grid gap-3 md:grid-cols-2"
          onSubmit={(e) => {
            e.preventDefault()
            void save()
          }}
        >
          <label className="flex flex-col gap-1.5 text-sm font-medium">
            {t.insSetStatus}
            <select
              className="rounded-xl border border-line bg-white px-3 py-2 font-normal"
              value={status}
              onChange={(e) => setStatus(e.target.value as LeadStatus)}
            >
              {leadStatuses.map((s) => (
                <option key={s} value={s}>
                  {t.insStatus[s]}
                </option>
              ))}
            </select>
          </label>
          <Field label={t.insNote} hint={t.insNoteHint} error={error}>
            <TextInput value={note} onChange={setNote} label={t.insNote} />
          </Field>
          {status === 'issued' && (
            <>
              <Field label={t.insPolicyNumber}>
                <TextInput value={number} onChange={setNumber} label={t.insPolicyNumber} />
              </Field>
              <Field label={t.insCoverage}>
                <TextInput value={coverage} onChange={setCoverage} inputMode="numeric" label={t.insCoverage} />
              </Field>
              <Field label={t.insPremium}>
                <TextInput value={premium} onChange={setPremium} inputMode="numeric" label={t.insPremium} />
              </Field>
            </>
          )}
          <div className="md:col-span-2">
            <button type="submit" className={btnPrimary}>
              {t.insSave}
            </button>
          </div>
        </form>
      )}
      {closed && lead.note && <p className="mt-3 text-sm text-muted">{lead.note}</p>}
    </Card>
  )
}
