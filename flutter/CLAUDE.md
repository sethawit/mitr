# CLAUDE.md — Oncology Care & Wishes (Flutter Frontend)

## One shell for everyone (2026-10-24) — overrides the tab lists below

`docs/regroup-plan.md` is the plan. Everyone gets the same three tabs: Home (`/home`), Plan (`/plan`: wishes, Living Will, funeral) and Family (`/family`: members, documents and messages, therapy); settings sit behind the profile button. There is no patient/family view switch. The top bar's person switcher (`PlanSwitcher`, `selectedPersonProvider`) picks whose plan every tab shows; `subjectProvider` follows it and `planPersonProvider` is null on your own plan. Home is one checklist where each step says who does it: the patient's own steps (approve wishes, Living Will, messages, sharing) can't be started by someone helping them. Once the chosen person's passing is reported (`FamilyView.passing`), Home becomes `AfterLossHome` (`lib/features/home/after_loss.dart`): the report and the team's progress, the funeral already arranged, messages left behind (only after verification) and support. Old paths redirect through `_moved` in `app_router.dart`; add an entry there when moving a screen instead of breaking links.

## Mock data until production (2026-10-20) — overrides the section below

At the user's request the app runs on mock data until the backend is deployed to production. The mock lives in the data-source layer: repositories talk to `ApiDataSource` (`lib/data/sources/`), implemented by `ApiClient` (HTTP) and `MockDataSource` (`lib/data/mock/`), which answers from `assets/demo/snapshot.json`, recorded from the backend's demo data by `backend/app/demo_snapshot.py`. Builds use mock unless they pass `API_BASE_URL` (or `MOCK=false`). `APP_ENV` (`demo`, `staging`, `production`) makes it explicit; production never reads the snapshot and refuses to start without https URLs (`lib/core/config/app_config.dart`). Keep the mock answering the same paths and shapes as the backend; don't add mock branches to repositories or screens.

`test/tour_test.dart` opens every screen on the demo data as each persona, in Thai and English, at a small phone's width, and fails on any overflow or build error; screenshots land in `build/tour/`. Run it after layout changes and look at the screenshots.

## Post-hackathon (2026-10-18) — overrides everything below

The hackathon is over and Mitr is being prepared to run for real. The mock layer is gone: no `MockRepository`, seed data, `API_MODE` switch, DEMO controls (demo logins, simulated payment, reset/age plan) or demo recording tests. The app talks only to the backend through `RemoteRepository`. The backend now lives in `../backend` (FastAPI + PostgreSQL), built by us, so section 0's "do not build a backend" no longer applies. Do not add fake data, fake repositories or DEMO labels back into `lib/`; the rules below about mock mode, fictional data and DEMO marking are obsolete.

## Scope revision (2026-10-17) — overrides everything below

The app is now **Mitr — Plan Ahead with Care**: end-of-life and after-death preparation for a patient and their family. `README.md` describes the current product and the PROPOSED FastAPI contract; it wins over sections 0–12 below wherever they differ.

Features that remain (team spec):
- Onboarding: patient or family member; patient sees a "we respect your choice" note, then backend-driven questions (RAG on the backend; `lib/data/mock/preparation_flow.dart` is the local stand-in) ending in a plan that puts the Living Will and the funeral first.
- Sign up (email, password, an emailed 6-digit code) to keep the plan; the plan shows under sign-up/sign-in. Sign in, forgot password (an emailed code). The security question in the original spec was never built. Family members sign up with an invitation code.
- Patient tabs Home / Plan / Settings. Living Will info + official e-Living Will link. Funeral: area, nearest-first temple, coffin & body care, flowers, food with prices, total, replacement notice, payment via 2C2P (card or PromptPay). Documents: file upload and messages. Settings: sign out, language, family invitations. Plan review every 5 years.
- Family app: only the funeral venue and the body-care company, plus a button to tell the team the patient has passed away.

The Mitr team's admin console (requests, shops, chat) is a separate React + Vite site in `../web` (see `web/README.md`); the user approved React there. The Flutter app stays Flutter-only.

**Added 2026-10-18 (team request):** onboarding is now a conversation (text or on-device voice, Thai/English) that follows the patient's worries; therapist matching and booking for loved ones (now or after the passing); funeral wishes with matching and a low-cost package. **Voice is now in scope** (on-device speech-to-text and text-to-speech only) — this overrides the "no voice" rules below.

