# มิตร (Mitr) — Plan Ahead with Care · Flutter frontend

Mitr helps a person prepare for the end of life and for what comes after: a Living Will, the funeral, belongings, a will, and messages to the people they love. Family members join with an invitation code and see only what they need on the day.

The backend is in `../backend` (FastAPI, PostgreSQL, 2C2P, Claude). The app has no local data of its own: every screen reads from and writes to it.

## Run

```bash
flutter pub get

flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Flutter Web
flutter run -d chrome
flutter build web
```

Optional defines: `TEAM_PHONE` and `TEAM_LINE` (the team contact shown on the Living Will and family screens; hidden while empty), `API_DEV_TOKEN` (bearer token used while signed out, for integration testing only) and `LIVING_WILL_URL` (default `https://e-livingwill.nationalhealth.or.th/`, the NHCO e-Living Will service; confirm this address before a real launch).

Checks: `flutter analyze` and `flutter test` (translations and date formatting).

| Target | `API_BASE_URL` |
|---|---|
| Android emulator | `http://10.0.2.2:8000` |
| iOS simulator | `http://localhost:8000` |
| Physical device | the laptop's LAN address, e.g. `http://192.168.1.20:8000` |
| Flutter Web | `http://localhost:8000`; FastAPI must allow CORS for the dev-server origin |

## What the app does

**Onboarding (before any account).**
1. *Who are you?* Patient or family member.
2. Patient: a short note that planning ahead is their choice and says nothing about how much time they have.
3. **A conversation with Mitr**, by text or voice, in Thai or English. Mitr asks what worries them most; they answer in their own words or tap a suggestion ("I don't know where to start" gets the common topics). Mitr picks up the worry and follows it one question at a time:
   - pain or unwanted treatment → asks whether they know the Living Will, explains it, opens the official e-Living Will site, and asks "Did you finish?" when they come back to the app;
   - someone they worry about ("ห่วงแม่", "my kids") → offers a licensed therapist for that person;
   - the funeral → asks the faith and offers funeral planning;
   - assets, a will, the house, online accounts, a last message → the matching follow-up.
   The backend (FastAPI + InterSystems IRIS, RAG over approved guidance) writes every Mitr reply and builds the plan.
4. The result: a personal plan, Living Will first, then the funeral, then the rest.
5. *Keep this plan* leads to sign-up, with the plan shown under the form. Closing the app and coming back lands on the same sign-up screen with the plan below.

**Voice.** The microphone uses the phone's own speech recognition (Thai or English, from the app language); saying it sends it. The speaker button reads Mitr's replies aloud with the phone's text-to-speech. No audio leaves the phone. Without a recogniser or permission, the mic explains and typing still works.

**Accounts.** Email and password plus a security question (default: "Who do you care about most?"). Forgot password asks for the email, shows the chosen question, checks the answer and sets a new password. A family member chooses *Family member*, enters the invitation code, then signs up the same way.

**Patient app: Home, Plan, Settings.**
- *Home*: the current plan at the top (progress and next review date; tap to open), then everything still to do, each with a checkbox and an *Open* button.
- *Plan*: all items in priority order, shortcuts to Living Will, Funeral and Documents, and *Review my plan*.
- *Living Will*: what it is (Section 12, National Health Act B.E. 2550), a button to the official Thai e-Living Will service, and what to tell the person responsible: contact our team to organize the funeral, the will and belongings.
- *Talk to Mitr* (Home): continue the conversation any time; saving replaces the plan.
- *Support for loved ones* (`/plan/therapy`): describe who the sessions are for (relation, age), the hospital, distance (3–20 km), language and grief focus; see matching licensed therapists (photo, rating and reviews, years of experience), grief specialists then nearest first; open a full profile (current work, education, approaches, availability, clinic with call and map, reviews from families); book 1, 4 or 8 sessions either on dates now (weekly from a first date) or **to start after the patient passes away**. Paid through the same 2C2P flow. When family taps *Tell the team*, waiting sessions start, and the family sees them on their Home.
- *Funeral*: first the wishes (faith, feel of the day, a song, food: Thai/halal/vegetarian, flowers, coffin, hospital to collect from, budget). Places of worship of another faith are left out and the best fits come first. A **low-cost budget** shows a ready package of the cheapest fitting shops, accepted in one tap. Then pick an area, one place of worship, one coffin and body-care company, one flower shop and one food package, nearest first with distance and price. Shops more than 15 km from the area are marked; the screen states they will be replaced by a nearby partner at a similar price. A summary totals the cost, then payment.
- *Payment*: while the server has payments off (the default for now), the patient reviews and confirms; nothing is charged and the team calls about payment. With payments on, PromptPay QR or credit/debit card, both through 2C2P. Card details are entered on 2C2P's hosted page, so the app never sees them. After payment the choices are locked.
- *Family* tab (Family Command Center, `/care`): the coordinator, a "what to do next" brief, shared tasks, and links to LifeVault, My wishes, Remembrance and Activity.
- *LifeVault* (`/care/vault`): documents with a kind and a release rule (from now, or after the passing is verified), encrypted on the server; policies, accounts and assets with reference numbers and instructions; last messages addressed to family members, delivered after the passing is verified or on a later date.
- *Family tasks* (`/care/tasks`): open, mine and done; add, assign, set a due date; the after-loss checklist in one tap.
- *My wishes* (`/care/wishes`): drafted from the conversation by the care coordinator, edited line by line, approved.
- *Settings*: account, language, Family (invite members, name the coordinator, choose what each person sees), sign out. Sign-up takes an optional organisation code from an insurer, hospital or employer.
- *Review every 5 years*: from three months before the review date, Home and Plan show a banner that runs the questions again. Finished items stay finished if they are still in the new plan.
- Plan items for a lawyer or house cleaning ask the team to call back.

