import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from 'react'
import { MockRepository } from '../data/mockRepository'
import { RemoteRepository } from '../data/remoteRepository'
import type { AdminRepository } from '../data/repository'
import type { Lang } from '../data/types'
import { strings, type Strings } from '../i18n/strings'

/** `VITE_API_MODE=remote` plus `VITE_API_BASE_URL` talks to FastAPI. */
export function createRepository(): AdminRepository {
  const env = import.meta.env
  return env.VITE_API_MODE === 'remote'
    ? new RemoteRepository(env.VITE_API_BASE_URL ?? 'http://localhost:8000', env.VITE_API_TOKEN)
    : new MockRepository()
}

type AppContext = {
  repo: AdminRepository
  lang: Lang
  t: Strings
  setLang: (lang: Lang) => void
}

const Ctx = createContext<AppContext | null>(null)
const langKey = 'mitr_admin_lang'

export function AppProvider({
  repo,
  children,
}: {
  repo: AdminRepository
  children: ReactNode
}) {
  const [lang, setLangState] = useState<Lang>(() =>
    localStorage.getItem(langKey) === 'en' ? 'en' : 'th',
  )
  const setLang = useCallback((l: Lang) => {
    localStorage.setItem(langKey, l)
    document.documentElement.lang = l
    setLangState(l)
  }, [])
  return (
    <Ctx.Provider value={{ repo, lang, t: strings[lang], setLang }}>
      {children}
    </Ctx.Provider>
  )
}

export function useApp() {
  const c = useContext(Ctx)
  if (!c) throw new Error('useApp outside AppProvider')
  return c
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