Removed and not to be rebuilt: the DEMO role switcher, clinician/nurse, organizer console, demo admin screen, caregiver dashboards and tasks, care guide, wishes hub (values conversation, contacts and sharing scopes, insurance, last-will metadata), symptoms, treatment and every health-record feature. Payments are now in scope (through the backend and 2C2P only; the app never handles card numbers).

## 0. READ THIS FIRST — NON-NEGOTIABLE SCOPE

Build **ONLY the Flutter frontend** for a **one-day Siriraj × MIT Oncology Hackathon prototype**. A separate teammate owns **FastAPI**, any AI services, the database, and InterSystems/FHIR integration. Do not implement or scaffold a backend, Next.js, React, Node.js API server, Prisma, SQLite server, or Python service.

**We want ALL product features visible and lightly functional, not deep or production-ready.** Every feature should have a believable screen, meaningful interaction, state, and a clear demo path. Prioritize a polished, complete cross-role journey over sophisticated internal logic.

**Primary differentiators (build first):** Living Will / advance care planning, funeral preferences, selective sharing with caregivers, after-death family coordination, and funeral organizer requests.

**Supporting oncology features (still build):** patient/caregiver symptom reports, quick check-ins, treatment/medication timeline, care guidance, clinician symptom summaries, basic alerts, and editable draft nursing notes.

**VOICE IS NOT PART OF THE CURRENT MVP.** All conversation and symptom capture are **TEXT ONLY** (forms, text chat, selectable prompts). Do not add microphone buttons, speech-to-text, text-to-speech, microphone permissions, or voice packages. Voice is a **BONUS / later iteration** only if explicitly requested after everything works.

**Product promise:** “Because even when patients lose their ability to speak, their wishes should not be lost.”

Users: adult oncology patients (especially advanced-cancer / supportive-care users), authorized family caregivers, clinicians, and optional funeral organizers. App language: **Thai-first**, with English code names. All patient and vendor data must be fictional and clearly marked **DEMO**. Use Asia/Bangkok-friendly date formatting.

## 1. Team ownership — important

### My responsibility: Flutter only
- Build Flutter app, UI/UX, navigation, role-based screens, reusable widgets, models/DTOs, forms, local validation, loading/empty/error states, screen state, and API client.
- Build a **mock repository** with consistent fictional records so **the complete demo works before FastAPI is ready**.
- Build a **remote repository** calling teammate's FastAPI once endpoints are available.
- Implement a single switch (`API_MODE=mock` or `API_MODE=remote`) without changing UI feature code.
- Provide an API contract in this document for coordination; make paths easy to adjust centrally.

### Teammate's responsibility: FastAPI (DO NOT BUILD)
- Business logic and authoritative data persistence.
- Authentication/authorization for actual backend requests.
- LLM text extraction / summarization and approved-document retrieval when applicable.
- InterSystems IRIS / FHIR / HIS interaction through FastAPI.
- Server-side access control, medical rules, audit events, and any partner integrations.

**Flutter must NOT call FHIR, OpenAI, or other LLM providers directly.** No API secrets or medical records hard-coded into production paths. If endpoint not ready, use local demo repositories, not a new homemade backend.

## 2. Coding agent working rules

1. Inspect existing Flutter repo first (`pubspec.yaml`, `lib/`, tests, assets). Preserve usable code and conventions.
2. If empty, scaffold a **single Flutter project** supporting Android/iOS, with Flutter Web as a responsive target for caregiver, clinician, and organizer dashboards. Never create a separate web application.
3. Use simple maintainable Dart, null safety, Material 3, responsive layouts, accessible tap areas, generous typography, and a calm reassuring healthcare visual identity. Make **My Wishes** the visual hero.
4. Preferred dependencies (only when needed): `flutter_riverpod` for state, `go_router` for navigation, `dio` or `http` for FastAPI calls, `intl` for dates, `shared_preferences` for mock-data persistence, `url_launcher` for official links, `fl_chart` for a small chart, `printing`/`pdf` for export only if time permits. Use one solution per concern; avoid unnecessary packages.
5. Implement features through interfaces such as `WishesRepository`, `SymptomsRepository`, `TreatmentRepository`, `CareRepository`, `ClinicRepository`, `FuneralRepository`. Two implementations: mock and FastAPI. UI widgets consume repository methods, never static JSON directly.
6. Mock mode is fully usable **offline**, including saves, edits, role switching, status updates, organizer quotes, and demo reset. Store only fictional data in local preferences; never treat this as secure storage for real records.
7. Remote mode uses one configurable `API_BASE_URL` and normal JSON REST. Centralize endpoint names, request/response parsing, timeout/error conversion, and optional dev auth header.
8. Build working taps and navigation. No blank pages, dead buttons, or fake success toasts. For genuinely non-implemented actions show a clear "Demo only / Not connected" explanation.
9. No backend, no database migrations, no live payments, no real government death notification, no actual legal execution, no medical diagnosis.
10. Do not ask nonessential clarifying questions. Choose sensible defaults, document API assumptions, and proceed. Run `flutter analyze`, `flutter test`, and available build(s), fixing failures.

