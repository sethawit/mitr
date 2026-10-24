# Security

Mitr holds people's end-of-life wishes, family details, documents and payment references. Please report anything that could expose them.

## Reporting a problem

Use GitHub's private vulnerability reporting ("Report a vulnerability" on the Security tab). Please do not open a public issue for a security problem.

Include what you found, how to reproduce it, and what an attacker could reach. You will get a reply within five working days.

Please test only against your own local copy (see the README). Do not test against the production service or anyone else's account.

## What is in place

- Passwords are hashed with Argon2. Sessions are signed tokens that end on a password reset or "sign out everywhere".
- Uploaded files are recognised from their bytes, scanned with ClamAV, and encrypted with Fernet before they are stored.
- Family members see only what the person chose to share, and the server enforces it on every request.
- Card numbers never reach Mitr. Payments complete on 2C2P's hosted page.
- Error reports to Sentry leave out request bodies, headers, query strings, users and breadcrumbs.
- In production the API refuses to start with development secrets, http URLs, or without malware scanning and email.
