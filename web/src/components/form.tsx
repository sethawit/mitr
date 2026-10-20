import type { ReactNode } from 'react'
import { useApp } from '../app/context'

const input =
  'w-full rounded-xl border bg-white px-3.5 py-2.5 text-[15px] outline-none transition placeholder:text-faint focus:border-teal focus:ring-2 focus:ring-teal/15'

/** Label above, the control, then a hint or the error under it. */
export function Field({
  label,
  hint,
  error,
  children,
}: {
  label: string
  hint?: string
  error?: string
  children: ReactNode
}) {
  return (
    <div className="flex flex-col gap-1.5">
      <span className="text-sm font-medium">{label}</span>
      {children}
      {error ? (
        <span role="alert" className="text-xs font-medium text-danger">
          {error}
        </span>
      ) : (
        hint && <span className="text-xs text-muted">{hint}</span>
      )}
    </div>
  )
}

export function TextInput({
  value,
  onChange,
  invalid,
  label,
  multiline,
  ...rest
}: {
  value: string
  onChange: (v: string) => void
  invalid?: boolean
  label?: string
  multiline?: boolean
  inputMode?: 'decimal' | 'numeric' | 'tel' | 'url' | 'text'
  placeholder?: string
  type?: 'text' | 'email' | 'password'
}) {
  const cls = `${input} ${invalid ? 'border-danger' : 'border-line'}`
  return multiline ? (
    <textarea
      aria-label={label}
      aria-invalid={invalid}
      rows={3}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      className={`${cls} resize-y`}
      {...rest}
    />
  ) : (
    <input
      aria-label={label}
      aria-invalid={invalid}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      className={cls}
      {...rest}
    />
  )
}

/** Thai (required where the field is) beside English (optional). */
export function BilingualField({
  label,
  th,
  en,
  onTh,
  onEn,
  error,
  hint,
  multiline,
}: {
  label: string
  th: string
  en: string
  onTh: (v: string) => void
  onEn: (v: string) => void
  error?: string
  hint?: string
  multiline?: boolean
}) {
  const { t } = useApp()
  return (
    <Field label={label} error={error} hint={hint}>
      <div className="grid gap-2 sm:grid-cols-2">
        <TextInput value={th} onChange={onTh} invalid={!!error} label={`${label} · ${t.fieldTh}`} placeholder={t.fieldTh} multiline={multiline} />
        <TextInput value={en} onChange={onEn} label={`${label} · ${t.fieldEn}`} placeholder={t.fieldEn} multiline={multiline} />
      </div>
    </Field>
  )
}

/** Pick any number of options; each is a pressed/unpressed chip. */
export function ToggleGroup({
  label,
  options,
  value,
  onChange,
}: {
  label: string
  options: { value: string; label: string }[]
  value: string[]
  onChange: (v: string[]) => void
}) {
  return (
    <div role="group" aria-label={label} className="flex flex-wrap gap-1.5">
      {options.map((o) => {
        const on = value.includes(o.value)
        return (
          <button
            type="button"
            key={o.value}
            aria-pressed={on}
            onClick={() => onChange(on ? value.filter((v) => v !== o.value) : [...value, o.value])}
            className={`rounded-full border px-3 py-1.5 text-[13px] font-medium transition active:scale-[0.97] ${
              on ? 'border-teal bg-teal text-white' : 'border-line bg-white text-ink hover:border-faint'
            }`}
          >
            {o.label}
          </button>
        )
      })}
    </div>
  )
}

/** Exactly one option, as a row of chips. */
export function ChoiceGroup<T extends string>({
  label,
  options,
  value,
  onChange,
}: {
  label: string
  options: { value: T; label: string }[]
  value: T
  onChange: (v: T) => void
}) {
  return (
    <div role="radiogroup" aria-label={label} className="flex flex-wrap gap-1.5">
      {options.map((o) => (
        <button
          type="button"
          role="radio"
          key={o.value}
          aria-checked={value === o.value}
          onClick={() => onChange(o.value)}
          className={`rounded-full border px-3 py-1.5 text-[13px] font-medium transition active:scale-[0.97] ${
            value === o.value ? 'border-teal bg-teal text-white' : 'border-line bg-white text-ink hover:border-faint'
          }`}
        >
          {o.label}
        </button>
      ))}
    </div>
  )
}
