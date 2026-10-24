# Mitr API

FastAPI backend for the Mitr app (`../flutter`), the team console and the partner portal (`../web`). Mitr helps a person with a serious illness plan ahead (wishes, the Living Will, the funeral) and helps their family afterwards. The insurance features from Mitr 2.0 are still served but hidden in the app. PostgreSQL through SQLAlchemy and Alembic, Argon2 password hashing, JWT sessions, 2C2P payments, SMTP email, ClamAV upload scanning, local or S3-compatible file storage, Sentry, and Claude for drafts and cited answers.

## Run

```bash
cp .env.example .env            # then set JWT_SECRET
docker compose up -d db         # PostgreSQL 17 on :5432
uv sync
uv run alembic upgrade head
uv run python -m app.cli create-admin you@example.com "Your Name"
uv run uvicorn app.main:app --reload    # http://localhost:8000/docs
```

To see every screen with data, load the fictional demo set into a local database (refused when `ENVIRONMENT=production`): `uv run python -m app.demo`. It creates Alex's family (policies with beneficiaries and renewals, protection goals, a hospital claim, an insurance request waiting for their father's consent, a policy their spouse shares back), the two end-of-life families from v1 (one still planning, one after a verified passing with a death claim), shops, therapists, the Demo Life Assurance insurer login, and a staff agent. The accounts and their shared password are listed in `app/demo.py`.

Each request logs one JSON line to stderr with its `X-Request-ID`; see `app/requestlog.py`.

Time-based work (renewal reminders, dated last messages, asking 2C2P about payments still pending, sending and retrying email) runs from `uv run python -m app.jobs`, once per call or every N seconds with `--every N`. It is safe to run any number of times.

`uv run python -m app.cli payments-smoke` opens a 1 THB payment with the configured 2C2P keys and runs an inquiry on it, to check sandbox keys before payments go on.

Production settings, Fly.io and every secret are in `../docs/deploy.md`.

Or everything in Docker: `docker compose up --build` (runs the migrations on start).

Point the app at it with `flutter run --dart-define=API_BASE_URL=http://localhost:8000` (Android emulator: `http://10.0.2.2:8000`), and the console with `VITE_API_BASE_URL=http://localhost:8000`.

## Checks

```bash
uv run pytest                   # 205 tests, SQLite
DATABASE_URL=postgresql+psycopg://mitr:mitr@localhost:5432/mitr_test uv run pytest   # same tests on PostgreSQL
uv run ruff check . && uv run ruff format --check .
```

The tests drop and recreate every table in the database they point at, so give them their own database.

## How it works

- **People, circles and shares** (`app/access.py`). Every account owns its own person and records. A family circle belongs to one person; members join with a code at sign-up or later (`POST /me/join`). What a member sees is a set of shares, one per category (`plan`, `documents`, `vault`, `funeral`, `therapy`, `tasks`, `legacy`, `policies`). A request acts on the caller's own records, or on someone else's with `?for=<personId>`, and only through a share. A share lets a member read, never write. The circle's `coordinator` sees everything and may act for the patient; every write to a person's records names its action in one table, `ACTIONS` in `app/access.py`, checked by `may(action)` or `require(viewer, action)`:

  | Who | Actions | Refused with (403) |
  |---|---|---|
  | The patient or their coordinator | plan answers and items, wishes drafts, funeral order, therapy booking, documents, vault entries, withdrawing invitations, tasks, memorial | `owner_or_coordinator_only` |
  | The same, once the patient has an account | paying for or confirming the funeral order or therapy, inviting family | `patient_not_joined` |
  | The patient only | approving wishes, marking the Living Will done, messages to loved ones, what family sees now or after the passing (release, audience, member shares), naming or removing the coordinator | `patient_only` |

  An account for the patient is what confirms the coordinator: only the patient names one, so today every coordinator of a joined patient is confirmed. When the patient sets the coordinator back to member, they keep only that member's shares.
