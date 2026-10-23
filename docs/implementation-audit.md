# Implementation audit

Baseline for `MITR_PRODUCTION_IMPROVEMENT_SPEC.md` (PR-00). Taken on 21 October 2026 at commit `9df1671` (app `0.2.0+13`). Everything below was read from the code or produced by running a command; nothing here is a plan.

## Repository

| Path | What it is |
|---|---|
| `flutter/` | The mobile app. Flutter, Riverpod 3 for state, go_router 17 for navigation, `http` for the API, `shared_preferences` for local state, gen-l10n ARB files for Thai and English. |
| `backend/` | FastAPI on PostgreSQL through SQLAlchemy and Alembic (12 migrations). Argon2 password hashing, HS256 JWT sessions, Fernet file encryption, 2C2P payments, Claude for drafts. |
| `web/` | The team console and partner portal. React and Vite. |
| `docs/tickets/` | Tickets 01 to 15 for Mitr 2.0 (family protection). |
| `demo/` | Demo videos. |

The spec says "do not assume a backend exists". One does. It already implements circles, shares, tasks, the activity feed, the vault, notifications, verified passing, payments and consent records, and the app's mock answers the same paths.

## Baseline checks

| Command | Result |
|---|---|
| `cd backend && uv run pytest -q` | 104 passed |
| `cd backend && uv run ruff check .` | All checks passed |
| `cd backend && uv run ruff format --check .` | 2 files would be reformatted (already so at `9df1671`) |
| `cd flutter && flutter analyze` | No issues |
| `cd flutter && flutter test` | 109 passed, including `tour_test.dart`, which opens every screen per persona in both languages at small-phone width |

## Real and mock boundaries

- **App data source.** Repositories call `ApiDataSource` (`flutter/lib/data/sources/api_data_source.dart`), implemented by `ApiClient` (HTTP) and `MockDataSource` (`flutter/lib/data/mock/`), which answers from `assets/demo/snapshot.json`. The snapshot is recorded from the backend's demo data by `backend/app/demo_snapshot.py`. The choice is made once in `reposProvider` (`flutter/lib/core/providers.dart`). There is no per-request fallback from API to mock, so an API failure surfaces as an error, not as demo data.
- **Which builds use the mock.** At `9df1671` the mock was the default for any build without `API_BASE_URL` or `MOCK=false`. The TestFlight flow (`flutter build ipa --release`) passes no defines, so builds `+12` and `+13` ship the demo. PR-01 makes the environment explicit (below).
- **Payments.** Off by default on the server (`PAYMENTS_ENABLED=false`). Confirming an order or booking creates a request for the team to call; nothing is charged. With payments on, `backend/app/payments/twoc2p.py` opens a 2C2P payment token, and the notify route decodes 2C2P's signed JWT payload before settling. The request fields follow 2C2P v4.3 docs but have never run against 2C2P. The mock never marks anything paid; `confirmOrder` sets `confirmedAt` only.
- **AI.** The conversation is rule-based (`backend/app/engine/chat.py`); Claude only rewords replies when `ANTHROPIC_API_KEY` is set and falls back to rule text on any error. Wishes drafts have a rule fallback. The app's mock uses canned replies from the snapshot.
- **Email.** Codes and notices go to an `outbox` table (`backend/app/mailer.py`). No provider is connected.
- **Death verification.** A family member's notice is a report. Staff verify it in the console (`services.verify_passing`), which releases held therapy, last messages and the after-loss checklist. States are `none`, `reported`, `under_review`, `verified` and `disputed`. Before verification the person reported can withdraw it; after, they or their circle can dispute it, and only an admin can reverse it.

## Identity and sessions

- Email and password, email codes (6 digits, 10 minutes) for verification and reset, versioned consent records. `token_version` on the account ends old sessions after a reset or "sign out everywhere".
- **Contradiction.** `FEATURES.md` and `flutter/CLAUDE.md` say sign-up and reset use a security question. The code does not. `Account.security_question` (`backend/app/models.py:71`) is a column nothing writes or reads, and reset is email-code only.
- App tokens live 30 days with no refresh or rotation. The app stores the session JSON, token included, in `SharedPreferences` (`flutter/lib/core/session/session.dart`), which is not the platform keychain or keystore.
- Sign-in, sign-up, reset, join and invite lookups are rate-limited in process (`backend/app/ratelimit.py`). Forgot-password answers 204 whatever the email.

