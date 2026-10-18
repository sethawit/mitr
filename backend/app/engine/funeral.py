"""Which shops fit the patient's funeral wishes, in what order, and the
cheapest fitting package. Works on vendor JSON that already has `distanceKm`."""

from typing import Any

KINDS = ("temple", "coffin", "flower", "food")
NEAR_KM = 15.0
_FAITHS = {"buddhist", "christian", "muslim"}

Vendor = dict[str, Any]


def fits(v: Vendor, p: dict[str, Any]) -> bool:
    """Places of worship of another faith are left out."""
    religion = p.get("religion", "buddhist")
    return v["kind"] != "temple" or religion not in _FAITHS or religion in v["tags"]


def score(v: Vendor, p: dict[str, Any]) -> int:
    wanted = {
        "temple": set(),
        "coffin": {p.get("coffin", "simple")},
        "flower": {p.get("flowers", "white")},
        "food": {p.get("food", "thai")},
    }[v["kind"]]
    tags = set(v["tags"])
    s = len(tags & wanted) * 2
    budget = p.get("budget", "standard")
    if budget == "low" and "budget" in tags:
        s += 1
    if budget == "premium" and "premium" in tags:
        s += 1
    # Halal food is not optional for a Muslim funeral.
    if p.get("religion") == "muslim" and v["kind"] == "food":
        s += 3 if "halal" in tags else -3
    return s


def rank(vendors: list[Vendor], p: dict[str, Any]) -> list[Vendor]:
    """Best fit first; within a fit the cheapest on a low budget, else the nearest."""
    low = p.get("budget") == "low"
    return sorted(
        (v for v in vendors if fits(v, p)),
        key=lambda v: (-score(v, p), v["price"] if low else 0, v.get("distanceKm") or 0),
    )


def package(vendors: list[Vendor], p: dict[str, Any]) -> dict[str, str]:
    """Per kind: the best fit, preferring near shops, then the cheapest."""
    ranked = rank(vendors, p)
    picks: dict[str, str] = {}
    for kind in KINDS:
        of_kind = [v for v in ranked if v["kind"] == kind]
        if not of_kind:
            continue
        best = max(score(v, p) for v in of_kind)
        fitting = [v for v in of_kind if score(v, p) == best]
        fitting.sort(key=lambda v: ((v.get("distanceKm") or 0) > NEAR_KM, v["price"]))
        picks[kind] = fitting[0]["id"]
    return picks
