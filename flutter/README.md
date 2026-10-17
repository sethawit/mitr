# มิตร (Mitr) — Oncology Care & Wishes · Flutter frontend (DEMO)

One-day Siriraj × MIT Oncology Hackathon prototype. **Flutter frontend only.** The FastAPI service, AI, database and InterSystems/FHIR integration belong to the backend teammate and are not in this repo.

> “Because even when patients lose their ability to speak, their wishes should not be lost.”

All people, organizations and records are fictional and marked **DEMO**. Every interaction is text-only: there is no voice input or output, no microphone permission, and no voice package.

## Run

```bash
flutter pub get

# Mock mode (default): fully offline, no backend needed
flutter run --dart-define=API_MODE=mock

# Remote mode: calls the teammate's FastAPI
flutter run --dart-define=API_MODE=remote --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Optional dev bearer token for integration testing (never a real secret)
flutter run --dart-define=API_MODE=remote --dart-define=API_BASE_URL=... --dart-define=API_DEV_TOKEN=...

# Flutter Web (caregiver / clinician / organizer dashboards)
flutter run -d chrome --dart-define=API_MODE=mock
flutter build web --dart-define=API_MODE=mock
```

Checks: `flutter analyze` (no issues) · `flutter test` (17 tests: repository rules, three end-to-end journeys, every route at phone and desktop width).

### Reaching FastAPI from each target

| Target | `API_BASE_URL` |
|---|---|
| Android emulator | `http://10.0.2.2:8000` |
| iOS simulator | `http://localhost:8000` |
| Physical device | the laptop's LAN address, e.g. `http://192.168.1.20:8000` (the backend must listen on `0.0.0.0`) |
| Flutter Web | `http://localhost:8000`. FastAPI must enable CORS for the web dev-server origin. |

Android blocks cleartext HTTP by default on release builds. Debug builds are fine for the demo; use HTTPS for anything beyond that.

If the backend is unreachable, the affected screen shows an error with **Retry**. It also offers a clearly labeled **switch to DEMO (mock) data** button. Mock and remote data are never mixed: switching modes reloads everything. Demo Admin has the same mode switch.

## Architecture

```
lib/
  core/config/app_config.dart     API_MODE, API_BASE_URL, API_DEV_TOKEN
  core/network/api_client.dart    http client: base URL, timeout, Bearer header, error mapping
  core/network/api_paths.dart     ALL endpoint strings (edit here when the OpenAPI spec lands)
  core/providers.dart             mock/remote switch -> AppRepositories; refresh bus
  core/queries.dart               read-side FutureProviders (watch refresh + persona)
  core/demo/                      DEMO role switcher, demo red-flag rules
  core/routing/app_router.dart    go_router routes + role guards, one responsive shell
  data/models/                    DTOs with manual fromJson/toJson
  data/repositories/              interfaces: Patient, Wishes, Legacy, Symptoms, Treatment,
                                  Care, Clinic, Funeral, Demo
  data/mock/                      seeded dataset, shared_preferences persistence, scope rules
  data/remote/                    FastAPI implementation of the same interfaces
  features/                       onboarding, patient_home, wishes, legacy, symptoms,
                                  treatment, care_guide, caregiver, clinician, organizer, demo_admin
```

UI code only talks to repository interfaces. `API_MODE` picks `MockRepository` or `RemoteRepository` in `reposProvider`, and no feature code changes between modes. After a successful write, `runMutation` bumps a refresh counter. Every view then re-fetches, so caregiver and organizer views reflect sharing changes immediately.

Layout: phones get bottom navigation; at 900px and wider (tablet/Web) the shell switches to a navigation rail and dashboards use two columns. Dark theme is off, because the wishes surfaces use a fixed light palette.

## Language (Thai / English)

All display text lives in resource files, not in Dart code:

| File | Contents |
|---|---|
| `lib/l10n/app_th.arb` | Thai strings (template, source of truth) |
| `lib/l10n/app_en.arb` | English strings, same keys |
| `assets/i18n/seed_en.json` | English for the Thai demo-data fixtures (`{"<Thai seed text>": "<English>"}`) |

`flutter gen-l10n` generates `lib/l10n/app_localizations*.dart` from the ARB files. It also runs automatically on `flutter pub get`, `run` and `build` (`generate: true` in `pubspec.yaml`, config in `l10n.yaml`). Screens use the generated keys: `context.l10n.someKey`.

**Add or change text:** edit both `.arb` files (same key in each; placeholders like `{name}` must match), then build or run `flutter gen-l10n`. `test/l10n_test.dart` fails if the two files drift apart, if placeholder order differs, or if Thai text is hard-coded in `lib/features` or `lib/core`.

**Switching:** the `TH | EN` pill in every app bar (also on onboarding, role select and *More*). The choice is saved and Thai is the default. Dates switch between Buddhist-year Thai and Gregorian English, always in Bangkok time.

**Data:** person names stay Thai. In mock mode, seeded records show English via `seed_en.json`; anything a user types is shown as typed. In remote mode the app sends `Accept-Language: th|en` so FastAPI can localize its own labels and templates.

