"""The coordinator acts on the patient's plan; some steps stay the patient's own."""

import pytest

from app.access import CATEGORIES
from app.models import Account, FamilyMember, Person, new_id
from tests.conftest import COMPLETE_ANSWERS, as_, auth, sign_up

API = "/api/v1"
ALL = {"temple": "v_wat", "coffin": "v_coffin_lo", "flower": "v_flower_w", "food": "v_food_th"}
ORDER = {"areaId": "area_bkk", "picks": ALL}
ITEM = {"kind": "bank", "title": "Savings", "release": "after_passing"}
MESSAGE = {"recipients": "Fah", "body": "Love you"}
BOOKING = {
    "therapistId": "th_child",
    "need": {"recipientName": "Fah", "recipientAge": 9, "hospitalId": "hosp_si"},
    "sessions": 4,
    "mode": "after_passing",
}


def join(client, patient, email, role="member", permissions=None):
    body = {"name": email, "relation": "child", "role": role}
    if permissions is not None:
        body["permissions"] = permissions
    m = client.post(f"{API}/me/family", json=body, headers=auth(patient)).json()
    return m, sign_up(client, email=email, invite=m["code"], answers=[])


def own(client, patient, method, path, **kw):
    r = client.request(method, f"{API}{path}", headers=auth(patient), **kw)
    assert r.status_code < 300, r.text
    return r.json() if r.content else None


# Each takes (client, patient, actor) and returns the actor's response; any
# setup the action needs is done by the patient first.
def plan_answers(c, p, a):
    return c.put(f"{API}/me/plan", json={"answers": COMPLETE_ANSWERS}, **as_(a, p))


def plan_item(c, p, a):
    return c.patch(f"{API}/me/plan/items/funeral", json={"done": True}, **as_(a, p))


def funeral_order(c, p, a):
    return c.put(f"{API}/me/funeral-order", json=ORDER, **as_(a, p))


def funeral_confirm(c, p, a):
    own(c, p, "PUT", "/me/funeral-order", json=ORDER)
    return c.post(f"{API}/me/funeral-order/confirm", **as_(a, p))


def therapy_book(c, p, a):
    return c.post(f"{API}/me/therapy-plans", json=BOOKING, **as_(a, p))


def therapy_confirm(c, p, a):
    plan = own(c, p, "POST", "/me/therapy-plans", json=BOOKING)
    return c.post(f"{API}/me/therapy-plans/{plan['id']}/confirm", **as_(a, p))


def vault_add(c, p, a):
    return c.post(f"{API}/me/vault", json=ITEM, **as_(a, p))


def vault_edit(c, p, a):
    v = own(c, p, "POST", "/me/vault", json=ITEM)
    return c.put(f"{API}/me/vault/{v['id']}", json={**ITEM, "title": "Pension"}, **as_(a, p))


def vault_delete(c, p, a):
    v = own(c, p, "POST", "/me/vault", json=ITEM)
    return c.delete(f"{API}/me/vault/{v['id']}", **as_(a, p))


def document_upload(c, p, a):
    return c.post(f"{API}/me/files", files={"file": ("deed.pdf", b"%PDF-1.7 deed")}, **as_(a, p))


def messages_read(c, p, a):
    return c.get(f"{API}/me/messages", **as_(a, p))


def message_write(c, p, a):
    return c.post(f"{API}/me/messages", json=MESSAGE, **as_(a, p))


def message_edit(c, p, a):
    m = own(c, p, "POST", "/me/messages", json=MESSAGE)
    return c.put(f"{API}/me/messages/{m['id']}", json={**MESSAGE, "body": "x"}, **as_(a, p))


def message_delete(c, p, a):
    m = own(c, p, "POST", "/me/messages", json=MESSAGE)
    return c.delete(f"{API}/me/messages/{m['id']}", **as_(a, p))


def living_will_tick(c, p, a):
    return c.patch(f"{API}/me/plan/items/living_will", json={"done": True}, **as_(a, p))


def living_will_answer(c, p, a):
    made = [x for x in COMPLETE_ANSWERS if x["questionId"] != "lw_status"]
    made.append({"questionId": "lw_status", "optionIds": ["made"]})
    return c.put(f"{API}/me/plan", json={"answers": made}, **as_(a, p))


def living_will_opened(c, p, a):
    return c.post(f"{API}/me/living-will/opened", **as_(a, p))


def circle_file(c, p):
    """A file everyone with the documents share can open."""
    f = own(c, p, "POST", "/me/files", files={"file": ("a.pdf", b"%PDF-1.7 a")})
    return own(c, p, "PATCH", f"/me/files/{f['id']}", json={"audience": "circle"})


