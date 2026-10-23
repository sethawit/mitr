import { ArrowRight, CurrencyCircleDollar, Receipt } from '@phosphor-icons/react'
import { Link } from 'react-router-dom'
import { useState } from 'react'
import { useApp, useData } from '../app/context'
import { fmtBaht, fmtDateTime } from '../app/format'
import { Async, Card, EmptyState, SectionTitle, btnSecondary } from '../components/ui'
import type { Dashboard, PaymentAttention, PaymentResolution } from '../data/types'

/** The first screen: how much work is waiting, and where. */
export function DashboardPage() {
  const { t, lang } = useApp()
  const data = useData(async (repo) => {
    const [counts, claims, payments, me, help] = await Promise.all([
      repo.dashboard(),
      repo.listClaimsNeedingHelp(),
      repo.listPaymentsNeedingStaff(),
      repo.whoAmI(),
      repo.helpMetrics(8),
    ])
    return { counts, claims, payments, help, isAdmin: me.role === 'admin' }
  }, [])

  const tiles: { key: keyof Dashboard; to: string; tone?: 'peach' }[] = [
    { key: 'new', to: '/requests?status=new', tone: 'peach' },
    { key: 'unassigned', to: '/requests' },
    { key: 'mine', to: '/requests?mine=1' },
    { key: 'followUp', to: '/requests?status=in_progress', tone: 'peach' },
    { key: 'funeral', to: '/requests?kind=passing' },
    { key: 'grief', to: '/requests?kind=therapy' },
    { key: 'consultations', to: '/requests?kind=lawyer' },
    { key: 'insuranceInquiries', to: '/requests?kind=insurance' },
    { key: 'completed', to: '/requests?status=done' },
  ]

  return (
    <div className="mx-auto max-w-[1100px] space-y-6 px-4 py-6 md:px-8">
      <h1 className="text-2xl font-semibold tracking-tight">{t.dashTitle}</h1>
      <Async value={data}>
        {({ counts, claims, payments, help, isAdmin }) => (
          <>
            <ul className="grid grid-cols-2 gap-3 md:grid-cols-3">
              {tiles.map(({ key, to, tone }) => (
                <li key={key}>
                  <Link
                    to={to}
                    className="group block rounded-3xl border border-line bg-white p-5 transition hover:border-faint active:scale-[0.99]"
                  >
                    <p className="text-sm text-muted">{t.dash[key]}</p>
                    <p
                      className={`mt-2 font-mono text-3xl font-semibold ${
                        tone === 'peach' && counts[key] > 0 ? 'text-peach-ink' : 'text-ink'
                      }`}
                    >
                      {counts[key]}
                    </p>
                  </Link>
                </li>
              ))}
            </ul>
            <section className="space-y-3">
              <SectionTitle>{t.helpTitle}</SectionTitle>
              <p className="-mt-2 text-sm text-muted">{t.helpHint}</p>
              <Card>
                <div className="overflow-x-auto">
                  <table className="w-full text-sm">
                    <thead>
                      <tr className="text-left text-muted">
                        {t.helpCols.map((c) => (
                          <th key={c} className="pb-2 pr-4 font-normal">
                            {c}
                          </th>
                        ))}
                      </tr>
                    </thead>
                    <tbody className="font-mono">
                      {[...help].reverse().map((w) => (
                        <tr key={w.week} className="border-t border-line">
                          <td className="py-2 pr-4">{w.week}</td>
                          <td className="py-2 pr-4 font-semibold">{w.circlesHelped}</td>
                          <td className="py-2 pr-4">{w.claimedByOther}</td>
                          <td className="py-2 pr-4">{w.completedByOther}</td>
                          <td className="py-2 pr-4">{w.requestsCreated}</td>
                          <td className="py-2 pr-4">{w.medianHoursToClaim ?? '–'}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </Card>
            </section>
            {payments.length > 0 && (
              <section className="space-y-3">
                <SectionTitle>{t.paymentsAttention}</SectionTitle>
                <p className="-mt-2 text-sm text-muted">{t.paymentsAttentionHint}</p>
                <ul className="space-y-3">
                  {payments.map((p) => (
                    <li key={p.ref}>
                      <PaymentCard p={p} isAdmin={isAdmin} />
                    </li>
                  ))}
                </ul>
              </section>
            )}
            <section className="space-y-3">
              <SectionTitle>{t.dash.claimsNeedingHelp}</SectionTitle>
              {claims.length === 0 ? (
                <EmptyState icon={<Receipt size={20} />} title={t.noClaims} />
              ) : (
                <ul className="space-y-3">
                  {claims.map((c) => {
                    const done = c.tasks.filter((x) => x.status === 'done').length
                    return (
                      <li key={c.id}>
                        <Card>
                          <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
                            <p className="font-semibold">{c.ownerName}</p>
                            <p className="text-sm text-muted">
                              {t.claimKind[c.kind]} · {c.policyName} · {c.insurerName}
                            </p>
                            <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(c.updatedAt, lang)}</span>
                          </div>
                          <p className="mt-2 text-sm">
                            {t.claimProgress(c.claimantName, done, c.tasks.length)}
                          </p>
                          <Link to="/requests" className="mt-3 inline-flex items-center gap-1 text-sm font-medium text-teal">
                            {t.contactFamily} <ArrowRight size={14} />
                          </Link>
                        </Card>
                      </li>
                    )
                  })}
                </ul>
              )}
            </section>
          </>
        )}
      </Async>
    </div>
  )
}

const NEXT: Record<PaymentAttention['status'], Exclude<PaymentResolution, 'disputed'>[]> = {
  refund_due: ['refunded'],
  pending: ['expired'],
  disputed: ['paid', 'refunded'],
}

/** A payment staff must check in 2C2P; an admin records what they did there. */
function PaymentCard({ p, isAdmin }: { p: PaymentAttention; isAdmin: boolean }) {
  const { t, lang, repo } = useApp()
  const [why, setWhy] = useState('')
  const [busy, setBusy] = useState(false)
  const [done, setDone] = useState(false)
  const [error, setError] = useState<string>()
  const mark = async (status: PaymentResolution) => {
    setBusy(true)
    setError(undefined)
    try {
      await repo.resolvePayment(p.ref, status, why.trim())
      setDone(true)
    } catch (e) {
      setError((e as Error).message)
    } finally {
      setBusy(false)
    }
  }
  return (
    <Card className={p.status === 'pending' ? '' : 'border-peach'}>
      <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
        <CurrencyCircleDollar size={18} className="self-center text-peach-ink" />
        <p className="font-semibold">{p.patientName}</p>
        <p className="text-sm text-muted">
          {t.paymentPurpose[p.purpose]} · {fmtBaht(p.amount, t)} · {p.method}
        </p>
        <span className="ml-auto font-mono text-xs text-muted">{p.ref}</span>
      </div>
      <p className="mt-2 text-sm font-medium">{t.paymentState[p.status]}</p>
      <p className="mt-1 font-mono text-xs text-muted">{fmtDateTime(p.createdAt, lang)}</p>
      {done ? (
        <p className="mt-3 text-sm font-medium text-teal">{t.paymentRecorded}</p>
      ) : (
        isAdmin && (
          <div className="mt-3 border-t border-line pt-3">
            <label className="block">
              <span className="text-sm font-medium">{t.paymentNote}</span>
              <textarea
                value={why}
                onChange={(e) => setWhy(e.target.value)}
                rows={2}
                className="mt-1 w-full resize-y rounded-xl border border-line bg-ivory p-3 text-[15px] outline-none focus:border-teal focus:ring-2 focus:ring-teal/15"
              />
            </label>
            <div className="mt-2 flex flex-wrap gap-2">
              {NEXT[p.status].map((s) => (
                <button
                  key={s}
                  type="button"
                  disabled={busy || why.trim().length < 10}
                  className={btnSecondary}
                  onClick={() => mark(s)}
                >
                  {t.paymentMark[s]}
                </button>
              ))}
            </div>
            {error && <p className="mt-2 text-sm text-danger">{error}</p>}
          </div>
        )
      )}
    </Card>
  )
}
