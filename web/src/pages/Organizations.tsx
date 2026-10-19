import { ArrowsClockwise, Buildings, Copy, Key, Plus } from '@phosphor-icons/react'
import { useState } from 'react'
import { useApp, useData } from '../app/context'
import { fmtDateTime } from '../app/format'
import { ChoiceGroup, Field, TextInput } from '../components/form'
import { Async, Card, EmptyState, btnPrimary, btnSecondary } from '../components/ui'
import { orgKinds, type OrgKind, type OrgStats } from '../data/types'

const statKeys: (keyof OrgStats)[] = [
  'members',
  'issuedInvitations',
  'plans',
  'livingWillsDone',
  'funeralsArranged',
  'therapyBookings',
  'casesSupported',
]

export function OrganizationsPage() {
  const { t, lang, repo } = useApp()
  const [tick, setTick] = useState(0)
  const orgs = useData((r) => r.listOrganizations(), [tick])
  const [name, setName] = useState('')
  const [kind, setKind] = useState<OrgKind>('insurer')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  // A new key is shown once, beside the organisation it belongs to.
  const [shownKey, setShownKey] = useState<{ id: string; key: string }>()

  const create = async () => {
    if (!name.trim()) {
      setError(t.errRequired)
      return
    }
    setBusy(true)
    setError(undefined)
    try {
      const org = await repo.createOrganization({ name: name.trim(), kind })
      setShownKey({ id: org.id, key: org.apiKey! })
      setName('')
      setTick((n) => n + 1)
    } catch (e) {
      setError(t.saveFailed((e as Error).message))
    } finally {
      setBusy(false)
    }
  }
  const rotate = async (id: string) => {
    setShownKey({ id, key: await repo.rotateOrgKey(id) })
  }

  return (
    <div className="mx-auto max-w-[1100px] space-y-5 px-4 py-6 md:px-8">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">{t.orgsTitle}</h1>
        <p className="mt-1 max-w-[75ch] text-sm text-muted">{t.orgsHint}</p>
      </div>
      <Card>
        <form
          className="grid gap-4 md:grid-cols-[1fr_auto_auto] md:items-end"
          onSubmit={(e) => {
            e.preventDefault()
            void create()
          }}
        >
          <Field label={t.orgName} error={error}>
            <TextInput value={name} onChange={setName} invalid={!!error} label={t.orgName} />
          </Field>
          <ChoiceGroup label={t.fKind} value={kind} onChange={setKind} options={orgKinds.map((k) => ({ value: k, label: t.orgKind[k] }))} />
          <button type="submit" disabled={busy} className={btnPrimary}>
            <Plus size={18} weight="bold" /> {t.createOrg}
          </button>
        </form>
      </Card>
      <Async value={orgs}>
        {(rows) =>
          rows.length === 0 ? (
            <EmptyState icon={<Buildings size={20} />} title={t.noOrgs} />
          ) : (
            <ul className="space-y-4">
              {rows.map((o) => (
                <li key={o.id}>
                  <Card>
                    <div className="flex flex-wrap items-start gap-3">
                      <div className="min-w-0 flex-1">
                        <p className="text-sm font-medium text-teal">{t.orgKind[o.kind]}</p>
                        <h2 className="text-xl font-semibold tracking-tight">{o.name}</h2>
                        <p className="mt-1 text-sm text-muted">
                          {t.joinCode} <span className="font-mono text-ink">{o.joinCode}</span> · {fmtDateTime(o.createdAt, lang)}
                        </p>
                      </div>
                      <button type="button" onClick={() => rotate(o.id)} className={btnSecondary} title={t.rotateKeyHint}>
                        <ArrowsClockwise size={18} weight="bold" /> {t.rotateKey}
                      </button>
                    </div>
                    {shownKey?.id === o.id && <KeyOnce apiKey={shownKey.key} />}
                    <dl className="mt-5 grid grid-cols-2 gap-x-6 gap-y-4 sm:grid-cols-4">
                      {statKeys.map((k) => (
                        <div key={k}>
                          <dt className="text-xs text-muted">{t.stat[k]}</dt>
                          <dd className="font-mono text-2xl font-medium">{o.stats[k]}</dd>
                        </div>
                      ))}
                    </dl>
                  </Card>
                </li>
              ))}
            </ul>
          )
        }
      </Async>
    </div>
  )
}

function KeyOnce({ apiKey }: { apiKey: string }) {
  const { t } = useApp()
  const [copied, setCopied] = useState(false)
  return (
    <div className="mt-4 rounded-2xl bg-peach-soft p-4">
      <p className="flex items-center gap-2 text-sm font-medium text-peach-ink">
        <Key size={16} weight="bold" /> {t.apiKeyOnce}
      </p>
      <div className="mt-2 flex flex-wrap items-center gap-2">
        <code className="min-w-0 flex-1 break-all rounded-lg bg-white px-3 py-2 font-mono text-sm" data-testid="api-key">
          {apiKey}
        </code>
        <button
          type="button"
          className={btnSecondary}
          onClick={async () => {
            await navigator.clipboard?.writeText(apiKey)
            setCopied(true)
          }}
        >
          <Copy size={16} weight="bold" /> {copied ? t.copied : t.copy}
        </button>
      </div>
    </div>
  )
}
