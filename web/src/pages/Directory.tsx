import { AddressBook, Eye, EyeSlash, FloppyDisk, MapPin, Plus, Star, Trash } from '@phosphor-icons/react'
import { useState, type ReactNode } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { useApp, useData, type Loadable } from '../app/context'
import {
  bilingual,
  fmtLocation,
  linesToList,
  listToLines,
  mapUrl,
  parseLocation,
  priceTags,
  toNumber,
  vendorTags,
} from '../app/directory'
import { fmtBaht } from '../app/format'
import { SplitView } from '../components/Shell'
import { BilingualField, ChoiceGroup, Field, TextInput, ToggleGroup } from '../components/form'
import { Async, BackLink, Card, EmptyState, SearchBox, SectionTitle, btnPrimary, btnSecondary } from '../components/ui'
import type { AdminRepository } from '../data/repository'
import {
  funeralKinds,
  therapySpecialties,
  type Bilingual,
  type DirTherapist,
  type DirVendor,
  type FuneralKind,
  type Lang,
  type Place,
  type PlaceKind,
} from '../data/types'

type Tab = 'vendors' | 'therapists' | 'areas' | 'hospitals'
const tabs: Tab[] = ['vendors', 'therapists', 'areas', 'hospitals']

const say = (b: Partial<Bilingual> | undefined, lang: Lang) =>
  (lang === 'en' ? b?.en || b?.th : b?.th) ?? ''

const has = (b: Partial<Bilingual>, q: string) =>
  [b.th, b.en].some((x) => x?.toLowerCase().includes(q.trim().toLowerCase()))

type Row = { id: string; name: Partial<Bilingual>; sub: string; right?: string; active: boolean }

export function DirectoryPage() {
  const { tab: rawTab, id } = useParams()
  const tab: Tab = tabs.includes(rawTab as Tab) ? (rawTab as Tab) : 'vendors'
  const [tick, setTick] = useState(0)
  const changed = () => setTick((n) => n + 1)
  const props = { id, tick, changed }
  if (tab === 'vendors') return <VendorsTab {...props} />
  if (tab === 'therapists') return <TherapistsTab {...props} />
  return <PlacesTab key={tab} kind={tab} {...props} />
}

type TabProps = { id?: string; tick: number; changed: () => void }

function VendorsTab({ id, tick, changed }: TabProps) {
  const { t, lang } = useApp()
  const list = useData((repo) => repo.listVendors(), [tick])
  return (
    <Layout
      tab="vendors"
      id={id}
      rows={list}
      toRow={(v: DirVendor) => ({
        id: v.id,
        name: v.name,
        sub: `${t.shopKind[v.kind]} · ${say(v.area, lang)}`,
        right: fmtBaht(v.price, t),
        active: v.active,
      })}
      editor={(v) => <VendorEditor key={v?.id ?? 'new'} vendor={v} changed={changed} />}
    />
  )
}

function TherapistsTab({ id, tick, changed }: TabProps) {
  const { t } = useApp()
  const list = useData((repo) => repo.listTherapists(), [tick])
  return (
    <Layout
      tab="therapists"
      id={id}
      rows={list}
      toRow={(x: DirTherapist) => ({
        id: x.id,
        name: x.name,
        sub: x.specialties.map((s) => t.specialty[s]).join(', '),
        right: fmtBaht(x.pricePerSession, t),
        active: x.active,
      })}
      editor={(x) => <TherapistEditor key={x?.id ?? 'new'} therapist={x} changed={changed} />}
    />
  )
}

function PlacesTab({ kind, id, tick, changed }: TabProps & { kind: PlaceKind }) {
  const list = useData((repo) => repo.listPlaces(kind), [kind, tick])
  return (
    <Layout
      tab={kind}
      id={id}
      rows={list}
      toRow={(p: Place) => ({ id: p.id, name: p.name, sub: fmtLocation(p.lat, p.lng), active: p.active })}
      editor={(p) => <PlaceEditor key={p?.id ?? 'new'} kind={kind} place={p} changed={changed} />}
    />
  )
}

