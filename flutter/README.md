# มิตร (Mitr) — Plan Ahead with Care · Flutter frontend (DEMO)

Siriraj × MIT hackathon prototype. Mitr helps a person prepare for the end of life and for what comes after: a Living Will, the funeral, belongings, a will, and messages to the people they love. Family members join with an invitation code and see only what they need on the day.

**Flutter frontend only.** The FastAPI service, the RAG question engine, the database and the 2C2P merchant integration belong to the backend teammate and are not in this repo. All people, shops and records are fictional and marked **DEMO**. Everything is text; there is no voice.

## Run

```bash
flutter pub get

# Mock mode (default): fully offline, no backend needed
flutter run --dart-define=API_MODE=mock

# Remote mode: calls the teammate's FastAPI
flutter run --dart-define=API_MODE=remote --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Flutter Web
flutter run -d chrome
flutter build web
```

Optional defines: `API_DEV_TOKEN` (bearer token used while signed out, for integration testing only) and `LIVING_WILL_URL` (default `https://e-livingwill.nationalhealth.or.th/`, the NHCO e-Living Will service; confirm this address before a real launch).

Checks: `flutter analyze` (no issues) and `flutter test` (39 tests: account, question-flow, plan, funeral, payment and family rules in the mock backend; seven end-to-end journeys; translations; every route at phone and desktop width in Thai and English).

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
3. Questions, one at a time. The first asks how prepared they feel. The second asks what they want to take care of: Living Will, someone they care about, assets, funeral, a lawyer for the will, house cleaning or moving things, a last message, online accounts. Each later question is chosen by the backend from the answers so far.
4. The result: a personal plan, Living Will first, then the funeral, then the rest.
5. *Keep this plan* leads to sign-up, with the plan shown under the form. Closing the app and coming back lands on the same sign-up screen with the plan below.

**Accounts.** Email and password plus a security question (default: "Who do you care about most?"). Forgot password asks for the email, shows the chosen question, checks the answer and sets a new password. A family member chooses *Family member*, enters the invitation code, then signs up the same way.

**Patient app: Home, Plan, Settings.**
- *Home*: the current plan at the top (progress and next review date; tap to open), then everything still to do, each with a checkbox and an *Open* button.
- *Plan*: all items in priority order, shortcuts to Living Will, Funeral and Documents, and *Review my plan*.
- *Living Will*: what it is (Section 12, National Health Act B.E. 2550), a button to the official Thai e-Living Will service, and what to tell the person responsible: contact our team to organize the funeral, the will and belongings.
- *Funeral*: pick an area, then one temple or place of worship, one coffin and body-care company, one flower shop and one food package, nearest first with distance and price. Shops more than 15 km from the area are marked; the screen states they will be replaced by a nearby partner at a similar price. A summary totals the cost, then payment.
- *Payment*: PromptPay QR or credit/debit card, both through 2C2P. Card details are entered on 2C2P's hosted page, so the app never sees them. After payment the choices are locked.
- *Documents*: upload files and write messages for one or more people.
- *Settings*: account, language, Family (invite members and see their codes), sign out.
- *Review every 5 years*: from three months before the review date, Home and Plan show a banner that runs the questions again. Finished items stay finished if they are still in the new plan.
- Plan items for a lawyer or house cleaning ask the team to call back.

**Family app: Home, Settings.** Home shows only the funeral venue and the company caring for the body (with its phone number), whether it is paid, and one button: *Tell our team the patient has passed away*.

## Demo walkthrough (mock mode)

The sign-in screen has buttons that fill in the demo accounts (password `demo1234`):

| Account | Email | Security answer |
|---|---|---|
| Patient คุณสมศรี ใจดี | `somsri@demo.mitr` | น้ำใส |
| Family คุณวิทยา ใจดี (son) | `witaya@demo.mitr` | แม่ |