- **Accounts.** Email and password, agreement to the terms and privacy policy at sign-up (versioned consent records), and a 6-digit email code to verify the address or reset the password. Every email is written to an outbox table and, when `SMTP_HOST` is set, sent once the transaction commits; the jobs retry failures up to five times (`app/mailer.py`). People can export their data, delete their account, and sign out everywhere. Tokens are HS256 JWTs (30 days for the app, 12 hours for staff) with separate audiences, and carry a version so a reset or sign-out-everywhere ends old sessions.
- **The conversation** (`app/engine/chat.py`). Rules, in Thai and English, pick up the worry (pain, a loved one, the funeral, assets, a will, the house, online accounts, a last message), fill the plan's slots, ask one follow-up at a time and choose the cards. The plan always comes from `app/engine/preparation.py`. When the patient types in their own words and `ANTHROPIC_API_KEY` is set, `app/engine/rewrite.py` asks Claude to reword that turn's replies to answer what they said. Claude cannot change what is offered or asked, and any error or odd answer keeps the rule text.
- **Funeral** (`app/engine/funeral.py`). Shops are sorted nearest the chosen area. With wishes, places of worship of another faith are left out, halal food comes first for a Muslim funeral, and a low budget favours `budget` shops. The package endpoint picks the best fit per kind, preferring shops within 15 km, then the cheapest.
- **Therapists.** Matched by the recipient's age group (child up to 12, teen up to 19, adult, elderly 60+), language and distance from the hospital, with grief specialists first. Sessions booked "after passing" wait until a family member reports the passing, then become active.
- **Payments are off by default** (`PAYMENTS_ENABLED=false`). The patient confirms the funeral order or therapy booking, nothing is charged, and the team gets a request and calls about payment. Confirming locks the order and ticks the plan item; sessions held for the passing start when the family reports it. The app reads `GET /api/v1/config` to know which mode it is in.
- **Payments on** (`PAYMENTS_ENABLED=true`, `app/payments/twoc2p.py`). The server opens a 2C2P Payment Token (card `CC`, PromptPay `PPQR`) and returns 2C2P's hosted page, so the app never handles card numbers. 2C2P's signed notification and the app's "check payment" (a payment inquiry) both settle it once, which confirms the order or booking the same way.
- **Console API** (`/api/v1/admin/...`). Requests with search, status and notes; shops and therapists; chat with shops; a WebSocket that pushes changes; and the directory (areas, hospitals, shops, therapists, reviews). Removing a directory entry hides it, so past orders still show it.
- **Files** are encrypted at rest (Fernet, `app/crypto.py`; set `FILE_KEY` in production) and stored under `FILE_DIR`, up to `MAX_UPLOAD_MB`.

### The eight v1 features

| Feature | What the API does | Code |
| --- | --- | --- |
| Family Command Center | One coordinator per family; the patient grants each member categories (`plan`, `documents`, `vault`, `funeral`, `therapy`, `tasks`, `legacy`). Shared tasks with an owner and a due date; members tick off and take on work, the patient or coordinator also edits. An activity feed. | `access.py`, `routers/family.py`, `routers/care.py` |
| One-Tap Assistance | A passing notice (optionally urgent) is only a report. Staff verify it in the console, which starts held therapy, adds the after-loss checklist and releases last messages. Staff then tick case steps: transport, venue, services, paperwork, closed. | `services.verify_passing`, `routers/admin.py` |
| LifeVault | Documents with a category and a release rule (`now` or `after_passing`), downloads audited; an inventory of policies, accounts and assets with encrypted reference numbers and instructions. | `routers/vault.py` |
| Partner Network | Shops and therapists sign in at `/api/v1/partner`, see only the jobs that picked them (first name and relevant wishes), accept or decline with a note, keep their profile and price list, and chat with the team. Creating a login marks the partner verified. | `routers/partner.py` |
| After-Loss Assistant | A Thai checklist of 12 steps (death registration, Social Security, insurance, banks, estate, property, online accounts, utilities, support) with due dates, assigned to the coordinator, shown in the reader's language. | `engine/after_loss.py` |
| AI Care Coordinator | Wishes drafted from the conversation (Claude) or the plan answers (rules), approved by the patient; a "what to do next" brief limited to what the reader may see; a case summary for staff. All drafts, all with rule fallbacks. | `engine/coordinator.py`, `ai.py` |
| Mitr for Business | Organisations with a hashed API key and a join code. `X-Api-Key` routes under `/api/v1/business/v1` issue personal enrolment codes and report aggregate counts only. People join with the code at sign-up. | `routers/business.py` |
| Legacy & Remembrance | Last messages go to chosen family members after verification (or on a later date); a private memorial page the patient or coordinator may publish only after verification; shared memories; a grief-support request. | `routers/legacy.py` |