/** Tabs and the searchable list on the left; the editor on the right. */
function Layout<T extends { id: string }>({
  tab,
  id,
  rows,
  toRow,
  editor,
}: {
  tab: Tab
  id?: string
  rows: Loadable<T[]>
  toRow: (x: T) => Row
  editor: (x: T | undefined) => ReactNode
}) {
  const { t, lang } = useApp()
  const [q, setQ] = useState('')
  const [showHidden, setShowHidden] = useState(false)
  const base = `/directory/${tab}`

  const detail = !id ? (
    <div className="sticky top-6">
      <EmptyState icon={<AddressBook size={20} />} title={t.pickEntry} />
    </div>
  ) : (
    <div>
      <BackLink to={base} />
      <Async value={rows} rows={4}>
        {(all) => {
          if (id === 'new') return editor(undefined)
          const entry = all.find((x) => x.id === id)
          return entry ? editor(entry) : <EmptyState icon={<AddressBook size={20} />} title={t.noEntries} />
        }}
      </Async>
    </div>
  )

  return (
    <SplitView
      showDetail={!!id}
      list={
        <div className="space-y-3">
          <h1 className="text-2xl font-semibold tracking-tight">{t.dirTitle}</h1>
          <nav aria-label={t.dirTitle} className="grid grid-cols-2 gap-1 rounded-2xl bg-sunken p-1 sm:grid-cols-4">
            {tabs.map((x) => (
              <Link
                key={x}
                to={`/directory/${x}`}
                aria-current={x === tab ? 'page' : undefined}
                className={`rounded-xl px-2 py-2 text-center text-[13px] font-medium transition ${
                  x === tab ? 'bg-white text-teal-dark shadow-sm' : 'text-muted hover:text-ink'
                }`}
              >
                {t.dirTab[x]}
              </Link>
            ))}
          </nav>
          <p className="text-sm text-muted">{t.dirHint[tab]}</p>
          <div className="flex gap-2">
            <div className="flex-1">
              <SearchBox value={q} onChange={setQ} placeholder={t.searchDir} label={t.searchDir} />
            </div>
            <Link to={`${base}/new`} className={btnPrimary} data-testid="dir-add">
              <Plus size={18} weight="bold" /> {t.add}
            </Link>
          </div>
          <label className="flex items-center gap-2 text-sm text-muted">
            <input type="checkbox" checked={showHidden} onChange={(e) => setShowHidden(e.target.checked)} className="accent-teal" />
            {t.showHidden}
          </label>
          <Async value={rows}>
            {(all) => {
              const shown = all
                .map(toRow)
                .filter((r) => (showHidden || r.active) && (!q.trim() || has(r.name, q)))
                .sort((a, b) => say(a.name, lang).localeCompare(say(b.name, lang), lang))
              if (shown.length === 0)
                return (
                  <EmptyState
                    icon={<AddressBook size={20} />}
                    title={t.noEntries}
                    hint={all.length === 0 ? t.noEntriesHint : undefined}
                  />
                )
              return (
                <ul className="space-y-2">
                  {shown.map((r) => (
                    <li key={r.id}>
                      <Link
                        to={`${base}/${r.id}`}
                        className={`flex items-center justify-between gap-3 rounded-2xl border p-3.5 transition active:scale-[0.99] ${
                          r.id === id ? 'border-teal bg-sage/50' : 'border-line bg-white hover:border-faint'
                        } ${r.active ? '' : 'opacity-60'}`}
                      >
                        <div className="min-w-0">
                          <p className="truncate font-semibold">{say(r.name, lang)}</p>
                          <p className="truncate text-sm text-muted">
                            {!r.active && <span className="mr-1.5 font-medium text-peach-ink">{t.hidden} ·</span>}
                            {r.sub}
                          </p>
                        </div>
                        {r.right && <span className="shrink-0 font-mono text-sm">{r.right}</span>}
                      </Link>
                    </li>
                  ))}
                </ul>
              )
            }}
          </Async>
        </div>
      }
      detail={detail}
    />
  )
}

// ------------------------------------------------------------------- editing

type Errors = Record<string, string>

/** Save, hide and show again, shared by every editor. */
function useEditor<T extends { id: string; active: boolean }>(
  tab: Tab,
  entry: T | undefined,
  changed: () => void,
) {
  const { repo, t } = useApp()
  const navigate = useNavigate()
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState<{ ok: boolean; text: string }>()
  const run = async (
    action: (repo: AdminRepository) => Promise<unknown>,
    after?: (result: unknown) => void,
    done = t.saved,
  ) => {
    setBusy(true)
    setMessage(undefined)
    try {
      const result = await action(repo)
      changed()
      setMessage({ ok: true, text: done })
      after?.(result)
    } catch (e) {
      setMessage({ ok: false, text: t.saveFailed((e as Error).message) })
    } finally {
      setBusy(false)
    }
  }
  const save = (action: (repo: AdminRepository) => Promise<T>) =>
    run(action, (saved) => {
      if (!entry) navigate(`/directory/${tab}/${(saved as T).id}`, { replace: true })
    })
  return { busy, message, run, save }
}

