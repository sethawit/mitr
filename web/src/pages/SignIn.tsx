import { SignIn as SignInIcon } from '@phosphor-icons/react'
import { useState } from 'react'
import { signIn, useLang } from '../app/context'
import { BrandMark } from '../components/Shell'
import { Field, TextInput } from '../components/form'
import { btnPrimary } from '../components/ui'

/** Email and password, for staff (`/admin/auth/signin`) or partners. */
export function SignInPage({
  who,
  onToken,
}: {
  who: 'staff' | 'partner'
  onToken: (token: string) => void
}) {
  const { t, lang, setLang } = useLang()
  const title = who === 'staff' ? t.signInTitle : t.partnerSignInTitle
  const path = who === 'staff' ? '/api/v1/admin/auth/signin' : '/api/v1/partner/auth/signin'
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  const submit = async () => {
    setBusy(true)
    setError(undefined)
    const r = await signIn(path, email.trim(), password)
    setBusy(false)
    if ('token' in r) onToken(r.token)
    else setError(r.error === 'wrong' ? t.wrongCredentials : r.error === 'busy' ? t.tooManyAttempts : t.loadFailed)
  }

  return (
    <main className="grid min-h-[100dvh] place-items-center px-4 py-10">
      <form
        className="w-full max-w-sm space-y-5 rounded-3xl border border-line/80 bg-white p-6 shadow-[0_18px_40px_-24px_rgba(36,59,53,0.18)]"
        onSubmit={(e) => {
          e.preventDefault()
          void submit()
        }}
      >
        <div className="flex items-center gap-3">
          <BrandMark size={40} />
          <h1 className="text-xl font-semibold tracking-tight">{title}</h1>
          <button
            type="button"
            onClick={() => setLang(lang === 'th' ? 'en' : 'th')}
            className="ml-auto rounded-full border border-line px-2.5 py-1 font-mono text-xs uppercase text-muted"
          >
            {lang === 'th' ? 'en' : 'th'}
          </button>
        </div>
        <Field label={t.email}>
          <TextInput value={email} onChange={setEmail} label={t.email} inputMode="text" />
        </Field>
        <Field label={t.password} error={error}>
          <input
            type="password"
            aria-label={t.password}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            autoComplete="current-password"
            className="w-full rounded-xl border border-line bg-white px-3.5 py-2.5 text-[15px] outline-none focus:border-teal focus:ring-2 focus:ring-teal/15"
          />
        </Field>
        <button type="submit" disabled={busy || !email || !password} className={`${btnPrimary} w-full`}>
          <SignInIcon size={18} weight="bold" /> {busy ? t.signingIn : t.signIn}
        </button>
      </form>
    </main>
  )
}