## 3. Navigation and presentation

All roles live in the **same Flutter codebase**. Use an obvious, labeled **DEMO role switcher** (not a substitute for production authentication).

### Patient (mobile-first, bottom navigation)
- **Home** — today's status, next appointment/treatment, quick check-in, prominent "My Wishes" entry.
- **My Wishes** (PRIMARY) — personal values, Living Will, funeral wishes, trusted contacts, sharing, insurance, documents, last will.
- **Symptoms** — text reports, history, daily check-in, patient notes.
- **Treatment** — oncology treatments, medication/cycle timeline, relevant labs, print/share export.
- **More / Care Guide** — practical self-care education, questions for team, profile, consent, onboarding replay.

### Caregiver (mobile-first AND Flutter Web dashboard)
- **Today** — patient condition and recent check-ins (only if permitted), daily homecare status, timeline, and visible in-app demo warnings for flagged symptoms. On Flutter Web this is a responsive caregiver dashboard, not a new backend or separate React application.
- **Report** — caregiver-authored symptom report, daily observations, note.
- **Shared Wishes** — only patient-authorized wishes and documents; funeral preferences when allowed.
- **Tasks** — care tasks, then after-death checklist when demo event has been verified.
- **Care Guide** — caregiver instructions, basic insurance/funeral coordination and family contacts.

### Clinician / Nurse (Flutter responsive: tablet/web-style panel)
- Patient roster, basic flags, reported symptoms, 7/30/90-day timeline, treatment context, source-backed AI/templated visit summary.
- Alert inbox and follow-up actions; care preferences authorized for clinical sharing.
- Nursing notes: draft from selected reports, clinician edit, demo sign, addendum.
- Demo admin controls in a clearly labeled separate area; not a normal clinical feature.

### Funeral Organizer (Flutter responsive role view)
- List of minimal authorized inquiry requests, see request details, submit/edit estimate, update request status.
- No oncology or medical record visibility, ever.

Use `go_router` named routes, or existing equivalent, with a single responsive app shell. Caregiver, clinician and organizer dashboards run in the same Flutter project and adapt to larger widths on Flutter Web, without creating separate HTML/React apps. Do not build HTML or Next.js portals.

## 4. Feature inventory — ALL INCLUDED, SHALLOW DEPTH

Legend: **HERO** = highest-quality flows; **MVP** = working lightweight flow; **SIM** = clearly marked demo simulation.

### A. Onboarding, profile, and permissions — MVP
- 3 swipeable instruction panels: what app can do; difference between guidance and emergency care; privacy/sharing and sensitive wishes.
- Choose seeded demo identity: patient / linked caregiver / nurse / funeral organizer / demo admin.
- Show a fictional patient overview and trusted contacts; ability to invite/select a caregiver in mock mode.
- Patients grant/revoke categories independently: `care_wishes`, `funeral_wishes`, `treatment`, `symptoms`, `documents`, `insurance`, `last_will`.
- Caregiver and organizer UI must immediately respect sharing changes **in mock mode**; remote mode relies on FastAPI enforcing the same permission server-side.
- Show timestamps and statuses: draft, confirmed, shared, revoked. Never imply that a caregiver automatically inherits access.

### B. My Wishes / Living Will — HERO (build FIRST)
- Clearly **optional** and compassionate: this is about preserving preferences, not assuming the patient is dying soon.
- **Text-guided conversation or step-by-step form**, with prompts:
  - What matters most to you? What does a good day look like?
  - What comfort, relationships, beliefs or priorities matter?
  - Who should clinicians and family contact or involve?
  - What questions or worries do you want to discuss with a doctor?
  - What preferences would you like documented if you cannot communicate?
- Keep original typed answers. Show an **editable plain-language summary** returned by FastAPI `POST /api/v1/ai/wishes-summary` when available, otherwise create an explicitly labeled local **template summary**. Patient must approve it before marking confirmed. Version and allow later edits.
- Living Will education: distinguish **advance care preferences** from a legally effective medical Living Will; status checklist `not_started`, `draft`, `ready_to_discuss`, `formal_document_recorded`.
- Open official Thai e-Living Will site: `https://e-livingwill.nationalhealth.or.th/` via `url_launcher`.
- Add/view metadata for formal document (title, document type, date, mock URL/file reference). Actual upload can be optional and should use teammate's API when available; never claim a fake upload succeeded.
- **"What matters to me"** summary card; view in clinician role only if patient grants `care_wishes` permission; caregiver can view if separately authorized.