function EditorCard({
  title,
  entry,
  busy,
  message,
  onSave,
  onHide,
  children,
}: {
  title: string
  entry?: { active: boolean }
  busy: boolean
  message?: { ok: boolean; text: string }
  onSave: () => void
  onHide: () => void
  children: ReactNode
}) {
  const { t } = useApp()
  return (
    <Card>
      <form
        className="space-y-5"
        noValidate
        onSubmit={(e) => {
          e.preventDefault()
          onSave()
        }}
      >
        <h2 className="text-xl font-semibold tracking-tight">{title}</h2>
        {entry && !entry.active && (
          <p className="rounded-xl bg-peach-soft px-3.5 py-2.5 text-sm text-peach-ink">{t.hiddenNote}</p>
        )}
        {children}
        <div className="flex flex-wrap items-center gap-2 border-t border-line pt-4">
          <button type="submit" disabled={busy} className={btnPrimary} data-testid="dir-save">
            {entry && !entry.active ? <Eye size={18} weight="bold" /> : <FloppyDisk size={18} weight="bold" />}
            {busy ? t.saving : entry && !entry.active ? `${t.save} · ${t.restore}` : t.save}
          </button>
          {entry?.active && (
            <button type="button" disabled={busy} onClick={onHide} className={btnSecondary}>
              <EyeSlash size={18} weight="bold" /> {t.hide}
            </button>
          )}
          {message && (
            <span role="status" className={`text-sm font-medium ${message.ok ? 'text-teal' : 'text-danger'}`}>
              {message.text}
            </span>
          )}
        </div>
      </form>
    </Card>
  )
}

function LocationField({ value, onChange, error }: { value: string; onChange: (v: string) => void; error?: string }) {
  const { t } = useApp()
  const loc = parseLocation(value)
  return (
    <Field label={t.fLocation} hint={t.fLocationHint} error={error}>
      <div className="flex gap-2">
        <div className="flex-1">
          <TextInput value={value} onChange={onChange} invalid={!!error} label={t.fLocation} placeholder="13.7563, 100.5018" />
        </div>
        {loc && (
          <a href={mapUrl(loc.lat, loc.lng)} target="_blank" rel="noreferrer" className={btnSecondary}>
            <MapPin size={18} weight="bold" /> {t.openMap}
          </a>
        )}
      </div>
    </Field>
  )
}

const need = (t: ReturnType<typeof useApp>['t'], e: Errors, key: string, ok: boolean, msg = t.errRequired) => {
  if (!ok) e[key] = msg
}

function PlaceEditor({ kind, place, changed }: { kind: PlaceKind; place?: Place; changed: () => void }) {
  const { t, lang } = useApp()
  const [nameTh, setNameTh] = useState(place?.name.th ?? '')
  const [nameEn, setNameEn] = useState(place?.name.en ?? '')
  const [loc, setLoc] = useState(place ? fmtLocation(place.lat, place.lng) : '')
  const [errors, setErrors] = useState<Errors>({})
  const { busy, message, run, save } = useEditor(kind, place, changed)

  const submit = () => {
    const e: Errors = {}
    const at = parseLocation(loc)
    need(t, e, 'name', !!nameTh.trim())
    need(t, e, 'loc', !!at, t.errLocation)
    setErrors(e)
    if (Object.keys(e).length || !at) return
    save((repo) => repo.savePlace(kind, place?.id, { name: bilingual(nameTh, nameEn), ...at }))
  }

  return (
    <EditorCard
      title={place ? say(place.name, lang) : t.newEntry}
      entry={place}
      busy={busy}
      message={message}
      onSave={submit}
      onHide={() => run((repo) => repo.hidePlace(kind, place!.id), undefined, t.hiddenDone)}
    >
      <BilingualField label={t.fName} th={nameTh} en={nameEn} onTh={setNameTh} onEn={setNameEn} error={errors.name} />
      <LocationField value={loc} onChange={setLoc} error={errors.loc} />
    </EditorCard>
  )
}