## Visual design

- **Type**: Anuphan (Cadson Demak, OFL; Thai + Latin, variable weight) for UI; IBM Plex Mono (OFL) for dates, IDs, amounts, with Anuphan fallback for Thai glyphs. Fonts are bundled in `assets/fonts/` so the demo works offline.
- **Color**: warm stone neutrals, off-black ink, one desaturated pine accent (`lib/theme/app_theme.dart`). Red and amber are reserved for status (alerts, DEMO labels).
- **Layout**: left-aligned headings; the patient Home leads with a dark asymmetric *My Wishes* hero; the Wishes hub is a bento grid on wide screens and one column on phones.
- **Motion**: staggered one-shot entrances, 0.98 press feedback, skeleton shimmer while loading, a breathing dot on the DEMO role switcher. All motion turns off when the OS "reduce motion" setting is on (tests run that way too).
- **Screenshots**: `SHOT_DIR=build/shots flutter test tool/screenshots_test.dart` renders key screens with real fonts at 390px and 1366px.

## Role switcher and demo journeys

Every app bar has a **DEMO: <role>** chip that opens the persona list. It is not authentication. The backend must never treat it as permission. In remote mode it is sent only as an `X-Demo-User` debug header.

| Persona | ID | Home |
|---|---|---|
| Patient — คุณสมศรี ใจดี (DEMO) | `pt-001` | `/patient/home` |
| Caregiver — คุณวิทยา ใจดี (DEMO), son, after-death nominee | `cg-001` | `/caregiver/today` |
| Nurse — พยาบาลกานดา (DEMO) | `rn-001` (grant key `care-team`) | `/clinic/patients` |
| Organizer — สงบสุข ฌาปนกิจ (DEMO) | `org-001` | `/organizer/requests` |
| Demo admin | `admin-001` | `/demo-admin` |

**Journey 1 — Patient documents wishes.** Go through onboarding (3 panels) and pick Patient. On Home, tap the **My Wishes** hero card, then *สิ่งที่สำคัญกับฉัน*. Answer the 5 typed prompts, tap *สร้างสรุป*, edit the summary and approve it (the version is stamped). Open *Living Will*: read the explainer, open the official e-Living Will site, set a status and add a document reference. Open *ความประสงค์งานศพ*, fill the form and confirm. Open *ผู้ติดต่อและการแบ่งปัน* and turn on `care_wishes` and `funeral_wishes` for คุณวิทยา. Switch to Caregiver: *ความประสงค์* now shows only those items. Switch to Clinician: the patient's care-wishes card stays locked until the patient grants `care_wishes` to the care team.

**Journey 2 — After death and organizer.** As Demo Admin, tap *Death verification received (SIMULATED)* and confirm. Switch to Caregiver: the Today banner leads to the after-death checklist. On the funeral task, pick an organizer and send a request; the confirm dialog lists exactly what is shared. Switch to Organizer: the request shows only minimal funeral details. Enter a quote. Switch back to Caregiver: read the quote and mark *สนใจ* (the checklist task completes) or *ปฏิเสธ*. As Patient, revoke `funeral_wishes`: the caregiver's funeral card locks and the organizer's request details are withheld.

**Journey 3 — Symptom to clinician action.** As Patient or Caregiver, report fever with 38.5 °C as text. The report shows a deterministic DEMO instruction ("Contact your oncology team immediately") and creates an in-app alert. Switch to Clinician and open *การแจ้งเตือน*: acknowledge, add a follow-up note, mark reviewed, close. On the patient detail page, use the 7/30/90-day symptom timeline with treatment overlay and the template visit summary. Then select reports and *ร่างบันทึกพยาบาล*: edit the SOAP note, apply the simulated sign, add an addendum.

**Journey 4 — Treatment and self-care.** As Patient, open *การรักษา*. Filter by chemotherapy, radiotherapy, targeted therapy, symptoms or labs. Tap a cycle to see planned vs. actual dates, dose history, and nearby labs and symptoms. Export with the share icon (plain text plus copy to clipboard). Under *เพิ่มเติม → คู่มือดูแลตัวเอง*, search articles or type a question. A matching answer cites the source article; anything else gets the fallback "Please ask your care team."

## Demo dataset, permissions, persistence, reset

- **Seed** (`lib/data/mock/seed.dart`): one main patient on FOLFOX cycle 4 of 12, with a historical radiotherapy course, a stopped targeted therapy, a cycle-3 delay for low ANC and a cycle-4 dose change. Also on file: an ANC series, 6 symptom reports (1 from the caregiver), check-ins, a partly completed wish draft and a draft funeral preference, one insurance policy and two documents. Two more roster patients exist (`pt-002`, `pt-003`), plus two fictional organizers. Dates are relative to first launch.
- **Scopes**: `care_wishes`, `funeral_wishes`, `treatment`, `symptoms`, `documents`, `insurance`, `last_will`, granted per contact. The caregiver starts with `symptoms` and `treatment` only.
  - Clinicians always see symptoms and treatment, since these are part of the clinical record. They see care wishes only when the patient grants them to `care-team`, and never see funeral, insurance or estate data.
  - Organizers can only reach funeral requests.
  - `MockRepository.canView` enforces all of this in mock mode. **In remote mode FastAPI must enforce the same rules server-side.** The UI also hides sections, but only for UX.