**Family app: Home, Family tasks, Settings.** Home is the family's command center, limited to what the patient shared: the case after a passing (reported, then the team's steps once verified), tasks waiting for them, the brief, the funeral venue and body-care company, therapy booked for them, and links to LifeVault, wishes, messages for them, remembrance and activity. *Tell our team the patient has passed away* sends a report (optionally urgent); nothing starts until the team verifies it. After verification: the after-loss checklist, released messages, a memorial page the coordinator may share, and a request for grief support.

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

Paths live in `lib/core/network/api_paths.dart`, prefixed `/api/v1`. JSON bodies, ISO-8601 timestamps. `/me/...` acts on the account behind `Authorization: Bearer <token>`.

| Feature | Endpoint | Body → response |
|---|---|---|
| Sign up | `POST /auth/signup` | `{email, password, name, securityQuestion, securityAnswer, inviteCode?, answers[]}` → `{token, account}`. With `answers`, the server saves the plan. With `inviteCode`, the account becomes family of that patient. |
| Sign in | `POST /auth/signin` | `{email, password}` → `{token, account}` |
| Forgot (1) | `POST /auth/forgot/question` | `{email}` → `{securityQuestion}` |
| Forgot (2) | `POST /auth/forgot/reset` | `{email, securityAnswer, newPassword}` → 204 |
| Invite | `GET /invites/{code}` | → `{code, patientName, name, relation}` |
| Conversation | `POST /chat/next` | `{state:{messages[], slots[], done}, input:{text? \| answer? \| event?}}` → the same `state` with Mitr's new messages appended. A Mitr message may carry `question {id, type, text, options[]}` (answer chips) and `cards[{kind: info\|action\|plan, title, body?, action?, items?}]`. `event` is `start` or `returned` (back from the e-Living Will site). `slots` are the structured answers the plan is built from. Works without a token; `Accept-Language` picks the reply language. |
| Plan preview | `POST /preparation/next` | `{answers}` (the chat's slots) → `{plan[], summary?}`, used under sign-up. |
| Plan | `GET /me/plan` (404 = none), `PUT /me/plan {answers}`, `PATCH /me/plan/items/{id} {done}` | → `{items[], answers[], createdAt, done[], summary?}` |
| Funeral | `GET /funeral/areas`, `GET /funeral/vendors?area=&religion=&food=&…`, `POST /funeral/package {areaId, preferences}` → `{kind: vendorId}`, `GET/PUT /me/funeral-order {areaId, picks{kind: vendorId}, preferences?}` | vendors carry `distanceKm` and `tags`; with preferences, other faiths' places are left out and best fits come first. `preferences {religion, theme, song?, food, flowers, coffin, hospitalId?, budget: low\|standard\|premium}` |
| Therapists | `GET /hospitals`, `GET /therapists?hospital=&age=&maxKm=&language=&grief=`, `GET /therapists/{id}`, `GET/POST /me/therapy-plans {therapistId, need, sessions, mode: now\|after_passing, dates[]}`, `POST /me/therapy-plans/{id}/payments {method}`, `GET /me/therapy-plans/payments/{ref}` | `need {recipientName, relation, recipientAge, hospitalId, maxKm, language, grief}`. A therapist is `{id, name, title, licenseNo, photoUrl?, yearsExperience, currentWork, bio, education[], approaches[], specialties[], languages[], availability, clinic, phone, lat, lng, pricePerSession, rating, reviewCount, sessionsDone, reviews[{author, rating, text}], distanceKm?}`; the app shows initials when `photoUrl` is missing. Status `draft → scheduled` (now) or `waiting_activation → active` when the family's passing notice arrives. The family view includes paid plans. |
| Payment | `POST /me/funeral-order/payments {method: card\|promptpay}` → `{ref, method, amount, webPaymentUrl?, qrImageUrl?}`; `GET /me/funeral-order/payments/{ref}` → order | Server creates the 2C2P payment and marks the order paid on 2C2P's callback. |
| Files | `GET/POST(multipart "file") /me/files`, `DELETE /me/files/{id}` | |
| Messages | `GET/POST /me/messages`, `PUT/DELETE /me/messages/{id}` | `{recipients, body}` |
| Family | `GET/POST /me/family {name, relation}` → member with `code`; `GET /me/family-view` | family view: `{patientName, temple?, bodyCare?, paid, passingReportedAt?}` |
| Call-backs | `POST /me/service-requests {kind: lawyer\|cleaning\|organize\|passing}` | family accounts may send only `passing` |

Question objects: `{id, type: single|multi|text, text, help?, options[{id, label, exclusive?}], optional}`. Plan items: `{id, title, detail, action?}`, where `action` is `living_will`, `funeral`, `documents`, `message`, `family`, `service:lawyer` or `service:cleaning`. Auth failures return 4xx with `detail` set to `email_taken`, `wrong_credentials`, `unknown_email`, `wrong_answer` or `invalid_invite`. HTTP 403 shows the permission-denied state.

## Not built yet

Sending messages to recipients, push notifications, government notification, legal execution.