function VendorEditor({ vendor, changed }: { vendor?: DirVendor; changed: () => void }) {
  const { t, lang } = useApp()
  const [kind, setKind] = useState<FuneralKind>(vendor?.kind ?? 'temple')
  const [nameTh, setNameTh] = useState(vendor?.name.th ?? '')
  const [nameEn, setNameEn] = useState(vendor?.name.en ?? '')
  const [areaTh, setAreaTh] = useState(vendor?.area.th ?? '')
  const [areaEn, setAreaEn] = useState(vendor?.area.en ?? '')
  const [detailTh, setDetailTh] = useState(vendor?.detail.th ?? '')
  const [detailEn, setDetailEn] = useState(vendor?.detail.en ?? '')
  const [price, setPrice] = useState(vendor ? String(vendor.price) : '')
  const [phone, setPhone] = useState(vendor?.phone ?? '')
  const [loc, setLoc] = useState(vendor ? fmtLocation(vendor.lat, vendor.lng) : '')
  const [tags, setTags] = useState<string[]>(vendor?.tags ?? [])
  const [errors, setErrors] = useState<Errors>({})
  const { busy, message, run, save } = useEditor('vendors', vendor, changed)

  const tagOptions = [...vendorTags[kind], ...priceTags]
  const submit = () => {
    const e: Errors = {}
    const at = parseLocation(loc)
    const amount = toNumber(price)
    need(t, e, 'name', !!nameTh.trim())
    need(t, e, 'area', !!areaTh.trim())
    need(t, e, 'price', amount >= 0, t.errNumber)
    need(t, e, 'loc', !!at, t.errLocation)
    setErrors(e)
    if (Object.keys(e).length || !at) return
    save((repo) =>
      repo.saveVendor(vendor?.id, {
        kind,
        name: bilingual(nameTh, nameEn),
        area: bilingual(areaTh, areaEn),
        detail: bilingual(detailTh, detailEn),
        price: amount,
        phone: phone.trim(),
        ...at,
        // Tags of another kind would never match; keep only this kind's.
        tags: tags.filter((x) => tagOptions.includes(x)),
      }),
    )
  }

  return (
    <div className="space-y-4">
    <EditorCard
      title={vendor ? say(vendor.name, lang) : t.newEntry}
      entry={vendor}
      busy={busy}
      message={message}
      onSave={submit}
      onHide={() => run((repo) => repo.hideVendor(vendor!.id), undefined, t.hiddenDone)}
    >
      <Field label={t.fKind}>
        <ChoiceGroup
          label={t.fKind}
          value={kind}
          onChange={setKind}
          options={funeralKinds.map((k) => ({ value: k, label: t.shopKind[k] }))}
        />
      </Field>
      <BilingualField label={t.fName} th={nameTh} en={nameEn} onTh={setNameTh} onEn={setNameEn} error={errors.name} />
      <BilingualField label={t.fArea} th={areaTh} en={areaEn} onTh={setAreaTh} onEn={setAreaEn} error={errors.area} />
      <BilingualField label={t.fDetail} th={detailTh} en={detailEn} onTh={setDetailTh} onEn={setDetailEn} multiline />
      <div className="grid gap-5 sm:grid-cols-2">
        <Field label={t.fPrice} error={errors.price}>
          <TextInput value={price} onChange={setPrice} invalid={!!errors.price} label={t.fPrice} inputMode="decimal" />
        </Field>
        <Field label={t.fPhone}>
          <TextInput value={phone} onChange={setPhone} label={t.fPhone} inputMode="tel" />
        </Field>
      </div>
      <LocationField value={loc} onChange={setLoc} error={errors.loc} />
      <Field label={t.fTags} hint={t.fTagsHint}>
        <ToggleGroup label={t.fTags} value={tags} onChange={setTags} options={tagOptions.map((x) => ({ value: x, label: t.tag[x] }))} />
      </Field>
    </EditorCard>
    <PartnerLogins shopId={vendor?.id} />
    </div>
  )
}