### C. Funeral preferences — HERO (build FIRST)
- Simple form for ceremony type, burial/cremation/other, religious/cultural preferences (optional), venue/area, budget range, flowers/music/personal notes, desired contact person, preferred provider.
- Save/edit/review funeral wishes; mark draft/confirmed; show precise sharing status and who can see them.
- The patient's wishes are preferences, **not a binding funeral contract or confirmed booking**.
- Caregiver sees only patient-shared preferences. Let authorized caregiver select one seeded organizer, request estimate and view returned quote.
- Organizer receives only minimal authorized funeral details, submits example quote, updates status `requested -> quoted -> interested/declined`.
- **Organizer-pays revenue** is a future business hypothesis; show "Partner referral fee (future)" in organizer demo only. No charges or real payments.

### D. After-death family coordination, insurance, will, documents — MVP/SIM
- **After-death mode: SIM ONLY.** Demo admin triggers **"Death verification received (SIMULATED)"** with a confirmation modal and timestamp; it is not a caregiver self-declaration, actual government push, or medical verification.
- Nominated authorized caregiver sees task list: obtain official death documentation, notify relevant family, contact funeral organizer, review policy contacts, handle insurance claim checklist, seek legal/estate support.
- Each task can be completed/uncompleted and optionally annotated. Do not invent government deadlines.
- Insurance inventory: fictional provider, policy nickname/number, beneficiary/contact, basic claim requirements status. No insurer API, calculation, or claim submission.
- **Last Will / Estate**: reference/metadata and trusted legal contact only; separate from medical Living Will. No binding AI will drafting.
- Documents library: types `living_will`, `last_will`, `insurance`, `identity_checklist`, `other`; display metadata, access scope and file/reference status. Mock attachment records are allowed; real binary upload depends on FastAPI.
- Explicit permission distinction: clinical staff get clinical wishes when authorized, not estate documents by default; organizer never receives insurance/medical documents.

### E. Symptoms and Patient/Caregiver Notes — MVP
- **Text only**: structured symptom entry plus free-text note. Symptoms: fever/chills, pain, nausea/vomiting, fatigue, diarrhea, shortness of breath, other. In `other`, support narrative of additional issues (mouth/swallowing, eating, skin, tingling, bleeding, urinary, mood, cognition, etc.) without making a giant questionnaire.
- Inputs: symptom, onset date, measured temperature if fever, severity, frequency, trajectory, effect on daily activities, actions taken, outcome, request for help.
- Capture reporter identity and source: patient-self-report vs caregiver-observed vs caregiver-relayed; time symptom occurred vs time submitted.
- Keep original submitted text and optional editable structured summary; do not label a symptom as a clinician-confirmed ADR.
- Daily quick status: `comfortable`, `some_symptoms`, `need_help`; optional journal, medication experience, daily function, questions for clinician, patient goals, caregiver observations.
- Show simple list/timeline with 7/30/90-day filters, repeated symptom tracking, very simple trend indicator; annotate treatment dates when supplied.
- Demo-only deterministic warning examples: measured fever >=38°C reported during chemotherapy -> **"Contact your oncology team immediately"**; severe breathing problems -> emergency-care instruction. These are not comprehensive triage rules. Must visibly say "Not monitored 24/7. Seek urgent care in emergencies." Alerts are demonstration only; FastAPI will ultimately own clinical rule decisions.
- Patient and caregiver entries remain distinct; never overwrite patient notes with caregiver notes.

### F. Cancer treatment, medication, labs, ADR timeline — MVP
- Patient treatment overview: cancer diagnosis/stage **if known**, treatment type (chemotherapy, radiotherapy, targeted therapy), current regimen/cycle, last **administered** and next **planned** date.
- One combined timeline containing administered/planned medications, cycles, supportive meds, labs (e.g. CBC/ANC), symptoms, suspected/clinician-assessed ADR labels, delays/holds, dose adjustment history, hospital visits.
- Tap event -> detail: date, medication or procedure, source badge (`Mock FHIR`, `Patient reported`, `Clinician confirmed`), planned-vs-actual, optional dose and cycle.
- Small trend or status panel for labs and ADR follow-up; quick filter by chemo/radiotherapy/targeted/symptoms/labs.
- Basic medication and cycle monitoring are READ-ONLY; show prior historical delays/changes; **no dose calculation or automatic treatment approval**.
- Export a readable patient summary using `printing`/`pdf` if practical, otherwise CSV/shareable plain text with a working button. Show that exported data is fictional in demo mode.

