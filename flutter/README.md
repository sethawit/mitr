# มิตร (Mitr) 2.0 — Family protection · Flutter frontend

Mitr helps a family protect each other: record your insurance and who benefits, share what you choose with the people you love, get help with claims, grief and paperwork, and plan ahead for the end of life. One account has two views. *Individual* is your own protection; *Family* is the people who share with you.

The backend is in `../backend` (FastAPI, PostgreSQL, 2C2P, Claude). The app has no local data of its own: every screen reads from and writes to it.

## Run

```bash
flutter pub get

flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Flutter Web
flutter run -d chrome
flutter build web
```

Until production is deployed the app runs on **mock data** by default: no server needed. The welcome screen offers six demo people; screens read a recording of the backend's demo data (`assets/demo/snapshot.json`); everyday changes are kept in memory until the app closes, and anything else says the demo doesn't save it. Pass `API_BASE_URL` (or `MOCK=false`) to use a real API. Refresh the recording with `uv run python -m app.demo_snapshot ../flutter/assets/demo/snapshot.json` in `../backend`, against a database holding only `python -m app.demo`.

Optional defines: `TEAM_PHONE` and `TEAM_LINE` (the team contact shown on the Living Will and family screens; hidden while empty), `API_DEV_TOKEN` (bearer token used while signed out, for integration testing only) and `LIVING_WILL_URL` (default `https://e-livingwill.nationalhealth.or.th/`, the NHCO e-Living Will service; confirm this address before a real launch).

Checks: `flutter analyze` and `flutter test` (translations and date formatting).

| Target | `API_BASE_URL` |
|---|---|
| Android emulator | `http://10.0.2.2:8000` |
| iOS simulator | `http://localhost:8000` |
| Physical device | the laptop's LAN address, e.g. `http://192.168.1.20:8000` |
| Flutter Web | `http://localhost:8000`; FastAPI must allow CORS for the dev-server origin |

## What the app does

**Before an account.** The welcome screen explains Mitr and offers *For myself* or *For my family* (both make the same kind of account), *Look around first* (insurance education and the catalogue, no account), *I have an invitation code*, and sign in.

**Accounts.** Email and password, and agreement to the terms and privacy policy (marketing is optional). A 6-digit code by email verifies the address and resets a forgotten password. After sign-up, *What would you like to do first?* leads to the right place. Anyone whose consent is out of date sees the consent screen before anything else. *Privacy and account* (from the profile) shows consents, downloads all your data, signs out every device, and deletes the account.

**Header, on every tab.** The Individual/Family switch (remembered), *Ask Mitr*, notifications with an unread count, and the profile.