def file_release(c, p, a):
    f = circle_file(c, p)
    return c.patch(f"{API}/me/files/{f['id']}", json={"release": "now"}, **as_(a, p))


def file_audience(c, p, a):
    f = circle_file(c, p)
    return c.patch(f"{API}/me/files/{f['id']}", json={"audience": "private"}, **as_(a, p))


def vault_release(c, p, a):
    v = own(c, p, "POST", "/me/vault", json=ITEM)
    return c.put(f"{API}/me/vault/{v['id']}", json={**ITEM, "release": "now"}, **as_(a, p))


def vault_add_open(c, p, a):
    return c.post(f"{API}/me/vault", json={**ITEM, "release": "now"}, **as_(a, p))


COORDINATOR_MAY = [
    plan_answers,
    plan_item,
    funeral_order,
    funeral_confirm,
    therapy_book,
    therapy_confirm,
    vault_add,
    vault_edit,
    vault_delete,
    document_upload,
]
PATIENT_ONLY = [
    messages_read,
    message_write,
    message_edit,
    message_delete,
    living_will_tick,
    living_will_answer,
    living_will_opened,
    file_release,
    file_audience,
    vault_release,
    vault_add_open,
]


@pytest.fixture
def circle(client, directory, patient):
    _, coord = join(client, patient, "fah@example.com", role="coordinator")
    _, plain = join(client, patient, "ploy@example.com", permissions=list(CATEGORIES))
    return patient, coord, plain


@pytest.mark.parametrize("act", COORDINATOR_MAY, ids=lambda f: f.__name__)
def test_the_coordinator_acts_for_the_patient(client, circle, act):
    patient, coord, _ = circle
    r = act(client, patient, coord)
    assert r.status_code < 300, r.text


@pytest.mark.parametrize("act", PATIENT_ONLY, ids=lambda f: f.__name__)
def test_some_steps_are_the_patients_alone(client, circle, act):
    patient, coord, _ = circle
    r = act(client, patient, coord)
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")
    r = act(client, patient, patient)
    assert r.status_code < 300, r.text


@pytest.mark.parametrize("act", COORDINATOR_MAY + PATIENT_ONLY, ids=lambda f: f.__name__)
def test_a_member_with_every_share_still_writes_nothing(client, circle, act):
    patient, _, plain = circle
    r = act(client, patient, plain)
    assert r.status_code == 403
    assert r.json()["detail"] in ("owner_or_coordinator_only", "patient_only")


def test_the_coordinator_pays_with_2c2p(client, circle, pgw):
    patient, coord, _ = circle
    client.put(f"{API}/me/funeral-order", json=ORDER, **as_(coord, patient))
    s = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "promptpay"}, **as_(coord, patient)
    ).json()
    pgw.paid.add(s["ref"])
    paid = client.get(f"{API}/me/funeral-order/payments/{s['ref']}", **as_(coord, patient))
    assert paid.json()["paidAt"]
    assert client.get(f"{API}/me/funeral-order", headers=auth(patient)).json()["paidAt"]

    plan = client.post(f"{API}/me/therapy-plans", json=BOOKING, **as_(coord, patient)).json()
    r = client.post(
        f"{API}/me/therapy-plans/{plan['id']}/payments",
        json={"method": "card"},
        **as_(coord, patient),
    )
    assert r.status_code == 200 and r.json()["amount"] == 1500 * 4


def test_payment_waits_for_the_patient_to_join(client, directory, db):
    """Someone planning for a parent who has no account yet may prepare,
    but nothing is paid until the parent joins and so confirms them."""
    coord = sign_up(client, email="fah@example.com", answers=[])
    mom = Person(id=new_id("pt"), name="Mom")
    db.add(mom)
    db.add(
        FamilyMember(
            id=new_id("fm"),
            patient_id=mom.id,
            name="Fah",
            relation="daughter",
            code="PLANFOR1",
            role="coordinator",
            account_id=coord["account"]["id"],
            person_id=coord["account"]["personId"],
        )
    )
    db.commit()

    assert funeral_order(client, mom.id, coord).status_code == 200
    plan = therapy_book(client, mom.id, coord).json()
    for r in (
        client.post(f"{API}/me/funeral-order/confirm", **as_(coord, mom.id)),
        client.post(f"{API}/me/therapy-plans/{plan['id']}/confirm", **as_(coord, mom.id)),
    ):
        assert (r.status_code, r.json()["detail"]) == (403, "patient_not_joined")
    r = client.post(
        f"{API}/me/family", json={"name": "Ton", "relation": "son"}, **as_(coord, mom.id)
    )
    assert (r.status_code, r.json()["detail"]) == (403, "patient_not_joined")

    db.add(
        Account(
            id=new_id("acc"),
            email="mom@example.com",
            name="Mom",
            role="patient",
            patient_id=mom.id,
            password_hash="!",
        )
    )
    db.commit()
    assert client.post(f"{API}/me/funeral-order/confirm", **as_(coord, mom.id)).status_code == 200


