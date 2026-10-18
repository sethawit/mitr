# Mitr Admin (web)

Back-office console for the Mitr team. Staff see what patients and families asked for in the Mitr app, call or chat with funeral shops, and keep notes. Separate from the Flutter app in `../flutter`. All data comes from the FastAPI admin API.

## Run

```bash
npm install
npm run dev        # http://localhost:5173
npm test           # Vitest
npm run build      # type-check + production build into dist/
```

Environment (`.env.local`):

| Variable | Default | Meaning |
|---|---|---|
| `VITE_API_BASE_URL` | `http://localhost:8000` | FastAPI base URL |
| `VITE_API_TOKEN` | — | admin bearer token |

## What it does

- **Requests** (`/requests`): every passing notice, funeral order, therapy booking and call-back (lawyer, house cleaning, organize everything). Search by patient name in Thai or English, partial or full ("สมศรี", "somsri"); filter by type and status. Open passing notices come first. The detail shows the patient, family members with *Call* buttons, the funeral order (each shop links to its page, the patient's wishes: faith, feel, song, food, budget; total, paid or not, payment reference), a therapy booking (who it is for, the licensed therapist, sessions, booked now or waiting for the passing), a note, and Start / Mark done / Reopen.
- **Shops** (`/shops`): funeral shops and the therapists patients book; search by name or area, filter by type (therapists show their licence number). The detail has package, price, area, phone with *Call* (`tel:`), *Copy*, *Open map*, *Chat with shop*, and the funerals that picked the shop.
- **Chat** (`/chat`): conversations with shops, unread counts in the menu, messages can be tagged with the funeral they are about.
- Thai by default, `TH | EN` switch in the menu. Filters live in the URL.

Only the language choice is kept in the browser (`localStorage` key `mitr_admin_lang`).

## Code

```
src/data/types.ts             data shapes
src/data/repository.ts        AdminRepository interface
src/data/remoteRepository.ts  FastAPI implementation
src/app/context.tsx           repository + language context, useData() loader
src/pages/                    Requests, Shops, Chat
src/components/               Shell (menu, layout), shared UI
src/i18n/strings.ts           Thai and English text
```

Palette and fonts follow the app's "Warm companionship" theme (`src/index.css`).

## Admin API (served by `../backend`)

All under `/api/v1/admin`, JSON, `Authorization: Bearer <admin token>`.

| Endpoint | Returns |
|---|---|
| `GET /requests?q=&kind=&status=` | `RequestView[]`: request + `patient {id, name{th,en}, age, family[]}` + `order?` |
| `GET /requests/{id}` | `RequestView` |
| `PATCH /requests/{id}` `{status?, note?}` | the request |
| `GET /shops?q=&kind=` | `Shop[]` |
| `GET /shops/{id}` | `Shop` |
| `GET /shops/{id}/requests` | funerals that picked the shop |
| `GET /chats` | `[{shop, last, unread}]` |
| `GET /shops/{id}/messages`, `POST /shops/{id}/messages` `{text, requestId?}` | messages / the new message |
| `POST /shops/{id}/messages/read` | 204 |
| `WS /chat?token=` | server pushes `{shopId, message}` on every new message |

`kind`: `passing | funeral_order | lawyer | cleaning | organize | therapy`. A `therapy` request carries `therapy {recipient, relation, age, therapistId, sessions, mode: now|after_passing, status: scheduled|waiting|active, dates?}`; a funeral order carries `preferences {religion, theme, song?, food, budget}`. Shops include `kind: therapist` with `license`. `status`: `new | in_progress | done`. Request kinds map to the app's service requests and funeral orders.

## Not built yet

A sign-in screen (the API has `POST /api/v1/admin/auth/signin`; for now put a token in `VITE_API_TOKEN`), real shop messaging (LINE / SMS / shop app), notifications, audit log.
