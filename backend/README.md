# Mitr API

FastAPI backend for the Mitr app (`../flutter`) and the team console (`../web`). PostgreSQL through SQLAlchemy and Alembic, Argon2 password hashing, JWT sessions, 2C2P payments, and Claude to reword Mitr's replies.

## Run

```bash
cp .env.example .env            # then set JWT_SECRET
docker compose up -d db         # PostgreSQL 17 on :5432
uv sync
uv run alembic upgrade head
uv run python -m app.cli create-admin you@example.com "Your Name"
uv run uvicorn app.main:app --reload    # http://localhost:8000/docs
```

Or everything in Docker: `docker compose up --build` (runs the migrations on start).

Point the app at it with `flutter run --dart-define=API_BASE_URL=http://localhost:8000` (Android emulator: `http://10.0.2.2:8000`), and the console with `VITE_API_BASE_URL=http://localhost:8000`.

## Checks

```bash
uv run pytest                   # 37 tests, SQLite
DATABASE_URL=postgresql+psycopg://mitr:mitr@localhost:5432/mitr_test uv run pytest   # same tests on PostgreSQL
uv run ruff check . && uv run ruff format --check .
```

The tests drop and recreate every table in the database they point at, so give them their own database.

## How it works

- **Accounts.** Patients sign up with email, password and a security question; family members sign up with an invitation code and become family of that patient. Passwords and security answers are Argon2 hashes. Tokens are HS256 JWTs (30 days for the app, 12 hours for staff), with separate audiences so an app token never opens the console.
- **The conversation** (`app/engine/chat.py`). Rules, in Thai and English, pick up the worry (pain, a loved one, the funeral, assets, a will, the house, online accounts, a last message), fill the plan's slots, ask one follow-up at a time and choose the cards. The plan always comes from `app/engine/preparation.py`. When the patient types in their own words and `ANTHROPIC_API_KEY` is set, `app/engine/rewrite.py` asks Claude to reword that turn's replies to answer what they said. Claude cannot change what is offered or asked, and any error or odd answer keeps the rule text.
- **Funeral** (`app/engine/funeral.py`). Shops are sorted nearest the chosen area. With wishes, places of worship of another faith are left out, halal food comes first for a Muslim funeral, and a low budget favours `budget` shops. The package endpoint picks the best fit per kind, preferring shops within 15 km, then the cheapest.
- **Therapists.** Matched by the recipient's age group (child up to 12, teen up to 19, adult, elderly 60+), language and distance from the hospital, with grief specialists first. Sessions booked "after passing" wait until a family member reports the passing, then become active.
- **Payments are off by default** (`PAYMENTS_ENABLED=false`). The patient confirms the funeral order or therapy booking, nothing is charged, and the team gets a request and calls about payment. Confirming locks the order and ticks the plan item; sessions held for the passing start when the family reports it. The app reads `GET /api/v1/config` to know which mode it is in.
- **Payments on** (`PAYMENTS_ENABLED=true`, `app/payments/twoc2p.py`). The server opens a 2C2P Payment Token (card `CC`, PromptPay `PPQR`) and returns 2C2P's hosted page, so the app never handles card numbers. 2C2P's signed notification and the app's "check payment" (a payment inquiry) both settle it once, which confirms the order or booking the same way.
- **Console API** (`/api/v1/admin/...`). Requests with search, status and notes; shops and therapists; chat with shops; a WebSocket that pushes changes; and the directory (areas, hospitals, shops, therapists, reviews). Removing a directory entry hides it, so past orders still show it.
- **Files** are stored under `FILE_DIR` (`app/storage.py`), up to `MAX_UPLOAD_MB`.

Display text that staff enter is stored as `{"th": ..., "en": ...}`. The app gets its `Accept-Language`, falling back to Thai. Mitr's own words live in `app/i18n/{th,en}.json`.

## Before launch

- When turning payments on: get 2C2P sandbox keys and run one card and one PromptPay payment end to end. The paymentToken and paymentInquiry request fields follow 2C2P's v4.3 docs but have not been run against 2C2P yet.
- Set `ENVIRONMENT=production`, a random `JWT_SECRET`, an https `PUBLIC_BASE_URL`, and the real `CORS_ORIGINS`.
- Add rate limiting on sign-in, forgot-password and invitation lookups, for example at the proxy.
- Move files to object storage with encryption at rest, and take database backups.
- The console's live updates work within one API process. For more processes, put Postgres LISTEN/NOTIFY or Redis behind `Hub` in `app/routers/admin.py`.
- Shops cannot reply in the console chat yet; that needs a channel (LINE, SMS or a shop app).
- The console has no sign-in screen yet. `POST /api/v1/admin/auth/signin` returns the token it needs.
