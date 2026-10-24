# Launch plan

The goal is to make the repository public and get Mitr ready for its first real users. The steps run in order. Each step ends in a check. Decisions taken on 24 October 2026:

- **License.** All rights reserved.
- **Hosting.** Fly.io in Singapore (`sin`), with Postgres and Tigris object storage.
- **Email.** Generic SMTP.
- **Crash reporting.** Sentry. It stays off until a DSN is set.

## Code work

| # | Change | Check |
|---|---|---|
| 1 | Repository hygiene: `LICENSE`, a root `README.md`, `SECURITY.md`, an up-to-date `FEATURES.md`, and no mention of the security question that was never built. | No secrets in history; docs match the code. |
| 2 | App copy: the welcome screen tells the three-feature story (My wishes, Funeral, Family). The demo picker offers only the planning stories. | `flutter analyze`, `flutter test`, screenshots in both languages. |
| 3 | Email over SMTP. The outbox stays as the record. The hourly job sends unsent rows and retries failures. Sending each row is idempotent. | Backend tests against a local SMTP stand-in. |
| 4 | Files in S3-compatible object storage (Tigris on Fly), chosen by `STORAGE_BACKEND=s3`. Local disk stays the default. | Backend tests with a fake bucket. |
| 5 | Malware scan through ClamAV (`clamd` INSTREAM) before a file is stored. Production refuses to start without a scanner, unless an operator explicitly turns the check off. | Backend tests with an EICAR stand-in. |
| 6 | Sentry in the backend, the Flutter app and the web console. Each is gated by its own DSN, and none sends personal data. | Each surface builds and starts with and without a DSN. |
| 7 | Fly.io deployment: `fly.toml`, a release command that runs migrations, the hourly jobs machine, and `docs/deploy.md` with every secret and command. | `fly config validate`, and a Docker build that starts. |
| 8 | 2C2P sandbox smoke script that opens a payment token and runs an inquiry with sandbox keys. | Runs green against the 2C2P sandbox once sandbox keys exist. |

## Operator work (cannot be done in code)

- Create the Fly app, Postgres, the Tigris bucket and the secrets, then run `fly deploy` (`docs/deploy.md`).
- Choose an SMTP provider and verify the sending domain (SPF, DKIM, DMARC).
- Create Sentry projects and paste the DSNs.
- Get 2C2P sandbox keys, run the smoke script, then production keys and webhook.
- Set `TEAM_PHONE` and `TEAM_LINE` when a staffed team exists.
- PDPA and legal review, a death-verification evidence policy, partner contracts with funeral shops and therapists, and a native Thai copy review.
- Make the GitHub repository public.
