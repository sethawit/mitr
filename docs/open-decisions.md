# Open decisions

Decisions the code cannot make, from `MITR_PRODUCTION_IMPROVEMENT_SPEC.md` section 15 and the audit in `implementation-audit.md`. Until each is answered, the feature it gates stays off or read-only in production.

| Decision | Gates | Today |
|---|---|---|
| Does the product move from "plan ahead with care" to "show up for each other" (the spec's section 0)? | Turning `CIRCLE_NAV` on by default | Asked to follow the spec, so the new welcome and tabs are built, behind `CIRCLE_NAV` (off). The copy needs a native Thai review before it ships. |
| Who may invite or remove members, and who takes over a circle when its owner is incapacitated? | Role transfer, coordinator powers | The owner and the coordinator manage; there is no transfer. |
| What proves a death, who decides, and how is a mistaken or malicious report disputed or reversed? | Release of held messages, vault items, therapy | Staff verify by hand in the console. Before verification, the person reported can withdraw the report themself. After verification the person or anyone in their circle can dispute it, which pauses everything that waited for it until staff confirm it again or an admin reverses it with a reason; messages and documents lock again, but what was already read stays read. A report staff cannot confirm is cleared, with the reason kept in the journal, rather than stored as a separate rejected state. What evidence a verification needs is still undecided. |
| Is there a staffed support team, during what hours? | Support contact rows, "talk to a person" | `TEAM_PHONE` and `TEAM_LINE` are empty, so the rows are hidden. |
| Which sign-in and recovery methods replace or add to email codes (phone OTP, passkeys)? | Auth hardening | Email and password with email codes. The security question in older docs was never built. |
| Which SMTP provider sends the outbox, from which domain? | Verification, reset, notices by email | Built for any SMTP server (`SMTP_HOST`). Production refuses to start without one. The provider and the domain's SPF, DKIM and DMARC are still to choose. |
| Which document types may be stored, where the data resides, for how long, and who may access it during support incidents? | Retention, object storage, wider allow-list | PDF, JPEG, PNG and HEIC only, recognised from the bytes, up to `MAX_UPLOAD_MB` each and `MAX_STORAGE_MB` per person, encrypted, on local disk or in an S3-compatible bucket (`STORAGE_BACKEND=s3`, Tigris on Fly). Word files are refused until someone decides they are needed. |
| Which malware-scanning service? | Upload completion | ClamAV, run as its own Fly app. Every upload is scanned before it is stored, and refused when the scanner is down. |
| Are funeral shops and therapists contracted and verified, and who owns quotes, fulfilment, refunds and support? | Real checkout, "confirmed" wording | Partners are marked verified when staff create their login. |
| When are 2C2P production keys, webhooks and reconciliation ready? | `PAYMENTS_ENABLED=true` | Off. The server now refuses production with sandbox or missing keys. The hourly job re-asks 2C2P about pending payments and flags double payments for staff; it has only run against a stand-in. Staff record refunds, expiries and chargebacks they handled in 2C2P's console (`POST /admin/payments/{ref}/status`); Mitr does not call 2C2P's refund API. Settlement-report matching, refund API calls and cancelling a paid order wait on 2C2P access and a refund policy. |
| What applies to minors, guardians and legal representatives? | Circle membership for those cases | Not modelled. |
| PDPA and legal review, including the OIC rules for the hidden insurance screens. | Public launch, insurance features | Not done. |
| Who owns staging, backups, incident response and the production rollback? | Release gate | Fly.io configuration and `docs/deploy.md` are written. Sentry reports errors once a DSN is set. Nothing is deployed, and nobody owns the pager. |

## Decided while building

| Decision | Why |
|---|---|
| Invitation codes stay readable rather than hashed. | The owner reopens a pending invitation to share the code again, so the server has to be able to show it. A leaked code expires after 14 days, and the owner can replace it at any time (`POST /me/family/{id}/code`) or cancel it (`DELETE /me/family/{id}/invite`). The preview shows only the owner's name and the relation. |
| A help request names how many people it needs. | Most requests need one person, and that path is unchanged. A meal rota or a house move is one request with several places, not several copies, so the owner edits one thing and every helper hears of a change. Whether a rota should become separate dated requests waits for real use. |
| A situation is a per-device preference, not a role. | The spec says one person may need support and also help someone else. The situation picks Home's suggestions only. Access is still decided per circle and per category on the server. |
