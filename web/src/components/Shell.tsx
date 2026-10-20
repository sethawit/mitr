import { AddressBook, Buildings, ChatsCircle, SignOut, SquaresFour, Storefront, Tray, UsersThree } from '@phosphor-icons/react'
import type { ReactNode } from 'react'
import { NavLink } from 'react-router-dom'
import { useApp, useData } from '../app/context'

/** The app icon: two overlapping circles, peach and ivory, on deep teal. */
export function BrandMark({ size = 36 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden>
      <rect width="100" height="100" rx="24" fill="#2F665B" />
      <circle cx="39" cy="53" r="25" fill="#F2C6AE" />
      <circle cx="61" cy="47" r="25" fill="#FAF7F2" />
      <clipPath id="mitr-left">
        <circle cx="39" cy="53" r="25" />
      </clipPath>
      <circle cx="61" cy="47" r="25" fill="#DCE8DF" clipPath="url(#mitr-left)" />
    </svg>
  )
}

function LangSwitch() {
  const { lang, setLang } = useApp()
  return (
    <div className="flex rounded-full border border-line bg-white p-0.5 font-mono text-xs">
      {(['th', 'en'] as const).map((l) => (
        <button
          key={l}
          type="button"
          aria-pressed={lang === l}
          onClick={() => setLang(l)}
          className={`rounded-full px-2.5 py-1 font-medium uppercase transition ${
            lang === l ? 'bg-ink text-ivory' : 'text-muted'
          }`}
        >
          {l}
        </button>
      ))}
    </div>
  )
}

function Badge({ n, tone }: { n: number; tone: 'teal' | 'peach' }) {
  if (n <= 0) return null
  return (
    <span
      className={`absolute -top-1 -right-2 grid min-w-5 place-items-center rounded-full px-1 font-mono text-[11px] font-medium text-white ${
        tone === 'peach' ? 'bg-peach-ink' : 'bg-teal'
      }`}
    >
      {n}
    </span>
  )
}

export function Shell({ children }: { children: ReactNode }) {
  const { t, signOut } = useApp()
  const counts = useData(async (repo) => {
    const [fresh, threads] = await Promise.all([
      repo.listRequests({ status: 'new' }),
      repo.listThreads(),
    ])
    return {
      newRequests: fresh.length,
      unread: threads.reduce((s, x) => s + x.unread, 0),
    }
  }, [])
  const c = counts.state === 'ready' ? counts.data : { newRequests: 0, unread: 0 }

  const me = useData((repo) => repo.whoAmI(), [])
  const isAdmin = me.state === 'ready' && me.data.role === 'admin'

  const items = [
    { to: '/dashboard', label: t.navDashboard, icon: SquaresFour, badge: null },
    { to: '/requests', label: t.navRequests, icon: Tray, badge: <Badge n={c.newRequests} tone="peach" /> },
    { to: '/shops', label: t.navShops, icon: Storefront, badge: null },
    { to: '/chat', label: t.navChat, icon: ChatsCircle, badge: <Badge n={c.unread} tone="teal" /> },
    { to: '/directory', label: t.navDirectory, icon: AddressBook, badge: null },
    ...(isAdmin
      ? [
          { to: '/organizations', label: t.navOrgs, icon: Buildings, badge: null },
          { to: '/team', label: t.navTeam, icon: UsersThree, badge: null },
        ]
      : []),
  ]
  // Phones show the first five; the rest stay reachable on wider screens.
  const phoneItems = items.slice(0, 5)

  return (
    <div className="min-h-[100dvh] md:grid md:grid-cols-[96px_1fr]">
      <aside className="sticky top-0 hidden h-[100dvh] flex-col items-center gap-2 border-r border-line bg-white py-5 md:flex">
        <BrandMark />
        <nav className="mt-6 flex flex-col gap-1">
          {items.map(({ to, label, icon: Icon, badge }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `flex w-20 flex-col items-center gap-1 rounded-2xl py-2.5 text-xs font-medium transition ${
                  isActive ? 'bg-sage text-teal-dark' : 'text-muted hover:bg-sunken'
                }`
              }
            >
              {({ isActive }) => (
                <>
                  <span className="relative">
                    <Icon size={24} weight={isActive ? 'fill' : 'regular'} />
                    {badge}
                  </span>
                  {label}
                </>
              )}
            </NavLink>
          ))}
        </nav>
        <div className="mt-auto flex flex-col items-center gap-3">
          <LangSwitch />
          <button type="button" onClick={signOut} className="rounded-lg p-2 text-muted hover:bg-sunken" aria-label={t.signOut} title={t.signOut}>
            <SignOut size={20} />
          </button>
        </div>
      </aside>

      <div className="flex min-w-0 flex-col pb-20 md:pb-0">
        <header className="flex items-center gap-3 border-b border-line px-4 py-3 md:px-8">
          <span className="md:hidden">
            <BrandMark size={30} />
          </span>
          <p className="text-lg font-semibold text-teal">
            {t.brand} <span className="font-normal text-muted">· {t.admin}</span>
          </p>
          <span className="ml-auto flex items-center gap-2 md:hidden">
            <LangSwitch />
            <button type="button" onClick={signOut} className="rounded-lg p-1.5 text-muted" aria-label={t.signOut}>
              <SignOut size={18} />
            </button>
          </span>
        </header>
        <main className="min-w-0 flex-1">{children}</main>
      </div>

      <nav className="fixed inset-x-0 bottom-0 z-20 grid grid-cols-5 border-t border-line bg-white/95 backdrop-blur md:hidden">
        {phoneItems.map(({ to, label, icon: Icon, badge }) => (
          <NavLink
            key={to}
            to={to}
            className={({ isActive }) =>
              `flex flex-col items-center gap-0.5 py-2.5 text-xs font-medium ${
                isActive ? 'text-teal' : 'text-muted'
              }`
            }
          >
            {({ isActive }) => (
              <>
                <span className="relative">
                  <Icon size={24} weight={isActive ? 'fill' : 'regular'} />
                  {badge}
                </span>
                {label}
              </>
            )}
          </NavLink>
        ))}
      </nav>
    </div>
  )
}

/** List on the left, detail on the right; on phones one at a time. */
export function SplitView({
  list,
  detail,
  showDetail,
}: {
  list: ReactNode
  detail: ReactNode
  showDetail: boolean
}) {
  return (
    <div className="mx-auto grid max-w-[1400px] gap-6 px-4 py-6 md:grid-cols-[minmax(320px,400px)_1fr] md:px-8">
      <div className={showDetail ? 'hidden md:block' : ''}>{list}</div>
      <div className={showDetail ? '' : 'hidden md:block'}>{detail}</div>
    </div>
  )
}