### G. Education and self-care guide — MVP
- Thai static articles for post-treatment care, hydration, mouth care, fatigue, fever/urgent symptoms, caregiver support, palliative care, Living Will vs Last Will, insurance/funeral basics.
- Search/filter articles. Show source/title and clear "education, not individualized medical advice" label. Use only curated local sample sources unless teammate's retrieval endpoint returns approved content.
- Lightweight typed "Ask a question" field: call `POST /api/v1/ai/care-guide-answer` if backend ready; otherwise keyword-match approved local snippets or display safe fallback "Please ask your care team." Never fabricate a medical citation.
- Caregiver daily help checklist with complete/incomplete state.

### H. Clinician/nurse view — MVP
- Patient list with last check-in, symptom changes, last treatment, alerts, and visit date.
- Timeline view: 7/30/90-day symptom reports + treatment overlay + patient/caregiver attribution.
- Visit summary: backend text summary if available; otherwise clearly labeled generated local draft assembled from actual mock reports. Include dates and missing data, with links/IDs back to the source.
- Alert inbox: `new`, `acknowledged`, `reviewed`, `closed`; clinician can assign owner, add follow-up action and change status. Show monitoring-hours disclaimer.
- Nursing note: generate a **draft** from selected data; edit a short SOAP template; demo sign; allow addendum after signing. Never invent normal examinations or medication administration. Signing is **a simulation**, not EHR attestation.
- Simple clinician medication/lab monitoring overview: flagged historical items, pending reviews, and follow-up dates; no rule authoring or prescribing.
- Authorized care wishes visible on a separate card; private funeral and insurance fields are hidden.
- HIS/FHIR integration metadata is shown only as source labels. No direct FHIR access or HIS write-back in Flutter.

## 5. PRIMARY user journeys — IMPLEMENT END TO END

### Journey 1 — Patient documents wishes (hero)
1. Open Flutter app -> onboarding -> switch/select Patient demo persona.
2. Home -> highlighted **My Wishes** -> answer typed guided prompts.
3. Review local template / API-generated summary, edit and confirm; see saved version and update timestamp.
4. Read Living Will explanation -> open official service -> set document status/add reference.
5. Open Funeral Preferences -> complete editable preferences form -> confirm.
6. Select trusted caregiver and selectively share `care_wishes` and `funeral_wishes`.
7. Switch to caregiver -> see only authorized data. Switch to clinician -> see only authorized clinical care preferences.

### Journey 2 — After-death family and organizer (hero)
1. In **Demo Admin** screen, trigger fictional **verified death event** with confirmation.
2. Switch to nominated caregiver -> after-death task board appears with authorized preferences and documents.
3. Open Funeral -> pick a fictional vendor -> send request for quotation.
4. Switch to Organizer -> request is visible without patient medical data -> enter quotation.
5. Switch caregiver -> read quote, mark interested or declined; task status reflects that choice.
6. Demonstrate that removing permissions hides protected information.

### Journey 3 — Oncology symptom report -> clinician action (supporting)
1. Switch Patient or Caregiver -> report a symptom through **TEXT**, not voice.
2. Save report and show it in timeline, with reporter type.
3. If demo red-flag rule applies, display clear user instruction and create demo alert; do not claim a real emergency notification occurred.
4. Switch Clinician -> review alert, acknowledge, note follow-up, close after review.
5. View 90-day patient symptom + treatment summary and draft/edit a nursing note.

### Journey 4 — Treatment / self-care (supporting)
1. Patient opens Treatment -> current chemo cycle and historical radiation/targeted therapy events.
2. Tap cycle and see planned vs actual administration, dates, labs and related symptom reports.
3. Search Care Guide and read a source-labeled recommendation.
4. Export/show/share treatment timeline.

## 6. Suggested Flutter screens and feature folders

Use the existing project conventions when present. Suggested simple layout:

