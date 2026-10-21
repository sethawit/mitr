# Open decisions

Decisions the code cannot make, from `MITR_PRODUCTION_IMPROVEMENT_SPEC.md` section 15 and the audit in `implementation-audit.md`. Until each is answered, the feature it gates stays off or read-only in production.

| Decision | Gates | Today |
|---|---|---|
| Does the product move from "plan ahead with care" to "show up for each other" (the spec's section 0)? This rewrites onboarding, Home and navigation. | Welcome redesign, three destinations, Circle-first Home | The app is the three-feature palliative scope from commit `9df1671`. |
| Who may invite or remove members, and who takes over a circle when its owner is incapacitated? | Role transfer, coordinator powers | The owner and the coordinator manage; there is no transfer. |
| What proves a death, who decides, and how is a mistaken or malicious report disputed or reversed? | Release of held messages, vault items, therapy | Staff verify by hand in the console. No dispute or reversal. |
| Is there a staffed support team, during what hours? | Support contact rows, "talk to a person" | `TEAM_PHONE` and `TEAM_LINE` are empty, so the rows are hidden. |
| Which sign-in and recovery methods replace or add to email codes (phone OTP, passkeys)? | Auth hardening | Email and password with email codes. The security question in older docs was never built. |
| Which email provider sends the outbox? | Verification, reset, notices by email | Everything stays in the `outbox` table. |
| Which document types may be stored, where the data resides, for how long, and who may access it during support incidents? | Upload allow-list, retention, object storage | Any type up to `MAX_UPLOAD_MB`, encrypted on local disk. |
| Which malware-scanning service? | Upload completion | None. |
| Are funeral shops and therapists contracted and verified, and who owns quotes, fulfilment, refunds and support? | Real checkout, "confirmed" wording | Partners are marked verified when staff create their login. |
| When are 2C2P production keys, webhooks and reconciliation ready? | `PAYMENTS_ENABLED=true` | Off. The server now refuses production with sandbox or missing keys. |
| What applies to minors, guardians and legal representatives? | Circle membership for those cases | Not modelled. |
| PDPA and legal review, including the OIC rules for the hidden insurance screens. | Public launch, insurance features | Not done. |
| Who owns staging, backups, incident response and the production rollback? | Release gate | Not set up. |
