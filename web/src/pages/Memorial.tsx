import { useEffect, useState } from 'react'
import { useParams } from 'react-router-dom'
import { apiBase, useLang } from '../app/context'
import { fmtDateTime } from '../app/format'
import { BrandMark } from '../components/Shell'

type Memorial = {
  title: string
  story: string
  memories: { id: string; author: string; text: string; at: string }[]
}

/** A memorial page the family chose to share. Anyone with the link can read it. */
export function MemorialPage() {
  const { slug } = useParams()
  const { t, lang } = useLang()
  const [m, setM] = useState<Memorial | null | undefined>()
  useEffect(() => {
    fetch(`${apiBase}/api/v1/memorials/${slug}`)
      .then((r) => (r.ok ? r.json() : null))
      .then((data: Memorial | null) => {
        setM(data)
        if (data) document.title = data.title
      }, () => setM(null))
  }, [slug])

  return (
    <main className="mx-auto min-h-[100dvh] max-w-2xl px-4 py-10">
      <BrandMark size={32} />
      {m === undefined ? null : m === null ? (
        <p className="mt-10 text-muted">{t.noEntries}</p>
      ) : (
        <article className="mt-8">
          <h1 className="text-4xl font-semibold tracking-tight">{m.title}</h1>
          {m.story && <p className="mt-6 max-w-[65ch] whitespace-pre-line text-lg leading-relaxed text-ink">{m.story}</p>}
          {m.memories.length > 0 && (
            <ul className="mt-10 space-y-4">
              {m.memories.map((x) => (
                <li key={x.id} className="rounded-2xl border border-line bg-white p-5">
                  <p className="whitespace-pre-line leading-relaxed">{x.text}</p>
                  <p className="mt-2 text-sm text-muted">
                    {x.author} · {fmtDateTime(x.at, lang)}
                  </p>
                </li>
              ))}
            </ul>
          )}
        </article>
      )}
    </main>
  )
}