### Mitr 2.0

| Feature | What the API does | Code |
| --- | --- | --- |
| Notifications | In-app notices stored as a kind and parameters, so each reads in the opener's language; the most important also go by email. Joins, shares, tasks, passing reports and verification, case steps, released messages, renewals, claims, insurer updates, appointments. | `notify.py`, `routers/notifications.py`, `jobs.py` |
| Insurance vault | Policies (insurer, product, type, encrypted number, cover, premium and frequency, renewal, claim instructions, linked documents) with beneficiaries and shares that must not pass 100%. Naming a beneficiary never grants access. Seen by family only through the `policies` share. | `routers/policies.py`, `insurers.py` |
| Individual dashboard | Policy count, life cover, beneficiaries recorded, Living Will status, renewals in 60 days, and rule-based next steps. | `routers/summary.py` |
| Family view | For everyone who shares with me: their cover, or "none recorded" (never "uninsured"), or "not shared". Members see what each person shares back. | `routers/family.py` |
| Claims | A claim per policy, started by the owner or someone with the `policies` share. The kind's checklist (death, illness, accident, hospital) becomes family tasks. The family records the status; Mitr never submits. Asking for help puts it in the console. | `routers/claims.py`, `engine/claims.py` |
| Marketplace | Demo Life Assurance's catalogue with illustrative premium ranges. A request for yourself needs your consent to share your contact details. A request for a loved one waits until they consent. An issued policy lands in the vault marked for review. | `routers/market.py`, `products.py` |
| Insurer portal | Insurer partners see only consented leads with the contact details agreed, set contacted, applying, issued, declined or withdrawn with a note, and see pilot counts. | `routers/insurer.py` |
| Protection review | The person's own goals (debts, income, education, funeral, medical) next to recorded cover. Gaps are questions for a licensed professional, never recommendations; a referral request goes to the team. | `routers/analysis.py` |
| Support | Therapists confirm the first session (or staff do in the console), and the person is told. Crisis lines 1323 and 1669 are on every support screen. | `routers/partner.py`, `routers/admin.py` |
| Ask Mitr | Answers only from a reviewed article library, with citations. Keyword retrieval works in Thai without spaces. Claude writes the answer when a key is set; an answer without a citation is replaced by a quote from the source. Advice questions are refused, and "talk to a person" creates a request. | `routers/assistant.py`, `library.py` |
| Console | Dashboard counts, request assignment, staff roles (`admin`, `agent`: agents see their own or unassigned work), the audit log, the outbox. | `routers/admin.py` |

Sign-in, password reset, invitation and enrolment lookups are rate-limited per client (`app/ratelimit.py`), and sensitive reads (downloads, vault, staff summaries, verification) go to an audit table.

Display text that staff enter is stored as `{"th": ..., "en": ...}`. The app gets its `Accept-Language`, falling back to Thai. Mitr's own words live in `app/i18n/{th,en}.json`.

## Before launch

- Legal review before real users: the OIC (insurance brokerage and advice rules) for the marketplace, insurer portal, protection review and assistant wording; PDPA for consents, sharing, export and deletion.
- Choose an SMTP provider and set up SPF, DKIM and DMARC for the sending domain.
- Replace the mock insurer directory, catalogue and continue link with real partners, and review the article library with them.

- When turning payments on: get 2C2P sandbox keys and run one card and one PromptPay payment end to end. The paymentToken and paymentInquiry request fields follow 2C2P's v4.3 docs but have not been run against 2C2P yet.
- Set `ENVIRONMENT=production`, a random `JWT_SECRET`, an https `PUBLIC_BASE_URL`, and the real `CORS_ORIGINS`.
- Rate limits are in-process; repeat them at the proxy when running more than one API process.
- Take database backups (Fly Postgres snapshots, plus an off-site copy).
- The console's live updates work within one API process. For more processes, put Postgres LISTEN/NOTIFY or Redis behind `Hub` in `app/routers/admin.py`.
- Shops cannot reply in the console chat yet; that needs a channel (LINE, SMS or a shop app).