**Individual view: Home, Protection, Insurance, Life Planning, Support.**
- *Home*: your cover (policies, life cover, beneficiaries recorded, Living Will), next steps from simple rules, and the planning conversation.
- *Protection*: every policy with cover, premium per year and next renewal; add or edit a policy, its beneficiaries (shares up to 100%; naming someone gives them no access), claim instructions and renewal date; start a claim. Policies an insurer issued through Mitr are marked *To review*. *Protection review* asks what you would want to protect, takes your own amounts, compares them with your recorded cover, and turns gaps into questions for a licensed professional.
- *Insurance*: what each kind of insurance does and Demo Life Assurance's products with illustrative premium ranges, conditions and exclusions. Ask the insurer to get in touch for yourself (after agreeing to share your name and email) or for someone in your family (they are asked to consent first). *My insurance requests* tracks each one, shows the insurer's note and a link to continue with them, and is where you answer a family member's request.
- *Life Planning*: *Prepare my future* (the conversation with Mitr, by text or voice, that builds the plan), Living Will, documents, funeral, support for loved ones, wishes and remembrance.
- *Support*: emotional support (licensed therapists, for yourself or someone you love, with the therapist's answer and confirmed first session), after-loss help, claims (each claim's documents as family tasks, the status you record, the insurer's contact, *Ask the Mitr team for help*), a person to talk to, and the crisis lines 1323 and 1669.

**Family view: Dashboard, Members, Insurance, Planning, Support.**
- *Dashboard*: pick whose family you are looking at (your own, or someone who shares with you) and quick actions. Your own family is the command center; someone else's shows only what they shared.
- *Members*: your circle, invitation codes, the organiser, what you share with each person, and what each shares back.
- *Insurance*: for everyone who shares with you, their recorded cover and next renewal, "No policy recorded" or "Not shared".
- *Planning*: the family's tasks, activity, LifeVault, wishes and remembrance, as in v1.

**Ask Mitr** answers from reviewed articles only, shows its sources, does not read your records or give advice, and hands over to a person.

## Architecture

```
lib/
  core/config/app_config.dart     API_BASE_URL, API_DEV_TOKEN, LIVING_WILL_URL, TEAM_*
  core/network/api_client.dart    http client: base URL, timeout, bearer token, upload
  core/network/api_paths.dart     ALL endpoint strings
  core/session/session.dart       signed-in session; onboarding draft (role, answers)
  core/providers.dart             config, AppRepositories, refresh bus
  core/queries.dart               read-side FutureProviders
  core/routing/app_router.dart    routes, sign-in and role guards, one responsive shell
  data/models/                    DTOs with manual fromJson/toJson
  data/repositories/              interfaces: Auth, Preparation, Chat, Plan, Funeral,
                                  Therapy, Vault, Family, Service
  data/remote/                    FastAPI implementation of the interfaces
  core/voice/                     on-device speech-to-text and text-to-speech
  features/                       onboarding, chat, auth, home, plan, living_will,
                                  funeral, therapy, payment, documents, settings, family
```

UI code only talks to repository interfaces, implemented by `RemoteRepository`. FastAPI acts on the bearer token, so it decides what a family member may see.

## Language (Thai / English)

All display text is in `lib/l10n/app_th.arb` (template) and `lib/l10n/app_en.arb`; `flutter gen-l10n` (run automatically on build) generates the Dart. Anything a user types is shown as typed. Every request sends `Accept-Language: th|en`, so FastAPI returns Mitr's replies, questions, plan text and shop details in that language. `python3 tool/prune_arb.py` drops unused keys.

## Visual design

Palette "Warm companionship", defined once in `lib/theme/app_theme.dart`:

| Token | Hex | Use |
|---|---|---|
| Deep teal | `#2F665B` | brand wordmark, primary buttons, links, selected states |
| Warm ivory | `#FAF7F2` | app background |
| Soft sage | `#DCE8DF` | guidance surfaces: the plan, selected vendor, nav indicator |
| Gentle peach | `#F2C6AE` | highlights only: plan progress, family icon |
| Deep ink | `#243B35` | headings, body text, the dark plan card on Home |
| White | `#FFFFFF` | cards, text on primary buttons |

Peach is too light for text, so status labels use a darkened peach (`#9A5434`). Type is Anuphan (Thai + Latin) with IBM Plex Mono for amounts and dates.

## Storage and security notes

- On the device, `shared_preferences` holds only the session (`mitr_session`), the onboarding draft (`mitr_onboarding_draft`), the language and the read-aloud switch. None of this is encrypted yet; the session token should move to the platform keychain before launch.
- Passwords, security answers, files and payments are handled by the backend. Card details are entered only on 2C2P's hosted page.

## API contract

Paths live in `lib/core/network/api_paths.dart`, prefixed `/api/v1`, and the backend's OpenAPI page (`/docs`) has every body. Requests act on the signed-in person; in the Family view the app adds `?for=<personId>` for the selected person, and the server allows it only through a share. Owner-only calls (circle management, the dashboard summary, the protection review, inquiries, the assistant) always go without it.

| Area | Endpoints |
|---|---|
| Account | `POST /auth/signup {email, password, name, consents[], inviteCode?, orgCode?}`, `POST /auth/signin`, `POST /auth/forgot/code`, `POST /auth/forgot/reset {email, code, newPassword}`, `GET /me`, `POST /me/join {code}`, `POST /me/verify-email`, `GET/POST /me/consents`, `GET /me/export`, `DELETE /me {password}`, `POST /me/sign-out-everywhere` |
| Notifications | `GET /me/notifications`, `POST /me/notifications/read {ids[] \| all}` |
| Protection | `GET /insurers`, `GET/POST /me/policies`, `PUT/DELETE /me/policies/{id}`, `GET /me/summary`, `GET /me/family/protection`, `GET /me/analysis`, `PUT /me/analysis/goals`, `POST /me/analysis/referral` |
| Claims | `GET/POST /me/claims {policyId, kind}`, `PATCH /me/claims/{id} {status?, notes?}`, `POST /me/claims/{id}/help` |
| Marketplace | `GET /products`, `GET/POST /me/inquiries {productId, kind, forPersonId?, consent}`, `POST /me/inquiries/{id}/consent {agree}`, `POST /me/inquiries/{id}/withdraw` |
| Assistant | `POST /assistant/ask {question}` → `{answer, sources[{id, title}], refused}`, `GET /assistant/articles/{id}`, `POST /assistant/escalate` |
| Family | `GET/POST /me/family`, `PATCH /me/family/{id} {role?, permissions?}`, `GET /me/family-view` |
| Planning (v1) | `POST /chat/next`, `GET/PUT /me/plan`, funeral, therapy, LifeVault, tasks, wishes, legacy: unchanged from v1 |

Auth failures return 4xx with `detail` such as `email_taken`, `wrong_credentials`, `wrong_code`, `code_expired`, `consent_required` or `invalid_invite`. HTTP 403 shows the permission-denied state.

## Not built yet

Push notifications to the phone (notices are in-app and by email to the outbox), deep links from notifications and email, real insurer partners and products, government notification, legal execution.