function TherapistEditor({ therapist: x, changed }: { therapist?: DirTherapist; changed: () => void }) {
  const { t, lang } = useApp()
  const edu = listToLines(x?.education ?? [])
  const appr = listToLines(x?.approaches ?? [])
  const [f, setF] = useState({
    nameTh: x?.name.th ?? '',
    nameEn: x?.name.en ?? '',
    titleTh: x?.title.th ?? '',
    titleEn: x?.title.en ?? '',
    license: x?.licenseNo ?? '',
    photo: x?.photoUrl ?? '',
    years: x ? String(x.yearsExperience) : '0',
    clinicTh: x?.clinic.th ?? '',
    clinicEn: x?.clinic.en ?? '',
    areaTh: x?.area.th ?? '',
    areaEn: x?.area.en ?? '',
    phone: x?.phone ?? '',
    price: x ? String(x.pricePerSession) : '',
    loc: x ? fmtLocation(x.lat, x.lng) : '',
    workTh: x?.currentWork.th ?? '',
    workEn: x?.currentWork.en ?? '',
    bioTh: x?.bio.th ?? '',
    bioEn: x?.bio.en ?? '',
    availTh: x?.availability.th ?? '',
    availEn: x?.availability.en ?? '',
    eduTh: edu.th,
    eduEn: edu.en,
    apprTh: appr.th,
    apprEn: appr.en,
  })
  const [specialties, setSpecialties] = useState<string[]>(x?.specialties ?? [])
  const [languages, setLanguages] = useState<string[]>(x?.languages ?? ['th'])
  const [errors, setErrors] = useState<Errors>({})
  const { busy, message, run, save } = useEditor('therapists', x, changed)
  const set = (key: keyof typeof f) => (v: string) => setF((old) => ({ ...old, [key]: v }))

  const submit = () => {
    const e: Errors = {}
    const at = parseLocation(f.loc)
    const price = toNumber(f.price)
    const years = toNumber(f.years)
    need(t, e, 'name', !!f.nameTh.trim())
    need(t, e, 'license', !!f.license.trim())
    need(t, e, 'specialties', specialties.length > 0, t.errPickOne)
    need(t, e, 'languages', languages.length > 0, t.errPickOne)
    need(t, e, 'price', price >= 0, t.errNumber)
    need(t, e, 'years', Number.isInteger(years) && years >= 0, t.errNumber)
    need(t, e, 'loc', !!at, t.errLocation)
    setErrors(e)
    if (Object.keys(e).length || !at) return
    save((repo) =>
      repo.saveTherapist(x?.id, {
        name: bilingual(f.nameTh, f.nameEn),
        title: bilingual(f.titleTh, f.titleEn),
        licenseNo: f.license.trim(),
        photoUrl: f.photo.trim() || null,
        yearsExperience: years,
        currentWork: bilingual(f.workTh, f.workEn),
        bio: bilingual(f.bioTh, f.bioEn),
        education: linesToList(f.eduTh, f.eduEn),
        approaches: linesToList(f.apprTh, f.apprEn),
        availability: bilingual(f.availTh, f.availEn),
        specialties: specialties as DirTherapist['specialties'],
        languages,
        clinic: bilingual(f.clinicTh, f.clinicEn),
        area: bilingual(f.areaTh, f.areaEn),
        phone: f.phone.trim(),
        pricePerSession: price,
        ...at,
      }),
    )
  }

  return (
    <div className="space-y-4">
      <EditorCard
        title={x ? say(x.name, lang) : t.newEntry}
        entry={x}
        busy={busy}
        message={message}
        onSave={submit}
        onHide={() => run((repo) => repo.hideTherapist(x!.id), undefined, t.hiddenDone)}
      >
        <BilingualField label={t.fName} th={f.nameTh} en={f.nameEn} onTh={set('nameTh')} onEn={set('nameEn')} error={errors.name} />
        <BilingualField label={t.fTitle} th={f.titleTh} en={f.titleEn} onTh={set('titleTh')} onEn={set('titleEn')} />
        <div className="grid gap-5 sm:grid-cols-3">
          <Field label={t.fLicense} error={errors.license}>
            <TextInput value={f.license} onChange={set('license')} invalid={!!errors.license} label={t.fLicense} />
          </Field>
          <Field label={t.fYears} error={errors.years}>
            <TextInput value={f.years} onChange={set('years')} invalid={!!errors.years} label={t.fYears} inputMode="numeric" />
          </Field>
          <Field label={t.fPricePerSession} error={errors.price}>
            <TextInput value={f.price} onChange={set('price')} invalid={!!errors.price} label={t.fPricePerSession} inputMode="decimal" />
          </Field>
        </div>
        <Field label={t.fSpecialties} hint={t.fSpecialtiesHint} error={errors.specialties}>
          <ToggleGroup
            label={t.fSpecialties}
            value={specialties}
            onChange={setSpecialties}
            options={therapySpecialties.map((s) => ({ value: s, label: t.specialty[s] }))}
          />
        </Field>
        <Field label={t.fLanguages} error={errors.languages}>
          <ToggleGroup
            label={t.fLanguages}
            value={languages}
            onChange={setLanguages}
            options={['th', 'en'].map((l) => ({ value: l, label: t.langName[l] }))}
          />
        </Field>
        <BilingualField label={t.fClinic} th={f.clinicTh} en={f.clinicEn} onTh={set('clinicTh')} onEn={set('clinicEn')} />
        <BilingualField label={t.fArea} th={f.areaTh} en={f.areaEn} onTh={set('areaTh')} onEn={set('areaEn')} />
        <div className="grid gap-5 sm:grid-cols-2">
          <Field label={t.fPhone}>
            <TextInput value={f.phone} onChange={set('phone')} label={t.fPhone} inputMode="tel" />
          </Field>
          <Field label={t.fPhoto}>
            <TextInput value={f.photo} onChange={set('photo')} label={t.fPhoto} inputMode="url" placeholder="https://" />
          </Field>
        </div>
        <LocationField value={f.loc} onChange={set('loc')} error={errors.loc} />
        <BilingualField label={t.fCurrentWork} th={f.workTh} en={f.workEn} onTh={set('workTh')} onEn={set('workEn')} />
        <BilingualField label={t.fBio} th={f.bioTh} en={f.bioEn} onTh={set('bioTh')} onEn={set('bioEn')} multiline />
        <BilingualField label={t.fEducation} th={f.eduTh} en={f.eduEn} onTh={set('eduTh')} onEn={set('eduEn')} multiline />
        <BilingualField label={t.fApproaches} th={f.apprTh} en={f.apprEn} onTh={set('apprTh')} onEn={set('apprEn')} multiline />
        <BilingualField label={t.fAvailability} th={f.availTh} en={f.availEn} onTh={set('availTh')} onEn={set('availEn')} />
      </EditorCard>
      <Reviews therapist={x} changed={changed} />
      <PartnerLogins shopId={x?.id} />
    </div>
  )
}

