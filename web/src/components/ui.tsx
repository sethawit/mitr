import { MagnifyingGlass, X, ArrowLeft, CloudSlash } from '@phosphor-icons/react'
import type { ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { useApp, type Loadable } from '../app/context'
import type { RequestKind, RequestStatus } from '../data/types'

export function SearchBox({
  value,
  onChange,
  placeholder,
  label,
}: {
  value: string
  onChange: (v: string) => void
  placeholder: string
  label: string
}) {
  return (
    <label className="relative block">
      <span className="sr-only">{label}</span>
      <MagnifyingGlass
        size={18}
        weight="bold"
        className="pointer-events-none absolute top-1/2 left-3.5 -translate-y-1/2 text-faint"
      />
      <input
        type="search"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        className="h-11 w-full rounded-xl border border-line bg-white pr-10 pl-10 text-[15px] outline-none transition placeholder:text-faint focus:border-teal focus:ring-2 focus:ring-teal/15 [&::-webkit-search-cancel-button]:hidden"
      />
      {value && (
        <button
          type="button"
          aria-label="clear"
          onClick={() => onChange('')}
          className="absolute top-1/2 right-2 -translate-y-1/2 rounded-lg p-1.5 text-muted hover:bg-sunken"
        >
          <X size={16} weight="bold" />
        </button>
      )}
    </label>
  )
}

export function Chips<T extends string>({
  options,
  value,
  onChange,
  label,
  allLabel,
}: {
  options: { value: T; label: string }[]
  value: T | undefined
  onChange: (v: T | undefined) => void
  label: string
  allLabel: string
}) {
  const chip = (active: boolean) =>
    `shrink-0 rounded-full border px-3 py-1.5 text-[13px] font-medium transition active:scale-[0.97] ${
      active
        ? 'border-teal bg-teal text-white'
        : 'border-line bg-white text-ink hover:border-faint'
    }`
  return (
    <div role="group" aria-label={label} className="-mx-1 flex gap-1.5 overflow-x-auto px-1 pb-1">
      <button type="button" className={chip(value === undefined)} onClick={() => onChange(undefined)}>
        {allLabel}
      </button>
      {options.map((o) => (
        <button
          type="button"
          key={o.value}
          aria-pressed={value === o.value}
          className={chip(value === o.value)}
          onClick={() => onChange(value === o.value ? undefined : o.value)}
        >
          {o.label}
        </button>
      ))}
    </div>
  )
}

const kindTone: Record<RequestKind, string> = {
  passing: 'bg-peach-soft text-peach-ink ring-peach',
  passing_dispute: 'bg-peach-soft text-peach-ink ring-peach',
  funeral_order: 'bg-sage text-teal-dark ring-sage',
  lawyer: 'bg-sunken text-ink ring-line',
  cleaning: 'bg-sunken text-ink ring-line',
  organize: 'bg-sunken text-ink ring-line',
  therapy: 'bg-sage text-teal-dark ring-sage',
  grief: 'bg-sage text-teal-dark ring-sage',
  concierge: 'bg-peach-soft text-peach-ink ring-peach',
  insurance: 'bg-sage text-teal-dark ring-teal/20',
}

export function KindBadge({ kind }: { kind: RequestKind }) {
  const { t } = useApp()
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ring-inset ${kindTone[kind]}`}
    >
      {kind === 'passing' && (
        <span className="relative flex size-1.5">
          <span className="absolute inline-flex size-full animate-ping rounded-full bg-peach-ink opacity-60" />
          <span className="relative inline-flex size-1.5 rounded-full bg-peach-ink" />
        </span>
      )}
      {t.kind[kind]}
    </span>
  )
}

const statusTone: Record<RequestStatus, string> = {
  new: 'bg-teal',
  in_progress: 'bg-peach-ink',
  done: 'bg-faint',
}

export function StatusDot({ status }: { status: RequestStatus }) {
  const { t } = useApp()
  return (
    <span className="inline-flex items-center gap-1.5 text-xs font-medium text-muted">
      <span className={`size-2 rounded-full ${statusTone[status]}`} />
      {t.status[status]}
    </span>
  )
}

export function EmptyState({
  icon,
  title,
  hint,
  action,
}: {
  icon: ReactNode
  title: string
  hint?: string
  action?: ReactNode
}) {
  return (
    <div className="flex flex-col items-start gap-2 rounded-2xl border border-dashed border-line p-6">
      <span className="grid size-10 place-items-center rounded-xl bg-sunken text-muted">{icon}</span>
      <p className="font-semibold">{title}</p>
      {hint && <p className="text-sm text-muted">{hint}</p>}
      {action}
    </div>
  )
}

export function Skeleton({ rows = 5 }: { rows?: number }) {
  return (
    <div className="space-y-2" aria-busy="true">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="h-[72px] animate-pulse rounded-2xl bg-sunken" />
      ))}
    </div>
  )
}

/** Renders loading / error / data for a [Loadable]. */
export function Async<T>({
  value,
  children,
  rows,
}: {
  value: Loadable<T>
  children: (data: T) => ReactNode
  rows?: number
}) {
  const { t } = useApp()
  if (value.state === 'loading') return <Skeleton rows={rows} />
  if (value.state === 'error')
    return (
      <div className="rounded-2xl bg-[#f6e4e1] p-4 text-sm">
        <p className="flex items-center gap-2 font-semibold text-danger">
          <CloudSlash size={18} /> {t.loadFailed}
        </p>
        <p className="mt-1 text-muted">{value.error.message}</p>
        <button
          type="button"
          onClick={value.retry}
          className="mt-3 rounded-lg border border-line bg-white px-3 py-1.5 font-medium"
        >
          {t.retry}
        </button>
      </div>
    )
  return <>{children(value.data)}</>
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return (
    <section
      className={`rounded-3xl border border-line/80 bg-white p-5 shadow-[0_18px_40px_-24px_rgba(36,59,53,0.18)] ${className}`}
    >
      {children}
    </section>
  )
}

export function SectionTitle({ children }: { children: ReactNode }) {
  return <h3 className="mb-3 text-xs font-semibold tracking-wide text-muted uppercase">{children}</h3>
}

export function BackLink({ to }: { to: string }) {
  const { t } = useApp()
  return (
    <Link
      to={to}
      className="mb-3 inline-flex items-center gap-1.5 text-sm font-medium text-teal md:hidden"
    >
      <ArrowLeft size={16} weight="bold" /> {t.back}
    </Link>
  )
}

export const btnPrimary =
  'inline-flex items-center justify-center gap-2 rounded-xl bg-teal px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-teal-dark active:scale-[0.98] disabled:opacity-50'
export const btnSecondary =
  'inline-flex items-center justify-center gap-2 rounded-xl border border-line bg-white px-4 py-2.5 text-sm font-semibold text-ink transition hover:border-faint active:scale-[0.98] disabled:opacity-50'
