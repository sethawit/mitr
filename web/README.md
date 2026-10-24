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
| `VITE_SENTRY_DSN` | empty | Sentry project for console errors. Off while empty. Reports keep the stack and the page path only. |

Staff sign in with their own account (create one with `uv run python -m app.cli create-admin` in `../backend`); the session lasts 12 hours and stays in the browser tab.

## What it does

- **Overview** (`/dashboard`): new and unassigned requests, my work, follow-up after three days, funeral, grief support, consultations, insurance reviews and completed counts, each opening the filtered list; and claims where the family asked for help.
- **Requests** (`/requests`): *Assigned to me* filter; on a request, *Take it*, *Release*, or (admins) assign anyone. Agents see only their own and unassigned requests. every passing notice, funeral order, therapy booking and call-back (lawyer, house cleaning, organize everything). Search by patient name in Thai or English, partial or full ("สมศรี", "somsri"); filter by type and status. Open passing notices come first. The detail shows the patient, family members with *Call* buttons, the funeral order (each shop links to its page, the patient's wishes: faith, feel, song, food, budget; total, paid or not, payment reference), a therapy booking (who it is for, the licensed therapist, sessions, booked now or waiting for the passing), a note, and Start / Mark done / Reopen.
- **Shops** (`/shops`): funeral shops and the therapists patients book; search by name or area, filter by type (therapists show their licence number). The detail has package, price, area, phone with *Call* (`tel:`), *Copy*, *Open map*, *Chat with shop*, and the funerals that picked the shop.
- **Chat** (`/chat`): conversations with shops, unread counts in the menu, messages can be tagged with the funeral they are about.
- **Directory** (`/directory`): add and edit what patients pick from: funeral shops (kind, Thai/English name and area, package details, price, phone, location, and the tags matching reads), therapists (licence, age groups and grief, languages, clinic, price per session, profile text, education and approaches one per line, and reviews from families), areas and hospitals. A location is pasted as `13.7563, 100.5018` or a Google Maps link. Hiding takes an entry away from patients but keeps it on past orders; saving it again shows it again.
- **A reported passing** shows on its request with an urgent flag when the family asked for it. Staff verify it (or clear a mistaken report), then tick the case steps. Each request has a **case summary** button: an AI or rule draft to read, which changes nothing.
- **Organisations** (`/organizations`): insurers, hospitals, employers and care organisations, each with a join code, an API key shown once (and re-issued on demand), and aggregate counts.
- **Partner logins**: in the Directory, a shop or therapist entry can get logins for the partner portal.
- **Partner portal** (`/partner`): a shop or therapist signs in, sees its jobs (first name and relevant wishes only), accepts or declines with a note, edits its profile and price list, and chats with the team.
- **Team** (`/team`, admins only): staff and their roles (admin or agent), the audit log, and the email outbox with each message's delivery status.
- **Insurer portal** (`/partner`, signed in as an insurer): consented leads with only the contact details the person agreed to share, status (contacted, applying, issued, declined, withdrawn) with a note the person sees, and pilot counts. Issuing records the policy number and cover, which reach the person's vault for review.
- **Therapy bookings** can be confirmed by the therapist in the portal (choosing the first session) or by staff on the request.
- **Memorial pages** (`/memorial/<link>`): public pages a family chose to share.
- Thai by default, `TH | EN` switch in the menu. Filters live in the URL.

Only the language choice is kept in the browser (`localStorage` key `mitr_admin_lang`).

## Code

```
src/data/types.ts             data shapes
src/data/repository.ts        AdminRepository interface
src/data/remoteRepository.ts  FastAPI implementation
src/app/context.tsx           repository + language context, useData() loader
src/pages/                    Dashboard, Requests, Shops, Chat, Directory, Organizations, Team, SignIn, Memorial
src/partner/PartnerApp.tsx    the partner portal (its own sign-in)
src/partner/Insurer.tsx       the insurer's leads and counts
src/partner/api.ts            the partner API client
src/components/form.tsx       form fields (label, hint, error; Thai/English pairs; chip pickers)
src/app/directory.ts          location parsing, matching tags, bilingual lists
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
| `GET /requests?q=&kind=&status=&mine=` | as above, `mine=true` for my work |
| `PATCH /requests/{id}` `{status?, note?, assignee?}` | the request (`assignee` a staff id, `""` to release) |
| `GET /dashboard`, `GET /claims` | counts; claims asking for help |
| `GET/POST /staff`, `GET /audit`, `GET /outbox` | admins only |
| `POST /therapy-plans/{id}/confirm {confirmedAt}` | staff confirm a first session |
| `GET /shops?q=&kind=` | `Shop[]` |
| `GET /shops/{id}` | `Shop` |
| `GET /shops/{id}/requests` | funerals that picked the shop |
| `GET /chats` | `[{shop, last, unread}]` |
| `GET /shops/{id}/messages`, `POST /shops/{id}/messages` `{text, requestId?}` | messages / the new message |
| `POST /shops/{id}/messages/read` | 204 |
| `WS /chat?token=` | server pushes `{shopId, message}` on every new message |

`kind`: `passing | funeral_order | lawyer | cleaning | organize | therapy | grief | concierge | insurance`. A `therapy` request carries `therapy {recipient, relation, age, therapistId, sessions, mode: now|after_passing, status: scheduled|waiting|active, dates?}`; a funeral order carries `preferences {religion, theme, song?, food, budget}`. Shops include `kind: therapist` with `license`. `status`: `new | in_progress | done`. Request kinds map to the app's service requests and funeral orders.

## Not built yet

Real-time push to partners (the portal checks for replies every 15 seconds), LINE or SMS for shops without the portal, a claim detail page in the console, filters on the audit log.