def test_the_patient_takes_the_coordinator_role_back(client, circle):
    patient, coord, _ = circle
    assert plan_answers(client, patient, coord).status_code == 200
    fah = next(
        m
        for m in client.get(f"{API}/me/family", headers=auth(patient)).json()
        if m["role"] == "coordinator"
    )
    r = client.patch(f"{API}/me/family/{fah['id']}", json={"role": "member"}, **as_(coord, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")

    r = client.patch(f"{API}/me/family/{fah['id']}", json={"role": "member"}, headers=auth(patient))
    assert r.json()["role"] == "member"
    r = funeral_order(client, patient, coord)
    assert (r.status_code, r.json()["detail"]) == (403, "owner_or_coordinator_only")
    # Back to the shares an invitation gives by default.
    assert client.get(f"{API}/me/funeral-order", **as_(coord, patient)).status_code == 200
    assert client.get(f"{API}/me/plan", **as_(coord, patient)).status_code == 403


def test_the_coordinator_invites_family_with_the_default_shares(client, circle):
    patient, coord, _ = circle
    invite = {"name": "Ton", "relation": "son"}
    r = client.post(f"{API}/me/family", json=invite, **as_(coord, patient))
    assert r.status_code == 200 and r.json()["code"]
    ton = r.json()
    assert (
        client.post(f"{API}/me/family/{ton['id']}/code", **as_(coord, patient)).status_code == 200
    )
    listed = client.get(f"{API}/me/family", **as_(coord, patient)).json()
    assert next(m for m in listed if m["id"] == ton["id"])["code"]
    r = client.delete(f"{API}/me/family/{ton['id']}/invite", **as_(coord, patient))
    assert r.status_code == 204

    for body in ({**invite, "role": "coordinator"}, {**invite, "permissions": ["plan"]}):
        r = client.post(f"{API}/me/family", json=body, **as_(coord, patient))
        assert (r.status_code, r.json()["detail"]) == (403, "patient_only")


def test_only_the_patient_changes_who_sees_what(client, circle):
    patient, coord, plain = circle
    listed = client.get(f"{API}/me/family", headers=auth(patient)).json()
    ploy = next(m for m in listed if m["role"] == "member")
    body = {"permissions": ["funeral"]}
    r = client.patch(f"{API}/me/family/{ploy['id']}", json=body, **as_(coord, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")
    r = client.patch(f"{API}/me/family/{ploy['id']}", json=body, headers=auth(patient))
    assert r.status_code == 200
    # A plain member sees who is in the circle but not their codes.
    seen = client.get(f"{API}/me/family", **as_(plain, patient)).json()
    assert all(m["code"] == "" for m in seen)
    r = client.post(f"{API}/me/family", json={"name": "X", "relation": "x"}, **as_(plain, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "owner_or_coordinator_only")


def test_the_coordinator_drafts_wishes_and_only_the_patient_approves(client, circle):
    patient, coord, plain = circle
    approved = {"funeral": ["A Buddhist ceremony"]}
    own(client, patient, "PUT", "/me/wishes", json=approved)

    r = client.post(f"{API}/me/wishes/draft", json={"messages": []}, **as_(coord, patient))
    assert r.status_code == 200 and r.json()["source"] == "rules"
    draft = {"funeral": ["A Buddhist ceremony", "White flowers"]}
    r = client.put(f"{API}/me/wishes/draft", json=draft, **as_(coord, patient))
    assert r.status_code == 200
    seen = client.get(f"{API}/me/wishes", **as_(plain, patient)).json()
    assert seen["wishes"]["funeral"] == ["A Buddhist ceremony"], "a draft changes nothing yet"
    assert seen["draft"]["funeral"] == ["A Buddhist ceremony", "White flowers"]

    r = client.put(f"{API}/me/wishes", json=draft, **as_(coord, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")
    r = client.put(f"{API}/me/wishes/draft", json=draft, **as_(plain, patient))
    assert (r.status_code, r.json()["detail"]) == (403, "owner_or_coordinator_only")

    done = own(client, patient, "PUT", "/me/wishes", json=seen["draft"])
    assert done["wishes"]["funeral"][-1] == "White flowers" and done["draft"] is None
