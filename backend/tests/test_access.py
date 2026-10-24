"""Nothing is visible without a share; everyone owns their own records."""

import pytest

from app.access import CATEGORIES
from tests.conftest import COMPLETE_ANSWERS, as_, auth, sign_up

API = "/api/v1"

# A read for each shared category, as the app makes it. Documents are shared
# file by file instead; test_documents covers them.
READS = {
    "plan": "/me/plan",
    "vault": "/me/vault",
    "funeral": "/me/funeral-order",
    "therapy": "/me/therapy-plans",
    "tasks": "/me/tasks",
    "legacy": "/me/memorial",
}


def member(client, owner, email, permissions, role="member"):
    m = client.post(
        f"{API}/me/family",
        json={"name": "M", "relation": "x", "role": role, "permissions": permissions},
        headers=auth(owner),
    ).json()
    return m, sign_up(client, email=email, invite=m["code"], answers=[])


@pytest.mark.parametrize("category", sorted(READS))
def test_each_category_needs_its_own_share(client, patient, category):
    _, none = member(client, patient, "none@example.com", [])
    _, one = member(client, patient, "one@example.com", [category])
    stranger = sign_up(client, email="stranger@example.com", answers=[])
    path = READS[category]
    assert client.get(f"{API}{path}", **as_(none, patient)).status_code == 403
    assert client.get(f"{API}{path}", **as_(stranger, patient)).status_code == 403
    assert client.get(f"{API}{path}", **as_(one, patient)).status_code in (200, 404)
    others = [c for c in READS if c != category]
    assert all(
        client.get(f"{API}{READS[c]}", **as_(one, patient)).status_code == 403 for c in others
    )


def test_a_stranger_cannot_even_open_someone(client, patient):
    stranger = sign_up(client, email="stranger@example.com", answers=[])
    assert (
        client.get(f"{API}/me/activity", **as_(stranger, patient)).json()["detail"] == "no_access"
    )


def test_every_account_owns_its_own_plan(client, patient):
    _, fam = member(client, patient, "w@example.com", ["funeral"])
    mine = client.put(f"{API}/me/plan", json={"answers": COMPLETE_ANSWERS}, headers=auth(fam))
    assert mine.status_code == 200
    assert fam["account"]["personId"] != patient["account"]["personId"]
    assert fam["account"]["caringFor"][0]["personId"] == patient["account"]["personId"]


def test_a_share_lets_a_member_read_but_not_write(client, patient):
    _, fam = member(client, patient, "w@example.com", list(CATEGORIES))
    assert client.get(f"{API}/me/plan", **as_(fam, patient)).status_code == 200
    r = client.put(f"{API}/me/plan", json={"answers": COMPLETE_ANSWERS}, **as_(fam, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "owner_or_coordinator_only")


def test_a_former_coordinator_keeps_only_member_shares(client, patient):
    a, coord = member(client, patient, "a@example.com", ["funeral"], role="coordinator")
    assert client.get(f"{API}/me/plan", **as_(coord, patient)).status_code == 200
    member(client, patient, "b@example.com", [], role="coordinator")
    assert client.get(f"{API}/me/plan", **as_(coord, patient)).status_code == 403
    assert client.get(f"{API}/me/funeral-order", **as_(coord, patient)).status_code == 200


def test_an_existing_account_joins_another_circle_with_a_code(client, patient):
    other = sign_up(client, email="ploy@example.com", answers=[], name="Ploy")
    m = client.post(
        f"{API}/me/family",
        json={"name": "Mali", "relation": "friend", "permissions": ["policies"]},
        headers=auth(other),
    ).json()
    r = client.post(f"{API}/me/join", json={"code": m["code"]}, headers=auth(patient))
    assert r.status_code == 200, r.text
    assert [c["name"] for c in r.json()["caringFor"]] == ["Ploy"]
    # The code works once, and nobody joins their own circle.
    assert (
        client.post(f"{API}/me/join", json={"code": m["code"]}, headers=auth(patient)).status_code
        == 400
    )
    mine = client.post(
        f"{API}/me/family", json={"name": "Me", "relation": "self"}, headers=auth(other)
    ).json()
    assert (
        client.post(f"{API}/me/join", json={"code": mine["code"]}, headers=auth(other)).status_code
        == 400
    )