function Reviews({ therapist, changed }: { therapist?: DirTherapist; changed: () => void }) {
  const { t } = useApp()
  const [author, setAuthor] = useState('')
  const [rating, setRating] = useState('5')
  const [text, setText] = useState('')
  const [errors, setErrors] = useState<Errors>({})
  const { busy, message, run } = useEditor('therapists', therapist, changed)

  if (!therapist)
    return (
      <Card>
        <SectionTitle>{t.reviews}</SectionTitle>
        <p className="text-sm text-muted">{t.reviewsAfterSave}</p>
      </Card>
    )

  const add = () => {
    const e: Errors = {}
    need(t, e, 'author', !!author.trim())
    need(t, e, 'text', !!text.trim())
    setErrors(e)
    if (Object.keys(e).length) return
    run(
      (repo) => repo.addReview(therapist.id, { author: author.trim(), rating: Number(rating), text: text.trim() }),
      () => {
        setAuthor('')
        setText('')
      },
    )
  }

  return (
    <Card>
      <SectionTitle>{t.reviews}</SectionTitle>
      {therapist.reviews.length === 0 ? (
        <p className="text-sm text-muted">{t.noReviews}</p>
      ) : (
        <ul className="divide-y divide-line">
          {therapist.reviews.map((r) => (
            <li key={r.id} className="flex items-start justify-between gap-3 py-3">
              <div className="min-w-0">
                <p className="flex items-center gap-2 font-medium">
                  {r.author}
                  <span className="inline-flex items-center gap-0.5 font-mono text-xs text-peach-ink">
                    <Star size={12} weight="fill" /> {r.rating}
                  </span>
                </p>
                <p className="mt-0.5 text-sm text-muted">{r.text}</p>
              </div>
              <button
                type="button"
                disabled={busy}
                onClick={() => run((repo) => repo.removeReview(therapist.id, r.id))}
                className="shrink-0 rounded-lg p-2 text-muted hover:bg-sunken hover:text-danger"
                aria-label={`${t.remove} ${r.author}`}
              >
                <Trash size={16} weight="bold" />
              </button>
            </li>
          ))}
        </ul>
      )}
      <div className="mt-4 space-y-4 border-t border-line pt-4">
        <div className="grid gap-4 sm:grid-cols-[1fr_auto]">
          <Field label={t.reviewAuthor} error={errors.author}>
            <TextInput value={author} onChange={setAuthor} invalid={!!errors.author} label={t.reviewAuthor} />
          </Field>
          <Field label={t.reviewRating}>
            <ChoiceGroup
              label={t.reviewRating}
              value={rating}
              onChange={setRating}
              options={['1', '2', '3', '4', '5'].map((n) => ({ value: n, label: n }))}
            />
          </Field>
        </div>
        <Field label={t.reviewText} error={errors.text}>
          <TextInput value={text} onChange={setText} invalid={!!errors.text} label={t.reviewText} multiline />
        </Field>
        <div className="flex flex-wrap items-center gap-2">
          <button type="button" disabled={busy} onClick={add} className={btnSecondary}>
            <Plus size={18} weight="bold" /> {t.addReview}
          </button>
          {message && (
            <span role="status" className={`text-sm font-medium ${message.ok ? 'text-teal' : 'text-danger'}`}>
              {message.text}
            </span>
          )}
        </div>
      </div>
    </Card>
  )
}

