import { ArrowRight, CurrencyCircleDollar, Receipt } from '@phosphor-icons/react'
import { Link } from 'react-router-dom'
import { useApp, useData } from '../app/context'
import { fmtBaht, fmtDateTime } from '../app/format'
import { Async, Card, EmptyState, SectionTitle } from '../components/ui'
import type { Dashboard } from '../data/types'

/** The first screen: how much work is waiting, and where. */
export function DashboardPage() {
  const { t, lang } = useApp()
  const data = useData(async (repo) => {
    const [counts, claims, payments] = await Promise.all([
      repo.dashboard(),
      repo.listClaimsNeedingHelp(),
      repo.listPaymentsNeedingStaff(),
    ])
    return { counts, claims, payments }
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
        {({ counts, claims, payments }) => (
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
            {payments.length > 0 && (
              <section className="space-y-3">
                <SectionTitle>{t.paymentsAttention}</SectionTitle>
                <p className="-mt-2 text-sm text-muted">{t.paymentsAttentionHint}</p>
                <ul className="space-y-3">
                  {payments.map((p) => (
                    <li key={p.ref}>
                      <Card className={p.status === 'refund_due' ? 'border-peach' : ''}>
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
                      </Card>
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
