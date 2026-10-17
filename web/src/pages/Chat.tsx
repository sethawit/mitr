import { ChatsCircle, PaperPlaneRight, Phone } from '@phosphor-icons/react'
import { AnimatePresence, motion } from 'motion/react'
import { useEffect, useRef, useState, type FormEvent } from 'react'
import { Link, useParams } from 'react-router-dom'
import { useApp, useData } from '../app/context'
import { fmtTime, telHref, timeAgo } from '../app/format'
import { SplitView } from '../components/Shell'
import { Async, BackLink, EmptyState, btnSecondary } from '../components/ui'
import { pick, type ChatMessage, type Shop } from '../data/types'

export function ChatPage() {
  const { shopId } = useParams()
  const { t, lang } = useApp()
  const threads = useData((repo) => repo.listThreads(), [])

  return (
    <SplitView
      showDetail={!!shopId}
      list={
        <div className="space-y-3">
          <h1 className="text-2xl font-semibold tracking-tight">{t.chatTitle}</h1>
          <Async value={threads}>
            {(rows) =>
              rows.length === 0 ? (
                <EmptyState
                  icon={<ChatsCircle size={20} />}
                  title={t.noThreads}
                  hint={t.noThreadsHint}
                  action={
                    <Link to="/shops" className={btnSecondary}>
                      {t.navShops}
                    </Link>
                  }
                />
              ) : (
                <ul className="space-y-2">
                  {rows.map(({ shop, last, unread }) => (
                    <li key={shop.id}>
                      <Link
                        to={`/chat/${shop.id}`}
                        data-testid={`thread-${shop.id}`}
                        className={`block rounded-2xl border p-3.5 transition active:scale-[0.99] ${
                          shop.id === shopId ? 'border-teal bg-sage/50' : 'border-line bg-white hover:border-faint'
                        }`}
                      >
                        <div className="flex items-start justify-between gap-3">
                          <p className="truncate font-semibold">{pick(shop.name, lang)}</p>
                          <span className="shrink-0 font-mono text-xs text-muted">
                            {last && timeAgo(last.at, t)}
                          </span>
                        </div>
                        <div className="mt-1 flex items-center gap-2">
                          <p className={`truncate text-sm ${unread ? 'font-semibold text-ink' : 'text-muted'}`}>
                            {last?.from === 'admin' && `${t.you}: `}
                            {last?.text}
                          </p>
                          {unread > 0 && (
                            <span className="ml-auto grid min-w-5 place-items-center rounded-full bg-teal px-1 font-mono text-[11px] text-white">
                              {unread}
                            </span>
                          )}
                        </div>
                      </Link>
                    </li>
                  ))}
                </ul>
              )
            }
          </Async>
        </div>
      }
      detail={
        shopId ? (
          <Conversation shopId={shopId} />
        ) : (
          <div className="sticky top-6">
            <EmptyState icon={<ChatsCircle size={20} />} title={t.pickThread} />
          </div>
        )
      }
    />
  )
}

function Conversation({ shopId }: { shopId: string }) {
  const { t } = useApp()
  const data = useData(
    async (repo) => ({
      shop: await repo.getShop(shopId),
      messages: await repo.listMessages(shopId),
      requests: await repo.requestsForShop(shopId),
    }),
    [shopId],
  )
  return (
    <div>
      <BackLink to="/chat" />
      <Async value={data} rows={4}>
        {({ shop, messages, requests }) =>
          shop ? (
            <Thread shop={shop} messages={messages} requests={requests} />
          ) : (
            <EmptyState icon={<ChatsCircle size={20} />} title={t.noThreads} />
          )
        }
      </Async>
    </div>
  )
}