## Circles, invitations and tasks

- **Circle.** One per person. `FamilyMember` (`backend/app/models.py:91`) is both the invitation and the membership, keyed by the owner (`patient_id`). Roles are `coordinator` and `member`. A person can belong to several circles; the app picks whose records to read with `?for=<personId>` (`subjectProvider`).
- **Shares.** One row per category (`plan`, `documents`, `vault`, `funeral`, `therapy`, `tasks`, `legacy`, `policies`) in `shares`. Authorization is server-side through `can_see(category)` and `manager` dependencies in `backend/app/access.py`. Membership alone grants nothing beyond the invite's initial permissions (`["funeral", "tasks"]` by default).
- **Invitations.** Codes are `MITR-` plus 6 characters from a 31-letter alphabet, stored in plain text, with no expiry and no revoke other than deleting the member. `GET /invites/{code}` returns the owner's name, the invitee's name and their relation to anyone holding the code. The spec's CIR-02 wants expiring, revocable, hashed tokens and a preview that shows less.
- **Tasks.** `Task` (`backend/app/models.py:356`) has title, detail, category (`care`, `funeral`, `admin`, `legacy`, `other`), a single `assignee`, a due date and `todo` or `done`. `PATCH /tasks/{id}` (`backend/app/routers/care.py:130`) lets a member assign a task to themselves even when another member already holds it, so "take on" silently overwrites someone else's claim. There is no claim endpoint, no capacity, no optimistic concurrency and no `cancelled` state. The app's `TasksScreen` (`/care/tasks`) and `ActivityScreen` (`/care/activity`) exist but nothing links to them.

## Files

- Uploaded through the API, encrypted with Fernet (`backend/app/crypto.py`), stored on local disk under `FILE_DIR`, size-capped by `MAX_UPLOAD_MB`. Downloads go through an authorized, audited route; there are no public URLs.
- Not present: MIME or extension allow-list, malware scan, quota, object storage, backups.
- Release rules are per file: `now` or `after_passing`.

## Telemetry

No analytics or crash-reporting SDK in `flutter/pubspec.yaml` or `backend/pyproject.toml`. Notification bodies are stored as a kind plus parameters and rendered in the reader's language.

## Navigation and deep links

Routes are in `flutter/lib/core/routing/app_router.dart`. The tab bar shows Home, My wishes, Funeral and Family (individual view) or Home and Family (family view). Every route from earlier builds is still registered, including the hidden `/protection`, `/market`, `/claims`, `/goal`, `/support`, `/assistant`, `/care/tasks`, `/care/activity` and `/care/memorial`, and `_moved` redirects four older paths. Signed-out users are sent to `/welcome` for anything outside `_publicPaths`.

The account carries `isPatient`, and the app's view (`individual` or `family`) is a per-device preference, not an authorization role. The server already models access per circle and per category.

## PR-01 (this change)

- `flutter/lib/core/config/app_config.dart` adds `AppEnvironment` (`demo`, `staging`, `production`) from `--dart-define=APP_ENV`. Only `demo` reads the snapshot. Without `APP_ENV`, older defines keep their meaning: none is the demo, `API_BASE_URL` or `MOCK=false` is staging. Production refuses to start without an https `API_BASE_URL` and `MEMORIAL_BASE_URL`, with `MOCK=true`, or with `API_DEV_TOKEN`; `main.dart` then shows a "misconfigured build" screen instead of the app. Covered by `flutter/test/config_test.dart`.
- `backend/app/config.py` also refuses production with non-https `CORS_ORIGINS`, payments on without 2C2P keys, payments on against the 2C2P sandbox, or an unknown `ENVIRONMENT`. Covered by `backend/tests/test_config.py`.
- After the change: backend 113 passed, Flutter analyze clean and 114 passed.

A production build is now:

```bash
flutter build ipa --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://<api host> \
  --dart-define=MEMORIAL_BASE_URL=https://<web host>/memorial/
```

TestFlight builds without defines remain demo builds, as before.

## Proposed PR breakdown

