# Mitr: Plan Ahead with Care

Mitr helps a person with a serious illness plan the end of their life, and helps their family afterwards. It is in Thai and English, and is grouped into three features:

- **My wishes.** A conversation that follows what worries the person and ends in a plan, with the official Thai e-Living Will first.
- **Funeral.** Preferences, matched shops nearest first, a cost summary and payment through 2C2P.
- **Family.** Invitations, shared documents and messages released after the passing, therapy for loved ones, and a way for family to tell the Mitr team the person has died.

`FEATURES.md` describes every screen.

## What is in this repository

| Folder | What it is |
|---|---|
| `flutter/` | The mobile app (iOS, Android, web). It runs on built-in demo data unless it is given an API. |
| `backend/` | The API: FastAPI, PostgreSQL, 2C2P, ClamAV, SMTP and S3-compatible storage. |
| `web/` | The Mitr team console, the partner portal for shops and therapists, and the public memorial pages. |
| `deploy/` | Fly.io configuration for the services that are not built from this code. |
| `docs/` | The launch plan, the deploy guide and decisions still open. |

## Run it locally

The app alone, on demo data:

```sh
cd flutter && flutter pub get && flutter run
```

Everything together:

```sh
cd backend && cp .env.example .env && docker compose up -d db && uv sync
uv run alembic upgrade head && uv run python -m app.demo && uv run uvicorn app.main:app --reload
cd ../web && npm install && npm run dev
cd ../flutter && flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

Each folder's README has the details and its checks. `docs/deploy.md` covers production.

## Status

Not launched. `docs/launch-plan.md` lists what is done in code and what still needs an operator, including legal review and partner contracts.

## License

All rights reserved. See `LICENSE`. Security reports go through `SECURITY.md`.
