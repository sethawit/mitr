# 03 · Notifications

**Scope**
- `Notification` (person, kind, title, body, link, read_at). Created for: invitations accepted, shares granted, task assigned, policy renewal in 30/7 days, inquiry status change, case updates.
- Renewal reminders computed by a job that is safe to run any number of times (`python -m app.jobs`), also run on read.
- In-app only now; email through the outbox for the important ones.
- App: bell with unread count, list, open the linked screen.
