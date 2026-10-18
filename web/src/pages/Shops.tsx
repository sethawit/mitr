import { ChatCircleText, Copy, MapPin, Phone, Storefront } from '@phosphor-icons/react'
import { useState } from 'react'
import { Link, useParams, useSearchParams } from 'react-router-dom'
import { useApp, useData } from '../app/context'
import { fmtBaht, telHref } from '../app/format'
import { SplitView } from '../components/Shell'
import {
  Async,
  BackLink,
  Card,
  Chips,
  EmptyState,
  KindBadge,
  SearchBox,
  SectionTitle,
  StatusDot,
  btnPrimary,
  btnSecondary,
} from '../components/ui'
import { pick, shopKinds, type Shop, type ShopKind } from '../data/types'

export function ShopsPage() {
  const { id } = useParams()
  const { t, lang } = useApp()
  const [params, setParams] = useSearchParams()
  const q = params.get('q') ?? ''
  const kind = (params.get('kind') as ShopKind | null) ?? undefined
  const set = (key: string, value: string | undefined) => {
    const next = new URLSearchParams(params)
    if (value) next.set(key, value)
    else next.delete(key)
    setParams(next, { replace: true })
  }
  const shops = useData((repo) => repo.listShops({ q, kind }), [q, kind])
  const query = params.toString() ? `?${params}` : ''

  return (
    <SplitView
      showDetail={!!id}
      list={
        <div className="space-y-3">
          <h1 className="text-2xl font-semibold tracking-tight">{t.shopsTitle}</h1>
          <SearchBox value={q} onChange={(v) => set('q', v)} placeholder={t.searchShop} label={t.searchShop} />
          <Chips
            label="kind"
            allLabel={t.all}
            value={kind}
            onChange={(v) => set('kind', v)}
            options={shopKinds.map((k) => ({ value: k, label: t.shopKind[k] }))}
          />
          <Async value={shops}>
            {(rows) =>
              rows.length === 0 ? (
                <EmptyState icon={<Storefront size={20} />} title={t.noShops} />
              ) : (
                <ul className="space-y-2">
                  {rows.map((s) => (
                    <li key={s.id}>
                      <Link
                        to={`/shops/${s.id}${query}`}
                        data-testid={`shop-${s.id}`}
                        className={`flex items-center justify-between gap-3 rounded-2xl border p-3.5 transition active:scale-[0.99] ${
                          s.id === id ? 'border-teal bg-sage/50' : 'border-line bg-white hover:border-faint'
                        }`}
                      >
                        <div className="min-w-0">
                          <p className="truncate font-semibold">{pick(s.name, lang)}</p>
                          <p className="text-sm text-muted">
                            {t.shopKind[s.kind]} · {pick(s.area, lang)}
                          </p>
                        </div>
                        <span className="shrink-0 font-mono text-sm">{fmtBaht(s.price, t)}</span>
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
        id ? (
          <ShopDetail id={id} back={`/shops${query}`} />
        ) : (
          <div className="sticky top-6">
            <EmptyState icon={<Storefront size={20} />} title={t.pickShop} />
          </div>
        )
      }
    />
  )
}

function ShopDetail({ id, back }: { id: string; back: string }) {
  const { t } = useApp()
  const shop = useData((repo) => repo.getShop(id), [id])
  return (
    <div>
      <BackLink to={back} />
      <Async value={shop} rows={3}>
        {(s) => (s ? <ShopBody shop={s} /> : <EmptyState icon={<Storefront size={20} />} title={t.noShops} />)}
      </Async>
    </div>
  )
}

function ShopBody({ shop }: { shop: Shop }) {
  const { t, lang } = useApp()
  const [copied, setCopied] = useState(false)
  const orders = useData((repo) => repo.requestsForShop(shop.id), [shop.id])
  const copy = async () => {
    await navigator.clipboard?.writeText(shop.phone)
    setCopied(true)
    setTimeout(() => setCopied(false), 1500)
  }

  return (
    <div className="space-y-4">
      <Card>
        <p className="text-sm font-medium text-teal">{t.shopKind[shop.kind]}</p>
        <h2 className="mt-1 text-2xl font-semibold tracking-tight">{pick(shop.name, lang)}</h2>
        <p className="mt-2 max-w-[60ch] text-muted">{pick(shop.detail, lang)}</p>

        <dl className="mt-5 grid gap-4 sm:grid-cols-3">
          <div>
            <dt className="text-xs text-muted">{t.price}</dt>
            <dd className="font-mono text-lg font-medium">{fmtBaht(shop.price, t)}</dd>
          </div>
          <div>
            <dt className="text-xs text-muted">{t.area}</dt>
            <dd className="font-medium">{pick(shop.area, lang)}</dd>
          </div>
          {shop.license && (
            <div>
              <dt className="text-xs text-muted">{t.license}</dt>
              <dd className="font-mono">{shop.license}</dd>
            </div>
          )}
          <div>
            <dt className="text-xs text-muted">{t.phone}</dt>
            <dd className="font-mono" data-testid="shop-phone">
              {shop.phone}
            </dd>
          </div>
        </dl>

        <div className="mt-6 flex flex-wrap gap-2">
          <a href={telHref(shop.phone)} className={btnPrimary} data-testid="shop-call">
            <Phone size={18} weight="fill" /> {t.call}
          </a>
          <Link to={`/chat/${shop.id}`} className={btnSecondary}>
            <ChatCircleText size={18} weight="bold" /> {t.chatWithShop}
          </Link>
          <button type="button" onClick={copy} className={btnSecondary}>
            <Copy size={18} weight="bold" /> {copied ? t.copied : t.copy}
          </button>
          <a
            href={`https://www.google.com/maps?q=${shop.lat},${shop.lng}`}
            target="_blank"
            rel="noreferrer"
            className={btnSecondary}
          >
            <MapPin size={18} weight="bold" /> {t.openMap}
          </a>
        </div>
      </Card>

      <Card>
        <SectionTitle>{t.ordersWithShop}</SectionTitle>
        <Async value={orders} rows={2}>
          {(rows) =>
            rows.length === 0 ? (
              <p className="text-sm text-muted">{t.noOrdersWithShop}</p>
            ) : (
              <ul className="divide-y divide-line">
                {rows.map((r) => (
                  <li key={r.id}>
                    <Link to={`/requests/${r.id}`} className="flex items-center justify-between gap-3 py-2.5 hover:text-teal">
                      <span className="font-medium">{pick(r.patient.name, lang)}</span>
                      <span className="flex items-center gap-3">
                        <KindBadge kind={r.kind} />
                        <StatusDot status={r.status} />
                      </span>
                    </Link>
                  </li>
                ))}
              </ul>
            )
          }
        </Async>
      </Card>
    </div>
  )
}