| PR | Change | Files |
|---|---|---|
| PR-02 | Atomic task claim. Add `version` and `cancelled` to `Task`, a `POST /tasks/{id}/claim` that refuses a held task with 409, and stop `PATCH` from overwriting another member's assignment. | `backend/app/models.py`, `backend/app/routers/care.py`, new migration, `backend/tests/test_family_center.py`, `flutter/lib/features/care/tasks_screen.dart`, `flutter/lib/data/mock/mock_store.dart` |
| PR-03 | Invitations. Hash codes, add `expires_at` and `revoked_at`, a revoke route, and a preview without the invitee's name and relation. Keep old codes working until they expire. | `backend/app/routers/auth.py`, `backend/app/routers/family.py`, `backend/app/models.py`, migration, tests, `flutter/lib/features/settings/family_screen.dart` |
| PR-04 | Session storage. Move the token to the platform keychain or keystore, migrating the stored session once. Needs a new dependency (`flutter_secure_storage`). | `flutter/lib/core/session/session.dart`, `flutter/pubspec.yaml` |
| PR-05 | Upload validation. MIME and extension allow-list and per-person quota. Malware scanning needs a service decision. | `backend/app/routers/vault.py`, `backend/app/storage.py`, tests |
| PR-06 | Situation-based welcome and three destinations behind a flag, keeping every route in `app_router.dart`. Needs the copy and product decisions in `open-decisions.md`. | `flutter/lib/features/onboarding/`, `flutter/lib/core/routing/app_router.dart`, ARB files |

Death-report disputes, matching 2C2P settlement reports and the post-loss navigator wait on the decisions in `docs/open-decisions.md`.

## Done since the audit

The spec's P0 safety items went first, then its welcome and navigation PR. Commit numbering here follows the table above, not the spec's section 13.

