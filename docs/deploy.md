# Deploying to Fly.io

Mitr runs as three Fly apps in Singapore (`sin`):

| App | Config | What it runs |
|---|---|---|
| `mitr-api` | `backend/fly.toml` | The API (`app` process) and the background jobs (`worker` process). |
| `mitr-clamav` | `deploy/clamav/fly.toml` | ClamAV, reachable only on the private network as `mitr-clamav.internal:3310`. |
| `mitr-console` | `web/fly.toml` | The team console, the partner portal and the public memorial pages. |

The app names are placeholders. If you change one, change it in its `fly.toml`, in `CLAMAV_HOST`, and in the URLs below.

## First deploy

Run these once, in order.

```sh
fly auth login

# 1. ClamAV. It needs about two minutes to load signatures after each start.
cd deploy/clamav
fly apps create mitr-clamav
fly deploy --ha=false

# 2. The API, its database and its bucket.
cd ../../backend
fly apps create mitr-api
fly postgres create --name mitr-db --region sin
fly postgres attach mitr-db --app mitr-api          # sets DATABASE_URL
fly storage create --app mitr-api --name mitr-files # sets BUCKET_NAME, AWS_* and AWS_ENDPOINT_URL_S3
fly secrets set --app mitr-api \
  JWT_SECRET="$(python3 -c 'import secrets; print(secrets.token_urlsafe(48))')" \
  FILE_KEY="$(uv run python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')" \
  PUBLIC_BASE_URL=https://mitr-api.fly.dev \
  CORS_ORIGINS='["https://mitr-console.fly.dev"]' \
  SMTP_HOST=smtp.example.com SMTP_USER=... SMTP_PASSWORD=... \
  SMTP_FROM='Mitr <no-reply@your-domain>'
fly deploy                                          # runs migrations first
uv run python -m app.cli create-admin you@your-domain "Your name"  # with DATABASE_URL pointing at the Fly DB (fly proxy 5432 -a mitr-db)

# 3. The console.
cd ../web
fly apps create mitr-console
fly deploy --build-arg VITE_API_BASE_URL=https://mitr-api.fly.dev
```

Keep `FILE_KEY` somewhere safe outside Fly as well. Every stored file and vault reference is encrypted with it, so losing it loses them.

## Secrets and settings

The API refuses to start in production when a required value is missing or still a development default. `backend/app/config.py` holds the checks.

| Name | Required | Where it comes from |
|---|---|---|
| `ENVIRONMENT` | yes | `production`, set in `fly.toml`. |
| `DATABASE_URL` | yes | `fly postgres attach`. A `postgres://` URL is read as `postgresql+psycopg://`. |
| `JWT_SECRET` | yes | A random string of 32 or more characters. |
| `FILE_KEY` | yes | A Fernet key. |
| `PUBLIC_BASE_URL` | yes | The API's https URL. 2C2P posts payment results here. |
| `CORS_ORIGINS` | yes | JSON list of the console's https URLs. |
| `STORAGE_BACKEND` | yes | `s3`, set in `fly.toml`. |
| `BUCKET_NAME` or `S3_BUCKET` | yes | `fly storage create`. |
| `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_ENDPOINT_URL_S3`, `AWS_REGION` | yes | `fly storage create`. |
| `CLAMAV_HOST` | yes | `mitr-clamav.internal`, set in `fly.toml`. `ALLOW_UNSCANNED_UPLOADS=true` turns the check off, and should not be used with real users. |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM` | yes | Your SMTP provider. Port 465 uses TLS from the start, any other port uses STARTTLS when the server offers it. |
| `SENTRY_DSN` | no | A Sentry project. Errors go only to the logs without it. |
| `ANTHROPIC_API_KEY` | no | Without it, the planning questions come from the built-in list. |
| `PAYMENTS_ENABLED`, `TWOC2P_MERCHANT_ID`, `TWOC2P_SECRET_KEY`, `TWOC2P_BASE_URL`, `TWOC2P_FRONTEND_RETURN_URL` | no | 2C2P. See below. |

The console takes two build arguments. `VITE_API_BASE_URL` is required. `VITE_SENTRY_DSN` is optional.

## Payments

Payments stay off until `PAYMENTS_ENABLED=true`. Before that, check the 2C2P sandbox keys from your machine:

```sh
cd backend
TWOC2P_MERCHANT_ID=... TWOC2P_SECRET_KEY=... uv run python -m app.cli payments-smoke
```

It opens a 1 THB payment, prints the hosted page and runs an inquiry. Nothing is charged unless someone pays on that page. With production keys, set `TWOC2P_BASE_URL` to the production endpoint, register `https://mitr-api.fly.dev/api/v1/payments/2c2p/notify` as the backend return URL in the 2C2P merchant portal, and then set `PAYMENTS_ENABLED=true`. The API refuses to start with payments on and the sandbox URL.

## Background jobs

The `worker` process runs `python -m app.jobs --every 600`. Every ten minutes it releases messages, sends renewal reminders, settles payments, and sends or retries email. Each job is safe to run again, so a restart or a second worker does no harm.

## The mobile app

Build the release with the production values:

```sh
cd flutter
flutter build ipa \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://mitr-api.fly.dev \
  --dart-define=MEMORIAL_BASE_URL=https://mitr-console.fly.dev/memorial/ \
  --dart-define=SENTRY_DSN=... \
  --dart-define=TEAM_PHONE=... \
  --dart-define=TEAM_LINE=...
```

`SENTRY_DSN`, `TEAM_PHONE` and `TEAM_LINE` are optional. Without them, the app leaves the team's phone and LINE rows out.

## Checks after each deploy

```sh
curl https://mitr-api.fly.dev/health                 # {"ok":true}
fly logs --app mitr-api                              # the worker prints one line per run
fly ssh console --app mitr-api -C "uv run --no-sync python -c 'from app import scan; print(scan.is_infected(b\"hello\"))'"  # False
```

Then sign up with a real address in the app and confirm the code arrives.