function Thread({
  shop,
  messages,
  requests,
}: {
  shop: Shop
  messages: ChatMessage[]
  requests: { id: string; patient: { name: { th: string; en?: string } } }[]
}) {
  const { t, lang, repo } = useApp()
  const [text, setText] = useState('')
  const [about, setAbout] = useState(requests[0]?.id ?? '')
  const bottom = useRef<HTMLDivElement>(null)
  const last = messages.at(-1)
  const waiting = last?.from === 'admin'

  useEffect(() => {
    bottom.current?.scrollIntoView?.({ behavior: 'smooth', block: 'end' })
    repo.markRead(shop.id)
  }, [messages.length, repo, shop.id])

  const send = async (e: FormEvent) => {
    e.preventDefault()
    if (!text.trim()) return
    const body = text
    setText('')
    await repo.sendMessage(shop.id, body, about || undefined)
  }

  return (
    <section className="flex h-[calc(100dvh-180px)] min-h-[420px] flex-col overflow-hidden rounded-3xl border border-line bg-white md:h-[calc(100dvh-130px)]">
      <header className="flex items-center gap-3 border-b border-line px-5 py-3.5">
        <div className="min-w-0">
          <Link to={`/shops/${shop.id}`} className="block truncate font-semibold hover:text-teal">
            {pick(shop.name, lang)}
          </Link>
          <p className="text-xs text-muted">
            {t.shopKind[shop.kind]} · <span className="font-mono">{shop.phone}</span>
          </p>
        </div>
        <a href={telHref(shop.phone)} className={`${btnSecondary} ml-auto`}>
          <Phone size={16} weight="bold" /> {t.call}
        </a>
      </header>

      <div className="flex-1 space-y-2 overflow-y-auto bg-ivory px-4 py-5" data-testid="messages">
        <p className="mx-auto w-fit rounded-full bg-peach-soft px-3 py-1 text-xs text-peach-ink">{t.chatDemo}</p>
        <AnimatePresence initial={false}>
          {messages.map((m) => {
            const mine = m.from === 'admin'
            return (
              <motion.div
                key={m.id}
                initial={{ opacity: 0, y: 8, scale: 0.98 }}
                animate={{ opacity: 1, y: 0, scale: 1 }}
                transition={{ type: 'spring', stiffness: 260, damping: 24 }}
                className={`flex ${mine ? 'justify-end' : 'justify-start'}`}
              >
                <div
                  className={`max-w-[78%] rounded-2xl px-3.5 py-2 text-[15px] leading-relaxed ${
                    mine ? 'rounded-br-md bg-teal text-white' : 'rounded-bl-md border border-line bg-white'
                  }`}
                >
                  {m.requestId && (
                    <p className={`mb-0.5 text-[11px] ${mine ? 'text-white/70' : 'text-muted'}`}>
                      {t.about} {m.requestId}
                    </p>
                  )}
                  <p className="whitespace-pre-wrap">{m.text}</p>
                  <p className={`mt-0.5 text-right font-mono text-[11px] ${mine ? 'text-white/70' : 'text-faint'}`}>
                    {fmtTime(m.at)}
                  </p>
                </div>
              </motion.div>
            )
          })}
        </AnimatePresence>
        {waiting && (
          <p className="flex items-center gap-2 text-sm text-muted" data-testid="typing">
            <span className="flex gap-1">
              {[0, 1, 2].map((i) => (
                <span
                  key={i}
                  className="size-1.5 animate-bounce rounded-full bg-faint"
                  style={{ animationDelay: `${i * 120}ms` }}
                />
              ))}
            </span>
            {t.typing}
          </p>
        )}
        <div ref={bottom} />
      </div>

      <form onSubmit={send} className="space-y-2 border-t border-line p-3">
        {requests.length > 0 && (
          <label className="flex items-center gap-2 text-xs text-muted">
            {t.about}
            <select
              value={about}
              onChange={(e) => setAbout(e.target.value)}
              className="rounded-lg border border-line bg-white px-2 py-1 text-xs text-ink"
            >
              <option value="">{t.aboutNone}</option>
              {requests.map((r) => (
                <option key={r.id} value={r.id}>
                  {r.id} · {pick(r.patient.name, lang)}
                </option>
              ))}
            </select>
          </label>
        )}
        <div className="flex gap-2">
          <input
            value={text}
            onChange={(e) => setText(e.target.value)}
            placeholder={t.typeMessage}
            aria-label={t.typeMessage}
            className="h-11 min-w-0 flex-1 rounded-xl border border-line bg-ivory px-3.5 text-[15px] outline-none focus:border-teal focus:ring-2 focus:ring-teal/15"
          />
          <button
            type="submit"
            disabled={!text.trim()}
            aria-label={t.send}
            className="grid size-11 shrink-0 place-items-center rounded-xl bg-teal text-white transition hover:bg-teal-dark active:scale-95 disabled:opacity-40"
          >
            <PaperPlaneRight size={20} weight="fill" />
          </button>
        </div>
      </form>
    </section>
  )
}
