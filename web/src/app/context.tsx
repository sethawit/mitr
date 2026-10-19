import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react'
import { RemoteRepository } from '../data/remoteRepository'
import type { AdminRepository } from '../data/repository'
import type { Lang } from '../data/types'
import { strings, type Strings } from '../i18n/strings'

export const apiBase = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:8000').replace(/\/$/, '')

/** Signs a staff member in; the token lives in this browser tab's storage. */
export async function signIn(
  path: string,
  email: string,
  password: string,
): Promise<{ token: string } | { error: 'wrong' | 'busy' | 'other'; message?: string }> {
  try {
    const res = await fetch(`${apiBase}${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    })
    if (res.status === 401) return { error: 'wrong' }
    if (res.status === 429) return { error: 'busy' }
    if (!res.ok) return { error: 'other', message: `HTTP ${res.status}` }
    return { token: (await res.json()).token }
  } catch (e) {
    return { error: 'other', message: (e as Error).message }
  }
}

/** A signed-in token kept for this browser tab only. */
export function storedToken(key: string) {
  const read = () => {
    try {
      return sessionStorage.getItem(key)
    } catch {
      return null
    }
  }
  const write = (token: string | null) => {
    try {
      if (token) sessionStorage.setItem(key, token)
      else sessionStorage.removeItem(key)
    } catch {
      // Private mode without storage: the session lasts until reload.
    }
  }
  return { read, write }
}

type LangContext = { lang: Lang; t: Strings; setLang: (lang: Lang) => void }
const LangCtx = createContext<LangContext | null>(null)
const langKey = 'mitr_admin_lang'

export function LangProvider({ children }: { children: ReactNode }) {
  const [lang, setLangState] = useState<Lang>(() => {
    try {
      return localStorage.getItem(langKey) === 'en' ? 'en' : 'th'
    } catch {
      return 'th'
    }
  })
  const setLang = useCallback((l: Lang) => {
    try {
      localStorage.setItem(langKey, l)
    } catch {
      // Not remembered; still switches now.
    }
    document.documentElement.lang = l
    setLangState(l)
  }, [])
  return <LangCtx.Provider value={{ lang, t: strings[lang], setLang }}>{children}</LangCtx.Provider>
}

export function useLang() {
  const c = useContext(LangCtx)
  if (!c) throw new Error('useLang outside LangProvider')
  return c
}

type StaffContext = { repo: AdminRepository; signOut: () => void }
const StaffCtx = createContext<StaffContext | null>(null)
const staffToken = storedToken('mitr_admin_token')

/** Staff session: the sign-in screen until there is a token, then the console. */
export function StaffProvider({
  children,
  signInScreen,
}: {
  children: ReactNode
  signInScreen: (onToken: (token: string) => void) => ReactNode
}) {
  const [token, setToken] = useState<string | null>(staffToken.read)
  const signOut = useCallback(() => {
    staffToken.write(null)
    setToken(null)
  }, [])
  const repo = useMemo(
    () => (token ? new RemoteRepository(apiBase, token, signOut) : null),
    [token, signOut],
  )
  if (!repo)
    return (
      <>
        {signInScreen((tok) => {
          staffToken.write(tok)
          setToken(tok)
        })}
      </>
    )
  return <StaffCtx.Provider value={{ repo, signOut }}>{children}</StaffCtx.Provider>
}

/** Language plus the staff session, for console pages. */
export function useApp() {
  const staff = useContext(StaffCtx)
  if (!staff) throw new Error('useApp outside StaffProvider')
  return { ...useLang(), ...staff }
}

export type Loadable<T> =
  | { state: 'loading' }
  | { state: 'error'; error: Error; retry: () => void }
  | { state: 'ready'; data: T }

/** Loads [fn] and reloads whenever the repository reports a change or
 * [deps] change. Keeps showing the last data while reloading. */
export function useData<T>(fn: (repo: AdminRepository) => Promise<T>, deps: unknown[]): Loadable<T> {
  const { repo } = useApp()
  const [result, setResult] = useState<Loadable<T>>({ state: 'loading' })
  const [tick, setTick] = useState(0)

  useEffect(() => repo.subscribe(() => setTick((n) => n + 1)), [repo])

  useEffect(() => {
    let live = true
    fn(repo).then(
      (data) => live && setResult({ state: 'ready', data }),
      (error: Error) =>
        live && setResult({ state: 'error', error, retry: () => setTick((n) => n + 1) }),
    )
    return () => {
      live = false
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [repo, tick, ...deps])

  return result
}