/** Logins that let a shop or therapist use the partner portal. */
function PartnerLogins({ shopId }: { shopId?: string }) {
  const { t, repo } = useApp()
  const [tick, setTick] = useState(0)
  const logins = useData((r) => r.listPartners(), [tick])
  const [email, setEmail] = useState('')
  const [name, setName] = useState('')
  const [password, setPassword] = useState('')
  const [errors, setErrors] = useState<Errors>({})
  const [message, setMessage] = useState<{ ok: boolean; text: string }>()

  if (!shopId)
    return (
      <Card>
        <SectionTitle>{t.partnerLogins}</SectionTitle>
        <p className="text-sm text-muted">{t.saveFirst}</p>
      </Card>
    )

  const create = async () => {
    const e: Errors = {}
    need(t, e, 'email', /.+@.+\..+/.test(email.trim()))
    need(t, e, 'name', !!name.trim())
    need(t, e, 'password', password.length >= 10)
    setErrors(e)
    if (Object.keys(e).length) return
    try {
      await repo.createPartner({ email: email.trim(), name: name.trim(), shopId, password })
      setEmail('')
      setName('')
      setPassword('')
      setMessage({ ok: true, text: t.saved })
      setTick((n) => n + 1)
    } catch (err) {
      setMessage({ ok: false, text: t.saveFailed((err as Error).message) })
    }
  }

  return (
    <Card>
      <SectionTitle>{t.partnerLogins}</SectionTitle>
      <p className="-mt-1 mb-3 text-sm text-muted">{t.partnerLoginsHint}</p>
      <Async value={logins} rows={1}>
        {(all) => {
          const mine = all.filter((p) => p.shopId === shopId)
          return mine.length === 0 ? (
            <p className="text-sm text-muted">{t.noLogins}</p>
          ) : (
            <ul className="divide-y divide-line">
              {mine.map((p) => (
                <li key={p.id} className="py-2 text-sm">
                  <span className="font-medium">{p.name}</span> · <span className="font-mono">{p.email}</span>
                </li>
              ))}
            </ul>
          )
        }}
      </Async>
      <div className="mt-4 grid gap-4 border-t border-line pt-4 sm:grid-cols-3">
        <Field label={t.email} error={errors.email}>
          <TextInput value={email} onChange={setEmail} invalid={!!errors.email} label={t.email} />
        </Field>
        <Field label={t.partnerName} error={errors.name}>
          <TextInput value={name} onChange={setName} invalid={!!errors.name} label={t.partnerName} />
        </Field>
        <Field label={t.partnerPassword} error={errors.password}>
          <TextInput value={password} onChange={setPassword} invalid={!!errors.password} label={t.partnerPassword} />
        </Field>
      </div>
      <div className="mt-3 flex items-center gap-2">
        <button type="button" onClick={create} className={btnSecondary}>
          <Plus size={18} weight="bold" /> {t.createLogin}
        </button>
        {message && (
          <span role="status" className={`text-sm font-medium ${message.ok ? 'text-teal' : 'text-danger'}`}>
            {message.text}
          </span>
        )}
      </div>
    </Card>
  )
}
