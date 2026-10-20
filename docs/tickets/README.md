# Mitr 2.0 tickets

Built in order; each ends with the backend tests, the app analyzer and tests, and the console build passing. Plan: "Mitr 2.0 Implementation Plan" (Claude doc). Information that needs an outside service is mocked first and marked so.

| # | Ticket | Phase | Status |
|---|---|---|---|
| 01 | People, family circles and shares | 0 | done |
| 02 | Account security, consent and data rights | 0 | done |
| 03 | Notifications | 0 | done |
| 04 | Individual and Family views, new onboarding | 0/1 | done |
| 05 | Insurance vault and beneficiaries | 1 | done |
| 06 | Individual dashboard | 1 | done |
| 07 | Family dashboard and members | 1 | done |
| 08 | Claims assistance | 1 | done |
| 09 | Operations console upgrades | 1 | done |
| 10 | Insurance marketplace (demo insurer) | 2 | done |
| 11 | Insurer partner dashboard | 2 | done |
| 12 | Family protection analysis | 3 | done |
| 13 | Family support and grief appointments | 3 | done |
| 14 | AI Mitr assistant with cited sources | 4 | done |
| 15 | Demo data, docs and spec for 2.0 | — | done |

## Defaults taken without asking (change any time)

- Anyone signs up as an individual; Family is a view of the same account.
- Email is a mock outbox (stored, readable in the console and by tests) until a provider is chosen.
- The insurer is the fictional "Demo Life Assurance"; no real brand until a signed agreement.
- The chat onboarding becomes "Prepare my future" inside Life Planning.
- Legal review (OIC, PDPA) is needed before real users; not something code can do.
