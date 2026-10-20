# 01 · People, family circles and shares

Every account owns its own records. Families are circles of people. Someone else's records are visible only through a share (owner → viewer, one category).

**Scope**
- `Person` (today's patient row) for every account; family accounts get their own person.
- `Circle` + `CircleMember` (relationship, role organiser|member); today's invitations join the inviter's circle.
- `Share` (owner, viewer, category); today's member permissions and the coordinator's "sees everything" become shares.
- Requests act on a subject: `?for=<personId>`, default the caller; one access check for every route.
- Owner-only writes act on the caller's own records, so every account can make its own plan.
- Alembic migration from today's data, tested on rows written by the old model.
- App: a subject provider; family accounts look at the person who invited them (until 07).

**Done when** all current journeys pass with the new model and an access test proves nothing is visible without a share.