```text
lib/
  main.dart
  app.dart
  core/
    config/app_config.dart               # API_MODE and API_BASE_URL
    network/api_client.dart              # FastAPI HTTP client
    network/api_paths.dart               # single source of endpoint names
    routing/app_router.dart
    demo/demo_session.dart               # role switcher + reset (demo ONLY)
    widgets/                              # shared cards, status chips, etc.
  data/
    models/                               # DTOs / JSON serialization
    repositories/                         # repository interfaces
    mock/                                 # seeded fictional data + persistence
    remote/                               # FastAPI implementations
  features/
    onboarding/
    patient_home/
    wishes/                               # living will, funeral, sharing
    legacy/                               # insurance, docs, after-death tasks
    symptoms/
    treatment/
    care_guide/
    caregiver/
    clinician/
    organizer/
    demo_admin/
  theme/
  l10n/                                   # or simple Thai strings file
```

Suggested navigation route names (adapt existing router rather than creating duplicates):
- `/onboarding`, `/role-select`, `/patient/home`, `/patient/wishes`, `/patient/wishes/living-will`, `/patient/wishes/funeral`, `/patient/wishes/contacts`, `/patient/wishes/documents`, `/patient/wishes/insurance`, `/patient/wishes/last-will`
- `/patient/symptoms`, `/patient/symptoms/new`, `/patient/treatment`, `/patient/guide`
- `/caregiver/today`, `/caregiver/report`, `/caregiver/shared-wishes`, `/caregiver/tasks`, `/caregiver/after-death`
- `/clinic/patients`, `/clinic/patients/:id`, `/clinic/alerts`, `/clinic/notes`
- `/organizer/requests`, `/organizer/requests/:id`, `/demo-admin`

Avoid 30 independently styled screens. Share form elements, tab shells, timeline components, and detail bottom sheets. Put less-used modules inside compact grouped menus.

## 7. FastAPI integration contract — PROPOSED; coordinate with teammate

**This is a suggested frontend contract, not a claim that these endpoints already exist.** Expose endpoint strings in `api_paths.dart` so they can be changed when the backend teammate finalizes the OpenAPI spec. Treat FastAPI as source of truth in remote mode. Do not generate FastAPI implementation.

### Config and transport

- `--dart-define=API_MODE=mock` (default) or `--dart-define=API_MODE=remote`
- `--dart-define=API_BASE_URL=http://10.0.2.2:8000` for Android emulator talking to local FastAPI. For iOS simulator use `http://localhost:8000` when appropriate. For physical devices use a reachable LAN address; for Flutter Web backend needs proper CORS. Base URL remains configurable.
- Preferred path prefix `/api/v1`, JSON request/response body, timestamps in ISO 8601 (with timezone), stable opaque IDs, `GET/POST/PATCH` and consistent HTTP errors.
- Auth for real integration: token if teammate supplies login; use `Authorization: Bearer <token>` in a centralized interceptor. Demo persona switch **must never be treated as backend permission**.
- If remote server unreachable: show retry/error; optionally offer a **clearly labeled** switch to mock mode. Never silently mix remote and mock medical records or show a fake successful save.
- Backend returns approved access-filtered data; frontend also hides unauthorized sections for UX. The server must enforce access regardless of UI.

### Endpoint suggestions

| Feature | Suggested endpoint(s) | Flutter action |
|---|---|---|
| Health / session | `GET /health`, `GET /api/v1/me` | Connectivity, user/role |
| Patient profile | `GET /api/v1/patients/{id}` | Profile/overview |
| Caregiver link / scopes | `GET /api/v1/patients/{id}/access`, `PATCH /api/v1/patients/{id}/access` | Grant/revoke sharing |
| Wishes | `GET /api/v1/patients/{id}/wishes`, `POST /api/v1/patients/{id}/wishes`, `PATCH /api/v1/wishes/{wishId}` | Create/update/confirm summary |
| Living Will | `GET/PATCH /api/v1/patients/{id}/living-will` | Status + document reference |
| Funeral preferences | `GET/PATCH /api/v1/patients/{id}/funeral-preferences` | Save/review preferences |
| Documents / insurance | `GET/POST /api/v1/patients/{id}/documents`, `GET/POST /api/v1/patients/{id}/insurance` | List/add metadata |
| Symptom reports | `GET/POST /api/v1/patients/{id}/symptoms` | Report, list, timeline |
| Daily status | `GET/POST /api/v1/patients/{id}/check-ins` | Check-in |
| Treatment timeline | `GET /api/v1/patients/{id}/treatment-timeline` | Display FHIR/HIS-normalized data |
| Care guide | `GET /api/v1/care-guides` | Read approved content |
| Care tasks | `GET/PATCH /api/v1/patients/{id}/tasks` | Checklist and completion |
| Clinical roster / alerts | `GET /api/v1/clinic/patients`, `GET /api/v1/clinic/alerts`, `PATCH /api/v1/clinic/alerts/{id}` | Dashboard and alert actions |
| Nursing notes | `GET/POST /api/v1/clinic/patients/{id}/nursing-notes`, `PATCH /api/v1/clinic/notes/{id}` | Draft/review/sign demo |
| Visit summary | `GET /api/v1/clinic/patients/{id}/visit-summary?days=90` | Summary card |
| Demo death event | `POST /api/v1/demo/patients/{id}/verify-death` | Admin only, explicitly simulated |
| Funeral inquiries | `GET/POST /api/v1/funeral/requests`, `PATCH /api/v1/funeral/requests/{id}` | Request / status |
| Organizer quotes | `POST /api/v1/funeral/requests/{id}/quotes` | Quote |
| Optional AI text summaries | `POST /api/v1/ai/wishes-summary`, `POST /api/v1/ai/symptom-summary` | Server-side LLM or fallback |
| Optional care-guide Q&A | `POST /api/v1/ai/care-guide-answer` | RAG answer + cited source or safe fallback |