| Change | Commit | What changed |
|---|---|---|
| Atomic task claim | `95591f2` | `POST /tasks/{id}/claim` and `/release`. A conditional update makes sure only one claim wins. Eight concurrent claims against Postgres gave one 200 and seven 409s, ten times over. `PATCH` takes a `version` and no longer overwrites someone else's claim. Tasks can be `cancelled`. |
| Invitation expiry | `7e6af11` | Codes expire after 14 days. The owner can issue a new one. The preview no longer shows the invitee's name. |
| Keychain session | `ef9a2b8` | The token moved to `flutter_secure_storage`. A token found in preferences is moved once, then removed. |
| Upload validation | `4354ef9` | Only PDF, JPEG, PNG and HEIC are accepted, recognised from the file's bytes, and anything else gets a 415. There is a per-person quota (`MAX_STORAGE_MB`) and downloads are sent with `nosniff`. |
| Welcome and three tabs | `76c8f7c` | Behind `CIRCLE_NAV`. The welcome offers four situations, and each opens a first-steps page anyone can read before signing up. Home shows up to three next steps for the chosen situation. The tabs are Home, My Circle (`/family`) and My Space (`/space`). Home and My Space always show your own records. My Circle shows the circle chosen there. There is no progress score and no funeral step. Every older route still opens. |
| Help requests | `4c81010` | Requests now have a kind (`transport`, `meals`, `errands`, `visiting`, `paperwork` or `other`), and older categories stay valid. There is an optional place, which only the person who takes the request on and whoever runs the circle can see. Everyone else gets `placeHidden`. A helper can finish or reopen only their own requests or open ones, and can give a request back. The person holding a request is told when its time or place changes or when it is cancelled. Notices link with `?for=` and open the right circle. The form shows who will see the request before it is sent. The task screen now works out manager and "me" from the circle that is open, not from the account's role. Migration `9e3f4a5b6c7d`. |
| Requests for several helpers | `1d2b9cc` | A request can need between 1 and 20 people (`helpersNeeded`). With more than one place, each person takes a place themselves: `assignee` stays empty and `helpers` lists who said yes. Taking and giving back a place change the list only from the version that was read, retrying on a clash, so two people cannot both get the last place. The place, the change notices and the right to tick it done cover every helper. Making a request smaller never drops someone who already said yes (409 `more_helpers_than_that`), and naming one assignee on a shared request is refused (422 `helpers_sign_up_themselves`). The app shows "x of n helping" and an "I can help" button while places remain. Migration `c06d7e8f9a0b`. |
| Per-file sharing | `d2d72d2` | Each vault file now says who besides its owner may open it. The choices are nobody (`private`, the default for new files), the circle members the owner picks (`selected`), or everyone with document access (`circle`, which is what every file allowed before). Existing files migrate to `circle`, so nobody loses access they already had. A file outside the caller's audience is missing from the list and gives 404 on download, change and delete. The files list no longer returns 403 to members without document access, because a file may be shared with them directly. Only the owner can change who may open a file, only to people who have joined the circle, and each real change is audited as `file_audience_<audience>`. A coordinator's own upload is shared with that coordinator. Before saving, the sheet names who will gain and who will lose access, and says when the file only opens after the passing. The family view counts the files a member can open, so the vault link shows for them. Migration `af4b5c6d7e8f`. |
| Living Will status | `38a7791` | The Living Will now has three states: `not_started`, `opened_official_site` and `user_reported_complete` (`GET /me/living-will`). Going to the official site from the Living Will screen or the chat card records the time (`POST /me/living-will/opened`); a link that fails to open records nothing. Ticking "I have made my e-Living Will" or saying so in the conversation counts as the person telling us, and the screen says Mitr has not checked the official record, so it does not show the document is valid. There is no verified state, because Mitr has no way to check NHCO's records. Once reported, the screen suggests telling someone they trust. The screen also says Mitr gives general information, not medical or legal advice. `livingWill` on `/me/summary` uses the same three values instead of `none`, `to_do` and `made`. Only the person can read or change it. Migration `b05c6d7e8f9a`. |
| File share notices | `46adaca` | When the owner widens who may open a file, each person who can now open it and could not before gets a notice that the owner shared a document, linking to the vault in that circle. The notice leaves out the file's name, which may be private. Nobody is told about a file kept until after the passing, since they cannot open it yet, and nobody is told twice for the same file. |
| Withdrawing a mistaken death report | `c409494` | When a family member reports a passing, the person reported is told in the app and by email. While staff have not verified it, they can say it was a mistake from Home (`POST /me/passing-report/withdraw`, owner only). That clears the report, so staff can no longer verify it, logs and audits the withdrawal, and tells the circle. After verification the report cannot be withdrawn from the app, because held messages and documents are already released; staff reverse it instead (next row). |
| Reversing a wrong verification | `b30e7ca` | An admin (not an agent) can undo a verified passing from the case card in the console, with a reason of at least 10 characters (`POST /admin/patients/{id}/reverse-passing`). Released last messages lock again, after-passing documents close again because release is checked live, open after-loss tasks are cancelled rather than deleted, held therapy that had started goes back to waiting, and a published memorial is unpublished. The case steps clear and the status returns to none. The reason goes to the journal and the action to the audit table. The circle and the person are told in the app and by email. The console shows how many messages were locked again and tasks cancelled, and reminds staff to call the family and any shop already at work, because what people already read cannot be unseen. A later true verification brings the checklist back. The demo loader now uploads a small PDF, since the vault refuses text files since `4354ef9`. |
| Payment reconciliation, first part | `60adcbc` | The hourly job (`app.jobs`) asks 2C2P about every payment still pending between 15 minutes and 2 days old and settles it the same way the notification and the app's "check payment" do, so a paid order is confirmed even when both of those were missed. One unreachable answer is counted and the rest carry on. With `PAYMENTS_ENABLED` off it asks nothing. A second payment for an order or booking that is already paid no longer replaces the first: it becomes `refund_due` and the order keeps its first confirmation. The console dashboard lists those, and payments still pending after 2 days, for staff to check against 2C2P and refund or follow up (`GET /admin/payments/attention`). This was tested only against a stand-in for 2C2P, never against 2C2P's sandbox or production. Matching 2C2P's settlement reports, and refunding through 2C2P, are not built. |
| Request IDs | `bc92765` | Every API response carries an `X-Request-ID` header, kept from the caller when it is a plain token of 8 to 64 characters and made up otherwise. Each request writes one JSON log line with the ID, method, route template (`/invites/{code}`, never the filled-in path or query), status and time taken (`backend/app/requestlog.py`). An unhandled error answers `{"detail": "server_error", "requestId": ...}` so a person can quote the ID to support, and the stack trace is logged under the same ID. No log shipping or alerting is set up. |
| Death report states | `4954ca5` | A report now moves through `reported`, `under_review` and `verified`, and a verified passing can be `disputed`. Any staff member can start checking a report from the console (`POST /admin/patients/{id}/review-passing`), which tells the circle someone is on it; doing it twice changes nothing. The person reported can still withdraw while it is being checked. Clearing a report staff could not confirm now tells the circle too. After verification, the person or any circle member can say it is wrong (`POST /me/passing-report/dispute`, with an optional note of up to 1000 characters). A viewer who only holds a share, without a place in the circle, gets 403. A dispute opens an urgent `passing_dispute` request for staff, is journalled and audited, and tells the circle by app and email. While disputed, everything gated on `verified` pauses again: after-passing files and last messages close, dated messages wait, case steps cannot be ticked, and the grief card hides. Staff then either confirm it again, which does not repeat the release, the checklist or held therapy, or an admin reverses it as before. There is no separate `rejected` state; a cleared report keeps its reason in the journal. No migration, since `passing_status` is already a 20-character string. |
| Revoking an invitation | `0baeb89` | The owner can cancel an invitation nobody has used yet, from the member list in the app (`DELETE /me/family/{id}/invite`). The row is kept with `revoked_at` set, for the journal and audit, rather than deleted. The code stops working for the preview, sign-up and joining. The invitation leaves the member list, a new code cannot be issued for it, and its role can no longer be changed. A cancelled coordinator invitation stops counting as the coordinator. Cancelling twice is harmless, only the owner can do it, and someone who already joined gets 409, since removing a member is a separate decision. Migration `d07e8f9a0b1c`, checked upgrade, downgrade and upgrade on an empty Postgres database. |
| Payment states and refunds | `10745a8` | A payment can now also be `refunded`, `expired` or `disputed`. An admin records what they did in 2C2P's console from the dashboard (`POST /admin/payments/{ref}/status`, with a reason of at least 10 characters, audited as `payment_<status>`). The allowed moves are a table in `app/services.py` (`PAYMENT_MOVES`). A double payment or a chargeback that was lost becomes refunded. A payment pending past 2 days becomes expired, and earlier is refused with `still_checking`. A paid payment becomes disputed and goes back to paid when the dispute is settled. Refunding an order that was paid once is refused, since cancelling an order is not built. If 2C2P later reports an expired payment paid, it is settled as normal, so a late charge is never ignored. Disputed payments show on the dashboard. Nothing calls 2C2P's refund API, and the order record is never changed. Migration `e08f9a0b1c2d` adds `staff_note` and `resolved_at`. |
| Password again for high-impact actions | `b95fadd` | Giving a family member more than the default funeral and tasks access, or making them a coordinator, and downloading the account export now need the password again. `POST /me/reauth` checks the password (rate limited, 5 tries) and returns a 10-minute token. The app sends it as `X-Reauth`, and the server refuses without it with 403 `reauth_required`. The token is tied to the account and its token version, so signing out everywhere voids it. Narrowing someone's access never asks, so locking a person out stays quick. Account deletion already asks for the password in its body. The app shows a password dialog when the server asks and retries the action once. The demo data accepts any password, as at sign-in. Changes to per-file sharing are not gated yet. |
| Weekly circles helped by someone else | `7656ba2` | The spec's north star. Creating, taking on (by claim, or by assigning yourself) and finishing a help request each write a `metric_events` row with the circle id, the request id, whether someone other than the asker did it, and the time. No names, titles, places or text are kept. Plan steps and after-loss checklist items are not counted. Rows from a circle or person on the reserved `example.com` domain, which every demo and test account uses, are marked demo and left out. `GET /admin/metrics/help?weeks=8` gives, per Bangkok week, the circles where someone else took on or finished a request (counted once each), the requests taken on and finished by someone else, new requests, and the median hours from asking to the first claim by someone else. The console dashboard shows it as a table. Counting starts at deploy, since claim times were never stored before. Migration `f19a0b1c2d3e`. |
| Password again for sharing a file | this commit | Changing who can open a file now asks for the password again (`X-Reauth`, 403 `reauth_required`) when it lets a family member open it who could not before. That includes switching to people the owner chooses, adding someone, going from chosen people to the circle, and releasing a kept file now when someone is already in its audience. Narrowing, renaming the category or editing the note never asks. Changing the audience of a file kept until after the passing doesn't ask until it is released. A refused change is not saved. The demo data follows the same rule. |

Still open from the spec: matching 2C2P settlement reports, refunds through 2C2P, and analytics. All wait on `open-decisions.md`.