- **Storage**: one JSON blob under the `shared_preferences` key `mitr_demo_db_v1`, plus the selected role and onboarding flag. This is **not encrypted or secure**. Never put real PHI in it.
- **Reset**: Demo Admin → *รีเซ็ตข้อมูลสาธิต* (reseeds everything). *ยกเลิกเหตุการณ์จำลอง* undoes the simulated death.

## Simulated vs. real

| Simulated / demo only | Real in this prototype |
|---|---|
| Death verification event (admin trigger) | Flutter UI, navigation, forms, validation |
| Living Will "formal document recorded" status (metadata only) | Mock-mode persistence across restarts |
| Organizer quotes, "Partner referral fee (future)" | Per-scope grant/revoke enforced by the mock repository |
| Red-flag alerts (2 deterministic demo rules) | Opening the official e-Living Will site |
| Nursing-note signature (`signed_demo`) | Remote HTTP client, ready for FastAPI |
| Template summaries (wishes, visit) labeled "not AI" | Text export via the clipboard |

**Not built**: voice, FastAPI or any backend, a FHIR client, HIS integration or write-back, legal execution or will drafting, payments, insurer calls, government notification, real file upload, push notifications.

## FastAPI contract — PROPOSED, nothing confirmed yet

None of these endpoints has been agreed with the backend teammate. All paths live in `lib/core/network/api_paths.dart`, prefixed `/api/v1`, with JSON bodies and ISO-8601 timestamps.

| Feature | Endpoint(s) | Notes / assumptions |
|---|---|---|
| Health / me | `GET /health`, `GET /me` | not called yet |
| Patient | `GET /patients/{id}` | `PatientSummary` (+ `demoHn`, `stage`, `regimen`, `deathVerifiedAt`, `afterDeathNomineeId`) |
| Access | `GET /patients/{id}/access`, `PATCH …/access` `{contactId, scopes[]}`, `POST …/access` (add contact) | the `POST` is an assumption |
| Wishes | `GET/POST /patients/{id}/wishes`, `PATCH /wishes/{wishId}` `{status:"confirmed"}` | list or `{items:[]}` accepted |
| Living Will | `GET/PATCH /patients/{id}/living-will` | `documentRef {title, documentType, date, reference}` |
| Funeral prefs | `GET/PATCH /patients/{id}/funeral-preferences` | also `flowersMusic`, `contactPerson`, `preferredOrganizerId`, `updatedAt` |
| Documents / insurance | `GET/POST …/documents`, `GET/POST …/insurance`, `PATCH …/insurance/{id}` | the `PATCH` (claim status) is an assumption |
| Symptoms | `GET/POST /patients/{id}/symptoms?days=` | `POST` returns `{report, alert?}` or a bare report |
| Check-ins | `GET/POST /patients/{id}/check-ins` | |
| Treatment | `GET /patients/{id}/treatment-timeline`, `GET /patients/{id}/labs` | `/labs` is an assumption |
| Care guides | `GET /care-guides`, `POST /ai/care-guide-answer` | answer `{text, sourceArticleId?, sourceTitle?}`; local fallback on error |
| Tasks | `GET /patients/{id}/tasks`, `PATCH …/tasks/{taskId}` | the server decides after-death visibility |
| Clinic | `GET /clinic/patients`, `GET/PATCH /clinic/alerts[/{id}]?patientId=` | roster rows `{patient, openAlerts, symptomReports7d, lastCheckIn*, lastTreatment*}` |
| Nursing notes | `GET/POST /clinic/patients/{id}/nursing-notes`, `PATCH /clinic/notes/{id}` | sign = `{status:"signed_demo"}`, addendum = `{addendum}` |
| Visit summary | `GET /clinic/patients/{id}/visit-summary?days=90` | `{text, source, sourceIds[], missing[]}` |
| Demo | `POST /demo/patients/{id}/verify-death`, `POST /demo/reset` | no "undo death" endpoint in remote mode |
| Funeral | `GET /funeral/organizers`, `GET/POST /funeral/requests?patientId=|organizerId=`, `PATCH /funeral/requests/{id}`, `POST …/{id}/quotes` | `/organizers` is an assumption |
| AI | `POST /ai/wishes-summary` → `{summary}` | if it fails, a labeled local template is used |

HTTP 403 maps to the permission-denied state. Any other error shows the retry/error state. Field names follow CLAUDE.md §7. If the backend's responses differ, add the mapping in `remote_repository.dart`.

## Business hypothesis (not implemented)

B2B for hospitals: advance-care coordination that helps oncology teams and families respect a patient's documented wishes. A possible future revenue line is an organizer-paid partner referral fee for funeral inquiries. The prototype has no billing, payments or real partners.