### Important DTO fields

Provide typed Dart DTOs (manual `fromJson/toJson` is fine; avoid codegen complexity when short on time):

- `DemoUser { id, name, role, patientId? }`
- `PatientSummary { id, displayName, diagnosis?, treatmentType?, nextVisitAt? }`
- `AccessGrant { contactId, scopes[], status, updatedAt }`
- `Wish { id, patientId, rawAnswers, summary, version, status, confirmedAt?, updatedAt }`
- `LivingWill { patientId, status, documentRef?, updatedAt }`
- `FuneralPreference { patientId, ceremonyType?, disposition?, religion?, venue?, budgetRange?, notes?, organizerContact?, status }`
- `DocumentRecord { id, patientId, type, title, reference?, accessScopes[], updatedAt }`
- `InsuranceRecord { id, patientId, provider, policyNickname?, beneficiary?, claimStatus? }`
- `SymptomReport { id, patientId, reporterId, reporterRole, reporterSource, symptom, freeText, onsetAt?, occurredAt?, submittedAt, severity?, trend?, temperatureC?, needHelp, status }`
- `CheckIn { id, patientId, status, reportedBy, recordedAt }`
- `TreatmentEvent { id, patientId, type, title, cycle?, plannedAt?, administeredAt?, status, source, details? }`
- `LabResult { id, patientId, name, value, unit, measuredAt, referenceRange? }`
- `Alert { id, patientId, ruleId, severity, status, ownerId?, sourceReportId?, createdAt, followUpNote? }`
- `NursingNote { id, patientId, authorId, subjective, objective?, assessment?, plan?, status, sourceIds[], signedAt? }`
- `FamilyTask { id, patientId, title, category, isComplete, note? }`
- `FuneralRequest { id, patientId, organizerId, minimalDetails, status, quote? }`

Avoid over-modeling: enough data to support the visible demo, safe null handling, and stable seeded IDs. Agree with FastAPI teammate on field names and use a mapping layer if their response differs. Do not implement FHIR parsing in Flutter; FastAPI returns normalized treatment DTOs.

## 8. Seeded cross-role demo scenario (the same story everywhere)

Create **one fictional patient** with an adult child/caregiver, a nurse, one organizer, a chemotherapy treatment cycle, several past symptom reports, and a partly completed wishes plan. Seed 2–3 additional demo patients for the clinician roster. The same IDs must be reused across every repository.

- Patient enters text about personal values, approves a summary, records funeral wishes and shares with caregiver.
- Caregiver sees shared details but cannot see unshared medical/legal items.
- Clinician sees only clinical care wishes and separate symptom information.
- Admin simulates verified-death event (visibly DEMO).
- Caregiver sees checklist and requests funeral estimate; organizer sees minimized inquiry; quote returns to caregiver.
- Symptom example shows deterministic educational red-flag notice and clinician alert. Never claim a nurse has reviewed it until the demo clinician actually marks it acknowledged/reviewed.

Demo content must not show real names/HNs, fake government connectivity, or a fabricated legal document status.

## 9. Safety / privacy / clinical / legal requirements

- In every role, label fictitious records and simulations; do not ask testers to upload real health or legal records.
- A draft of patient values is not a legal Living Will; **Living Will and last will are different**. Use the official e-Living Will link without claiming integration.
- Never auto-generate a binding medical decision, legal will, funeral contract, verified death, diagnosis, prescription, or chemotherapy dose adjustment.
- Alert wording is educational and uses simple demo rules; not a validated clinical triage system. Explicitly state the app is not monitored 24/7 and advise appropriate urgent/emergency medical care.
- Source and reporter labels are visible. Separate patient report, caregiver observation, clinician assessment, planned treatment and actual administration.
- AI-generated content is a **draft**, must be confirmed by patient/clinician, and must not invent medical findings; show original source when applicable.
- No caregiver auto-access to records; no medical/insurance data in organizer requests. Server must enforce scopes in remote mode; mock repository enforces them for the demo.
- No payment processing and no real insurer/government calls. A funeral partner fee is a business hypothesis only.
- Mock local persistence is **not encryption or production security**. Never store real PHI there.

