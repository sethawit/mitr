from app.models import PartnerUser, new_id
from app.security import hash_secret
from tests.conftest import auth, sign_up

API = "/api/v1"
EN = {"Accept-Language": "en"}


def insurer(client, db):
    db.add(
        PartnerUser(
            id=new_id("partner"),
            email="ins@demolife.example",
            name="Demo Life",
            shop_id="ins_demo_life",
            password_hash=hash_secret("insurer-pass"),
        )
    )
    db.commit()
    tok = client.post(
        f"{API}/partner/auth/signin",
        json={"email": "ins@demolife.example", "password": "insurer-pass"},
    ).json()["token"]
    return {"Authorization": f"Bearer {tok}"}


def family(client, patient):
    m = client.post(
        f"{API}/me/family", json={"name": "Fah", "relation": "daughter"}, headers=auth(patient)
    ).json()
    return sign_up(client, email="fah@example.com", invite=m["code"], answers=[], name="Fah")


def test_catalogue_is_illustrative(client):
    products = client.get(f"{API}/products", headers=EN).json()
    assert {p["category"] for p in products} == {"life", "health", "critical_illness", "accident"}
    assert all(p["illustrative"] for p in products)


def test_for_yourself_needs_consent_then_reaches_the_insurer(client, patient, db):
    ins = insurer(client, db)
    body = {"productId": "prd_term20", "kind": "quote"}
    assert client.post(f"{API}/me/inquiries", json=body, headers=auth(patient)).status_code == 422
    r = client.post(f"{API}/me/inquiries", json={**body, "consent": True}, headers=auth(patient))
    assert r.json()["status"] == "sent"
    leads = client.get(f"{API}/partner/insurer/leads", headers=ins).json()
    assert leads[0]["contact"]["email"] == patient["account"]["email"]
    consents = client.get(f"{API}/me/consents", headers=auth(patient)).json()
    assert next(c for c in consents if c["kind"] == "partner_sharing")["granted"]


def test_for_a_loved_one_waits_for_their_consent(client, patient, db):
    ins = insurer(client, db)
    fah = family(client, patient)
    mali = patient["account"]["personId"]
    r = client.post(
        f"{API}/me/inquiries",
        json={"productId": "prd_health_plus", "forPersonId": mali},
        headers=auth(fah),
    )
    inq = r.json()
    assert inq["status"] == "awaiting_consent" and not inq["forSelf"]
    # Nothing reaches the insurer yet; the requester cannot consent for them.
    assert client.get(f"{API}/partner/insurer/leads", headers=ins).json() == []
    assert (
        client.post(
            f"{API}/me/inquiries/{inq['id']}/consent", json={"agree": True}, headers=auth(fah)
        ).status_code
        == 403
    )

    mine = client.get(f"{API}/me/inquiries", headers=auth(patient)).json()
    assert mine[0]["awaitingMyConsent"]
    client.post(
        f"{API}/me/inquiries/{inq['id']}/consent", json={"agree": True}, headers=auth(patient)
    )
    leads = client.get(f"{API}/partner/insurer/leads", headers=ins).json()
    assert leads[0]["contact"]["email"] == patient["account"]["email"], (
        "the insured person's contact, not the requester's"
    )


def test_only_family_can_be_asked_for(client, patient):
    stranger = sign_up(client, email="x@example.com", answers=[], name="X")
    r = client.post(
        f"{API}/me/inquiries",
        json={"productId": "prd_term20", "forPersonId": patient["account"]["personId"]},
        headers=auth(stranger),
    )
    assert r.status_code == 403


def test_issued_policy_lands_in_the_vault_for_review(client, patient, db):
    ins = insurer(client, db)
    inq = client.post(
        f"{API}/me/inquiries",
        json={"productId": "prd_term20", "consent": True},
        headers=auth(patient),
    ).json()
    client.patch(
        f"{API}/partner/insurer/leads/{inq['id']}", json={"status": "contacted"}, headers=ins
    )
    assert client.get(f"{API}/me/inquiries", headers=auth(patient)).json()[0]["continueUrl"]
    client.patch(
        f"{API}/partner/insurer/leads/{inq['id']}",
        json={"status": "issued", "policyNumber": "DL-1", "coverage": 1_000_000, "premium": 9000},
        headers=ins,
    )
    policies = client.get(f"{API}/me/policies", headers=auth(patient)).json()
    assert [(p["needsReview"], p["coverage"], p["number"]) for p in policies] == [
        (True, 1_000_000, "DL-1")
    ]
    metrics = client.get(f"{API}/partner/insurer/metrics", headers=ins).json()
    assert metrics == {"inquiries": 1, "handoffs": 1, "issued": 1}
    texts = [
        n["text"]
        for n in client.get(f"{API}/me/notifications", headers={**auth(patient), **EN}).json()[
            "items"
        ]
    ]
    assert any("policy issued" in t for t in texts)


def test_non_insurer_partners_cannot_see_leads(client, db):
    db.add(
        PartnerUser(
            id=new_id("partner"),
            email="shop@example.com",
            name="Shop",
            shop_id="v_x",
            password_hash=hash_secret("shop-pass-1"),
        )
    )
    db.commit()
    tok = client.post(
        f"{API}/partner/auth/signin", json={"email": "shop@example.com", "password": "shop-pass-1"}
    ).json()["token"]
    assert (
        client.get(
            f"{API}/partner/insurer/leads", headers={"Authorization": f"Bearer {tok}"}
        ).status_code
        == 403
    )
