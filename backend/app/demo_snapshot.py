"""Records the demo data as the app sees it, for the app's offline demo
(`flutter --dart-define=DEMO=true`). Run against a database that holds only
`python -m app.demo`:

    uv run python -m app.demo_snapshot ../flutter/assets/demo/snapshot.json

Every GET a screen makes is recorded per demo person, per language and per
person they look at in the Family view."""

import json
import sys
from typing import Any
from urllib.parse import urlencode

from fastapi.testclient import TestClient

from .demo import PASSWORD
from .engine import after_loss, claims
from .library import ARTICLES
from .main import app
from .routers.assistant import ADVICE, SAY

API = "/api/v1"
LANGS = ("th", "en")
PEOPLE = [
    "alex@example.com",
    "ploy@example.com",
    "prasert@example.com",
    "mali@example.com",
    "fah@example.com",
    "namsai@example.com",
]

# Reads a person makes about themselves or, with `for`, someone who shares with them.
SUBJECT_PATHS = [
    "/me/plan",
    "/me/tasks",
    "/me/activity",
    "/me/files",
    "/me/vault",
    "/me/messages",
    "/me/wishes",
    "/me/memorial",
    "/me/brief",
    "/me/therapy-plans",
    "/me/funeral-order",
    "/me/family",
    "/me/family-view",
    "/me/policies",
    "/me/claims",
    "/me/legacy/messages",
]
# Reads that are always the caller's own.
OWN_PATHS = [
    "/me",
    "/me/export",
    "/me/summary",
    "/me/analysis",
    "/me/family/protection",
    "/me/inquiries",
    "/me/notifications",
    "/me/consents",
    "/me/living-will",
    "/me/passing-report",
]
PUBLIC_PATHS = ["/config", "/insurers", "/products", "/funeral/areas", "/hospitals"]
AGES = (9, 16, 40, 70)


def key(path: str, query: dict[str, Any] | None = None) -> str:
    q = {k: v for k, v in (query or {}).items() if k != "for"}
    return f"GET {API}{path}" + (f"?{urlencode(sorted(q.items()))}" if q else "")


def main(out: str) -> None:
    c = TestClient(app)
    snap: dict[str, Any] = {"people": {}, "responses": {}}

    def get(path: str, headers: dict, query: dict | None = None) -> dict[str, Any]:
        r = c.get(f"{API}{path}", headers=headers, params=query or {})
        return {"status": r.status_code, "body": r.json() if r.content else None}

    shared: dict[str, Any] = {}
    for lang in LANGS:
        h = {"Accept-Language": lang}
        rows = shared.setdefault(lang, {})
        for p in PUBLIC_PATHS:
            rows[key(p)] = get(p, h)
        for area in rows[key("/funeral/areas")]["body"]:
            q = {"area": area["id"]}
            rows[key("/funeral/vendors", q)] = get("/funeral/vendors", h, q)
        for hosp in rows[key("/hospitals")]["body"]:
            for age in AGES:
                for language in LANGS:
                    for grief in ("true", "false"):
                        q = {
                            "hospital": hosp["id"],
                            "age": age,
                            "maxKm": 20,
                            "language": language,
                            "grief": grief,
                        }
                        res = get("/therapists", h, q)
                        rows[key("/therapists", q)] = res
                        for t in res["body"] or []:
                            rows.setdefault(
                                key(f"/therapists/{t['id']}"), get(f"/therapists/{t['id']}", h)
                            )
        rows["POST /api/v1/chat/next#start"] = {
            "status": 200,
            "body": c.post(
                f"{API}/chat/next",
                headers=h,
                json={
                    "state": {"messages": [], "slots": [], "done": False},
                    "input": {"event": "start"},
                },
            ).json(),
        }
    snap["responses"]["_"] = shared

    for email in PEOPLE:
        tok = c.post(f"{API}/auth/signin", json={"email": email, "password": PASSWORD}).json()[
            "token"
        ]
        me = c.get(f"{API}/me", headers={"Authorization": f"Bearer {tok}"}).json()
        snap["people"][email] = {"name": me["name"], "account": me}
        per: dict[str, Any] = {}
        for lang in LANGS:
            h = {"Authorization": f"Bearer {tok}", "Accept-Language": lang}
            mine = per.setdefault(lang, {}).setdefault("-", {})
            for p in OWN_PATHS + SUBJECT_PATHS:
                mine[key(p)] = get(p, h)
            memorial = mine[key("/me/memorial")]["body"] or {}
            if memorial.get("published") and memorial.get("slug"):
                shared[lang][key(f"/memorials/{memorial['slug']}")] = get(
                    f"/memorials/{memorial['slug']}", h
                )
            for cared in me["caringFor"]:
                rows = per[lang].setdefault(cared["personId"], {})
                for p in SUBJECT_PATHS:
                    rows[key(p)] = get(p, h, {"for": cared["personId"]})
        snap["responses"][email] = per

    # A blank account: what someone who signs up in the demo starts with.
    s = c.post(
        f"{API}/auth/signup",
        json={
            "email": "new-demo@example.com",
            "password": PASSWORD,
            "name": "New",
            "consents": ["terms", "privacy"],
        },
    ).json()
    h0 = {"Authorization": f"Bearer {s['token']}"}
    snap["blank"] = {"account": s["account"], "responses": {}}
    for lang in LANGS:
        h = {**h0, "Accept-Language": lang}
        snap["blank"]["responses"][lang] = {key(p): get(p, h) for p in OWN_PATHS + SUBJECT_PATHS}

    # One scripted run of the planning conversation, and the plan it builds.
    snap["chat"] = {}
    for lang in LANGS:
        h = {**h0, "Accept-Language": lang}
        state = c.post(
            f"{API}/chat/next",
            headers=h,
            json={
                "state": {"messages": [], "slots": [], "done": False},
                "input": {"event": "start"},
            },
        ).json()
        turns = [state]
        for _ in range(16):
            q = next(
                (m["question"] for m in reversed(state["messages"]) if m.get("question")), None
            )
            if q is None or state.get("done"):
                break
            ids = [o["id"] for o in q.get("options") or []]
            if q["id"] == "topics":
                pick = [i for i in ("living_will", "funeral", "loved_one") if i in ids] or ids[:1]
            else:
                pick = ids[:1]
            inp = {"answer": {"questionId": q["id"], "optionIds": pick}} if pick else {"text": "-"}
            state = c.post(
                f"{API}/chat/next", headers=h, json={"state": state, "input": inp}
            ).json()
            turns.append(state)
        plan = c.put(f"{API}/me/plan", headers=h, json={"answers": state["slots"]})
        snap["chat"][lang] = {"turns": turns, "plan": plan.json()}

    snap["checklists"] = {
        kind: [
            {"key": s.key, "title": s.title, "detail": s.detail, "dueDays": s.due_days}
            for s in steps
        ]
        for kind, steps in claims.CHECKLISTS.items()
    }
    snap["afterLoss"] = [
        {
            "key": s.key,
            "category": s.category,
            "title": s.title,
            "detail": s.detail,
            "dueDays": s.due_days,
        }
        for s in after_loss.STEPS
    ]
    snap["library"] = ARTICLES
    snap["advice"] = ADVICE.pattern
    snap["say"] = SAY
    with open(out, "w", encoding="utf-8") as f:
        json.dump(snap, f, ensure_ascii=False, separators=(",", ":"))
    print(f"wrote {out}")


if __name__ == "__main__":
    main(sys.argv[1])
