import { EnvelopeSimple, Plus, ShieldCheck, Users } from '@phosphor-icons/react'
import { useState } from 'react'
import { useApp, useData } from '../app/context'
import { fmtDateTime } from '../app/format'
import { ChoiceGroup, Field, TextInput } from '../components/form'
import { Async, Card, EmptyState, SectionTitle, btnPrimary } from '../components/ui'
import type { StaffRole } from '../data/types'

/** Admins only: staff and their roles, the audit trail, and sent email. */
export function TeamPage() {
  const { t, lang, repo } = useApp()
  const [tick, setTick] = useState(0)
  const staff = useData((r) => r.listStaff(), [tick])
  const audit = useData((r) => r.listAudit(), [tick])
  const outbox = useData((r) => r.listOutbox(), [])
  const [form, setForm] = useState({ email: '', name: '', password: '', role: 'agent' as StaffRole })
  const [error, setError] = useState<string>()
  const [busy, setBusy] = useState(false)

  const add = async () => {
    if (!form.email.trim() || !form.name.trim() || form.password.length < 10) {
      setError(t.staffInvalid)
      return
    }
    setBusy(true)
    setError(undefined)
    try {
      await repo.addStaff({ ...form, email: form.email.trim(), name: form.name.trim() })
      setForm({ email: '', name: '', password: '', role: 'agent' })
      setTick((n) => n + 1)
    } catch (e) {
      setError(t.saveFailed((e as Error).message))
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="mx-auto max-w-[1100px] space-y-8 px-4 py-6 md:px-8">
      <h1 className="text-2xl font-semibold tracking-tight">{t.teamTitle}</h1>

      <section className="space-y-3">
        <SectionTitle>{t.staffTitle}</SectionTitle>
        <Card>
          <form
            className="grid gap-4 md:grid-cols-2"
            onSubmit={(e) => {
              e.preventDefault()
              void add()
            }}
          >
            <Field label={t.staffName}>
              <TextInput value={form.name} onChange={(name) => setForm({ ...form, name })} label={t.staffName} />
            </Field>
            <Field label={t.staffEmail}>
              <TextInput value={form.email} onChange={(email) => setForm({ ...form, email })} label={t.staffEmail} type="email" />
            </Field>
            <Field label={t.staffPassword} hint={t.staffPasswordHint} error={error}>
              <TextInput
                value={form.password}
                onChange={(password) => setForm({ ...form, password })}
                label={t.staffPassword}
                type="password"
                invalid={!!error}
              />
            </Field>
            <ChoiceGroup
              label={t.staffRole}
              value={form.role}
              onChange={(role) => setForm({ ...form, role })}
              options={(['agent', 'admin'] as const).map((r) => ({ value: r, label: t.role[r] }))}
            />
            <div>
              <button type="submit" disabled={busy} className={btnPrimary}>
                <Plus size={18} weight="bold" /> {t.staffAdd}
              </button>
            </div>
          </form>
        </Card>
        <Async value={staff}>
          {(rows) => (
            <ul className="divide-y divide-line rounded-3xl border border-line bg-white">
              {rows.map((s) => (
                <li key={s.id} className="flex flex-wrap items-center gap-3 px-5 py-3">
                  <Users size={18} className="text-muted" />
                  <span className="font-medium">{s.name}</span>
                  <span className="text-sm text-muted">{s.email}</span>
                  <span className="ml-auto rounded-full bg-sage px-2.5 py-0.5 text-xs font-medium text-teal-dark">
                    {t.role[s.role]}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </Async>
      </section>

      <section className="space-y-3">
        <SectionTitle>{t.auditTitle}</SectionTitle>
        <p className="max-w-[75ch] text-sm text-muted">{t.auditHint}</p>
        <Async value={audit}>
          {(rows) =>
            rows.length === 0 ? (
              <EmptyState icon={<ShieldCheck size={20} />} title={t.auditEmpty} />
            ) : (
              <div className="overflow-x-auto rounded-3xl border border-line bg-white">
                <table className="w-full text-left text-sm">
                  <thead className="text-xs text-muted">
                    <tr>
                      <th className="px-5 py-3 font-medium">{t.auditWhen}</th>
                      <th className="px-5 py-3 font-medium">{t.auditActor}</th>
                      <th className="px-5 py-3 font-medium">{t.auditAction}</th>
                      <th className="px-5 py-3 font-medium">{t.auditRecord}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-line">
                    {rows.map((e) => (
                      <tr key={e.id}>
                        <td className="whitespace-nowrap px-5 py-2.5 font-mono text-xs">{fmtDateTime(e.at, lang)}</td>
                        <td className="px-5 py-2.5 font-mono text-xs">{e.actor}</td>
                        <td className="px-5 py-2.5">{e.action}</td>
                        <td className="px-5 py-2.5 font-mono text-xs text-muted">{e.patientId ?? e.target ?? ''}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )
          }
        </Async>
      </section>

      <section className="space-y-3">
        <SectionTitle>{t.outboxTitle}</SectionTitle>
        <p className="max-w-[75ch] text-sm text-muted">{t.outboxHint}</p>
        <Async value={outbox}>
          {(rows) =>
            rows.length === 0 ? (
              <EmptyState icon={<EnvelopeSimple size={20} />} title={t.outboxEmpty} />
            ) : (
              <ul className="space-y-3">
                {rows.map((m) => (
                  <li key={m.id}>
                    <Card>
                      <div className="flex flex-wrap items-baseline gap-x-3">
                        <p className="font-medium">{m.subject}</p>
                        <p className="text-sm text-muted">{m.to}</p>
                        <span className="ml-auto font-mono text-xs text-muted">{fmtDateTime(m.at, lang)}</span>
                      </div>
                      <p className={`mt-1 text-xs font-semibold ${m.sentAt || !m.lastError ? 'text-muted' : 'text-peach-ink'}`}>
                        {m.sentAt ? `${t.outboxSent} ${fmtDateTime(m.sentAt, lang)}` : m.lastError ? `${t.outboxFailed} (${m.attempts}): ${m.lastError}` : t.outboxWaiting}
                      </p>
                      <pre className="mt-2 whitespace-pre-wrap font-sans text-sm text-muted">{m.body}</pre>
                    </Card>
                  </li>
                ))}
              </ul>
            )
          }
        </Async>
      </section>
    </div>
  )
}