## 10. Implementation order — one day, Flutter only

1. Examine repo; configure Material 3, navigation, Thai copy, role switcher, seed models, repositories, mock persistence, mock/remote config.
2. **Hero:** My Wishes text prompts -> edit/approve summary -> Living Will status / official link -> funeral preferences -> scoped sharing.
3. **Hero:** caregiver shared wishes -> demo after-death checklist -> organizer quote cycle -> permissions check.
4. **Supporting:** patient/caregiver TEXT symptom reports -> quick check-in -> timeline -> clinician alert follow-up and summary.
5. **Supporting:** treatment timeline / labs / export -> care guide / typed Q&A fallback -> simple nurse draft note / sign demo.
6. Implement/verify FastAPI `Remote...Repository` adapters against the teammate's available endpoints. Use mock for any contract not yet implemented and label demo mode clearly; do not invent backend.
7. UI polish, offline/demo reset, permission and state persistence tests, responsive layout, `flutter analyze`, `flutter test`, and any available build.
8. **BONUS ONLY (not now):** Thai voice input/output. Do not start this until expressly asked.

## 11. Acceptance checklist

- [ ] One Flutter project runs in `API_MODE=mock` with no backend needed.
- [ ] App contains no Next.js/React/Python backend and **no voice recording/UI/dependency**.
- [ ] Role switcher shows Patient, Caregiver, Clinician, Organizer, and Admin clearly as DEMO; caregiver and clinician dashboards render on Flutter Web.
- [ ] Patient can type answers, edit/confirm/version wishes, and see official Living Will link/status.
- [ ] Patient can save funeral preferences, choose trusted contact and grant/revoke specific scopes.
- [ ] Caregiver's shared view updates when permission changes; protected items remain hidden.
- [ ] After simulated admin death-verification, caregiver can manage practical checklist.
- [ ] Caregiver can request organizer quote; organizer can respond; caregiver sees the result.
- [ ] Organizer cannot view diagnosis, symptoms, medication, insurance, or private documents.
- [ ] Patient/caregiver can enter TEXT symptom reports with correct reporter attribution.
- [ ] Red-flag demo report shows non-LLM urgent guidance and an alert; clinician can acknowledge and record follow-up.
- [ ] Patient and clinician can see 7/30/90-day history and planned vs administered treatment events.
- [ ] Care guide is readable/searchable; typed questions produce source-backed reply or safe fallback.
- [ ] Clinician sees editable draft nursing note and can complete a simulated sign/addendum workflow.
- [ ] Treatment/symptom summary can be exported or shared using a working interaction.
- [ ] Every screen has usable loading/empty/error/permission-denied states; no dead buttons.
- [ ] Remote API base URL and endpoint paths are configurable; backend absence doesn't prevent mock demo.
- [ ] `flutter analyze` and `flutter test` pass, and an available demo build launches.

## 12. README and handoff requirements

Document:
- How to run: `flutter pub get`, `flutter run --dart-define=API_MODE=mock`, `flutter run --dart-define=API_MODE=remote --dart-define=API_BASE_URL=http://10.0.2.2:8000` (adjust URL for device).
- Android emulator / iOS simulator / real device / Flutter Web FastAPI connectivity notes.
- Role-switch walkthrough and four demo journeys.
- List of agreed vs proposed FastAPI endpoints and any unresolved DTO field assumptions; never represent proposed paths as confirmed.
- The fictional demo dataset, permission limitations, where mock state is stored, and demo reset operation.
- What is simulated (death verification, legal status, quote, clinical alerts, mock nursing signature) and what is real (Flutter UI interactions and persistence in mock mode).
- What is **not built**: voice, FastAPI, actual FHIR client, real HIS integration, legal execution, payment, government messages.
- Short business hypothesis: B2B hospitals for advance care coordination + optional future funeral organizer service fees. No real billing in prototype.

## Final principle

**Flutter frontend only. TEXT FIRST. Living Will + Funeral FIRST. All features shallow but navigable. FastAPI belongs to teammate. Voice is a BONUS, not MVP.**
