"""The documents people agree to, and their current versions."""

# Version strings change when the text changes; people re-consent then.
CURRENT = {
    "terms": "2026-10",
    "privacy": "2026-10",
    "marketing": "2026-10",
    "partner_sharing": "2026-10",
}
REQUIRED = {"terms", "privacy"}