A pending invitation `MITR-4QX9` (for คุณมาลี, the patient's sister) is ready for trying the family sign-up.

1. **New patient.** Choose *Patient*, answer the questions, keep the plan, sign up. Home lists what is left.
2. **Funeral and payment.** As คุณสมศรี: Plan → Funeral. Temple and coffin are already picked; pick flowers and food, *Go to payment*, PromptPay, then *Simulate successful payment (DEMO)*.
3. **Family.** Sign out, sign in as คุณวิทยา. Home shows the temple and the body-care company. Tap *Tell the team*.
4. **Invite.** As คุณสมศรี: Settings → Family → *Add a family member*. Sign out, choose *Family member* and use the new code.
5. **Five-year review.** Settings → *Pretend 5 years have passed*, then Home shows the review banner.

Settings → *Reset demo data* restores the sample data and signs out.

## Architecture

```
lib/
  core/config/app_config.dart     API_MODE, API_BASE_URL, API_DEV_TOKEN, LIVING_WILL_URL
  core/network/api_client.dart    http client: base URL, timeout, bearer token, upload
  core/network/api_paths.dart     ALL endpoint strings
  core/session/session.dart       signed-in session; onboarding draft (role, answers)
  core/providers.dart             mock/remote switch -> AppRepositories; refresh bus
  core/queries.dart               read-side FutureProviders
  core/routing/app_router.dart    routes, sign-in and role guards, one responsive shell
  data/models/                    DTOs with manual fromJson/toJson
  data/repositories/              interfaces: Auth, Preparation, Plan, Funeral, Vault,
                                  Family, Service, Demo
  data/mock/                      seeded dataset, persistence, local question set
  data/remote/                    FastAPI implementation of the same interfaces
  features/                       onboarding, auth, home, plan, living_will, funeral,
                                  documents, settings, family
```

UI code only talks to repository interfaces; `API_MODE` picks `MockRepository` or `RemoteRepository`. The mock acts as the signed-in account the way FastAPI acts on a bearer token, so a family member is refused the patient's plan, files and messages in both modes.

## Language (Thai / English)

All display text is in `lib/l10n/app_th.arb` (template) and `lib/l10n/app_en.arb`; `flutter gen-l10n` (run automatically on build) generates the Dart. English for the Thai demo fixtures is in `assets/i18n/seed_en.json`. Person names stay Thai; anything a user types is shown as typed. Remote mode sends `Accept-Language: th|en`, so FastAPI should return questions and plan text in that language. `python3 tool/prune_arb.py` drops unused keys.

## Visual design

Palette "Warm companionship", defined once in `lib/theme/app_theme.dart`:

| Token | Hex | Use |
|---|---|---|
| Deep teal | `#2F665B` | brand wordmark, primary buttons, links, selected states |
| Warm ivory | `#FAF7F2` | app background |
| Soft sage | `#DCE8DF` | guidance surfaces: the plan, selected vendor, nav indicator |
| Gentle peach | `#F2C6AE` | highlights only: plan progress, family icon, demo-account card |
| Deep ink | `#243B35` | headings, body text, the dark plan card on Home |
| White | `#FFFFFF` | cards, text on primary buttons |

Peach is too light for text, so DEMO labels use a darkened peach (`#9A5434`). Type is Anuphan (Thai + Latin) with IBM Plex Mono for amounts and dates. `SHOT_DIR=build/shots flutter test tool/screenshots_test.dart` renders key screens at 390px and 1366px.

## Storage and security notes

- Mock data is one JSON blob under the `shared_preferences` key `mitr_demo_db_v4`. The session is under `mitr_session`, the onboarding draft under `mitr_onboarding_draft`. None of this is encrypted.
- Demo passwords and security answers are stored as salted SHA-256, only so typed text never sits in plain storage. Real password hashing is the backend's job.
- Uploaded files: mock mode keeps only the name and size. Do not upload real documents.

## FastAPI contract — PROPOSED, nothing confirmed yet

Paths live in `lib/core/network/api_paths.dart`, prefixed `/api/v1`. JSON bodies, ISO-8601 timestamps. `/me/...` acts on the account behind `Authorization: Bearer <token>`.

| Feature | Endpoint | Body → response |
|---|---|---|
| Sign up | `POST /auth/signup` | `{email, password, name, securityQuestion, securityAnswer, inviteCode?, answers[]}` → `{token, account}`. With `answers`, the server saves the plan. With `inviteCode`, the account becomes family of that patient. |
| Sign in | `POST /auth/signin` | `{email, password}` → `{token, account}` |
| Forgot (1) | `POST /auth/forgot/question` | `{email}` → `{securityQuestion}` |
| Forgot (2) | `POST /auth/forgot/reset` | `{email, securityAnswer, newPassword}` → 204 |
| Invite | `GET /invites/{code}` | → `{code, patientName, name, relation}` |
| Questions | `POST /preparation/next` | `{answers:[{questionId, optionIds[], text?}]}` → `{answers[], progress 0..1, question?, plan?, summary?}`. Works without a token. No `question` means done. |
| Plan | `GET /me/plan` (404 = none), `PUT /me/plan {answers}`, `PATCH /me/plan/items/{id} {done}` | → `{items[], answers[], createdAt, done[], summary?}` |
| Funeral | `GET /funeral/areas`, `GET /funeral/vendors?area=`, `GET/PUT /me/funeral-order {areaId, picks{kind: vendorId}}` | vendors sorted nearest first with `distanceKm` |
| Payment | `POST /me/funeral-order/payments {method: card\|promptpay}` → `{ref, method, amount, webPaymentUrl?, qrImageUrl?}`; `GET /me/funeral-order/payments/{ref}` → order | Server creates the 2C2P payment and marks the order paid on 2C2P's callback. |
| Files | `GET/POST(multipart "file") /me/files`, `DELETE /me/files/{id}` | |
| Messages | `GET/POST /me/messages`, `PUT/DELETE /me/messages/{id}` | `{recipients, body}` |
| Family | `GET/POST /me/family {name, relation}` → member with `code`; `GET /me/family-view` | family view: `{patientName, temple?, bodyCare?, paid, passingReportedAt?}` |
| Call-backs | `GET/POST /me/service-requests {kind: lawyer\|cleaning\|organize\|passing}` | family accounts may send only `passing` |
| Demo | `POST /demo/reset`, `POST /demo/payments/{ref}/paid`, `POST /demo/me/plan/age {years}` | |

Question objects: `{id, type: single|multi|text, text, help?, options[{id, label, exclusive?}], optional}`. Plan items: `{id, title, detail, action?}`, where `action` is `living_will`, `funeral`, `documents`, `message`, `family`, `service:lawyer` or `service:cleaning`. Auth failures return 4xx with `detail` set to `email_taken`, `wrong_credentials`, `unknown_email`, `wrong_answer` or `invalid_invite`. HTTP 403 shows the permission-denied state.

## Simulated vs. real

| Simulated | Real in this prototype |
|---|---|
| The question set and plan (local stand-in for the RAG backend) | UI, navigation, forms, validation |
| 2C2P payment (a DEMO button confirms it) | Mock persistence across restarts |
| Shops, prices, distances, phone numbers | Account rules: sign-up, sign-in, reset, invitation codes |
| Call-backs and the passing notice (nobody is called) | Opening the official e-Living Will site |
| File storage (name and size only) | Remote HTTP client, ready for FastAPI |

**Not built**: FastAPI or any backend, real 2C2P or PromptPay integration, sending messages to recipients, push notifications, government notification, legal execution, voice.
