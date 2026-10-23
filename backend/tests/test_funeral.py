import jwt
import pytest

from app.models import FuneralOrder, Plan, ServiceRequest
from tests.conftest import auth

API = "/api/v1"
ALL = {"temple": "v_wat", "coffin": "v_coffin_lo", "flower": "v_flower_w", "food": "v_food_th"}


def vendors(client, **prefs):
    r = client.get(f"{API}/funeral/vendors", params={"area": "area_bkk", **prefs})
    assert r.status_code == 200, r.text
    return r.json()


def test_vendors_nearest_first_in_the_callers_language(client, directory):
    vs = vendors(client)
    assert [v["distanceKm"] for v in vs] == sorted(v["distanceKm"] for v in vs)
    en = client.get(
        f"{API}/funeral/vendors", params={"area": "area_bkk"}, headers={"Accept-Language": "en"}
    )
    assert en.json()[0]["name"].startswith("Shop ")
    assert vs[0]["name"].startswith("ร้าน ")


def test_muslim_funeral_leaves_out_other_faiths_and_puts_halal_first(client, directory):
    vs = vendors(client, religion="muslim")
    temples = [v["id"] for v in vs if v["kind"] == "temple"]
    assert temples == ["v_mosque"]
    food = [v["id"] for v in vs if v["kind"] == "food"]
    assert food[0] == "v_food_halal", "halal beats a nearer Thai kitchen"


def test_low_budget_package_picks_the_cheapest_fitting_shops(client, directory):
    prefs = {
        "religion": "buddhist",
        "budget": "low",
        "coffin": "simple",
        "flowers": "white",
        "food": "thai",
    }
    r = client.post(f"{API}/funeral/package", json={"areaId": "area_bkk", "preferences": prefs})
    assert r.json() == ALL


def save(client, patient, picks=ALL):
    return client.put(
        f"{API}/me/funeral-order",
        json={"areaId": "area_bkk", "picks": picks, "preferences": {"religion": "buddhist"}},
        headers=auth(patient),
    )


def test_order_rejects_a_shop_of_the_wrong_kind(client, directory, patient):
    assert save(client, patient, {**ALL, "temple": "v_coffin_lo"}).status_code == 422


def test_pay_then_order_is_locked_ticked_and_sent_to_the_team(client, directory, patient, pgw, db):
    assert save(client, patient).status_code == 200
    s = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "promptpay"}, headers=auth(patient)
    ).json()
    assert s["amount"] == 20000 + 9000 + 5000 + 12000
    assert s["webPaymentUrl"].startswith("https://sandbox-pgw.2c2p.com/")
    assert pgw.tokens[0]["method"] == "promptpay"

    before = client.get(f"{API}/me/funeral-order/payments/{s['ref']}", headers=auth(patient)).json()
    assert before["paidAt"] is None

    pgw.paid.add(s["ref"])
    after = client.get(f"{API}/me/funeral-order/payments/{s['ref']}", headers=auth(patient)).json()
    assert after["paidAt"] and after["paymentMethod"] == "promptpay"
    pid = patient["account"]["patientId"]
    assert "funeral" in db.get(Plan, pid).done
    assert [r.kind for r in db.query(ServiceRequest).filter_by(patient_id=pid)] == ["funeral_order"]

    assert save(client, patient).status_code == 403, "a paid order is locked"
    client.get(f"{API}/me/funeral-order/payments/{s['ref']}", headers=auth(patient))
    assert db.query(ServiceRequest).filter_by(patient_id=pid).count() == 1, "settles once"


def test_with_payments_off_confirming_locks_ticks_and_tells_the_team(
    client, directory, patient, db
):
    assert client.get(f"{API}/config").json() == {"paymentsEnabled": False}
    save(client, patient)
    pay = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    )
    assert (pay.status_code, pay.json()["detail"]) == (409, "payments_disabled")

    o = client.post(f"{API}/me/funeral-order/confirm", headers=auth(patient)).json()
    assert o["confirmedAt"] and o["paidAt"] is None
    pid = patient["account"]["patientId"]
    assert "funeral" in db.get(Plan, pid).done
    assert [r.kind for r in db.query(ServiceRequest).filter_by(patient_id=pid)] == ["funeral_order"]
    assert save(client, patient).status_code == 403, "a confirmed order is locked"
    again = client.post(f"{API}/me/funeral-order/confirm", headers=auth(patient))
    assert again.json()["detail"] == "order_not_ready"


def test_confirm_is_refused_while_payments_are_on(client, directory, patient, pgw):
    save(client, patient)
    r = client.post(f"{API}/me/funeral-order/confirm", headers=auth(patient))
    assert (r.status_code, r.json()["detail"]) == (409, "payment_required")


def test_incomplete_order_cannot_be_paid(client, directory, patient, pgw):
    save(client, patient, {"temple": "v_wat"})
    r = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    )
    assert r.json()["detail"] == "order_not_ready"


def test_2c2p_notification_settles_and_checks_the_signature(client, directory, patient, pgw, db):
    save(client, patient)
    s = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    ).json()

    forged = jwt.encode(
        {"invoiceNo": s["ref"], "respCode": "0000"},
        "wrong-key-also-long-enough-for-hs256-x",
        algorithm="HS256",
    )
    assert client.post(f"{API}/payments/2c2p/notify", json={"payload": forged}).status_code == 400

    signed = jwt.encode(
        {"invoiceNo": s["ref"], "respCode": "0000"},
        "test-2c2p-secret-long-enough-for-hs256",
        algorithm="HS256",
    )
    assert client.post(f"{API}/payments/2c2p/notify", json={"payload": signed}).status_code == 200
    db.expire_all()
    assert db.get(FuneralOrder, patient["account"]["patientId"]).paid_at is not None


def test_payments_need_2c2p_keys(client, directory, patient, monkeypatch):
    from app.config import get_settings

    monkeypatch.setattr(get_settings(), "payments_enabled", True)
    monkeypatch.setattr(get_settings(), "twoc2p_secret_key", None)
    save(client, patient)
    r = client.post(
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    )
    assert (r.status_code, r.json()["detail"]) == (503, "payments_not_configured")


def _age(db, ref, minutes):
    from datetime import timedelta

    from app.models import Payment, now

    db.get(Payment, ref).created_at = now() - timedelta(minutes=minutes)
    db.commit()


def test_the_job_settles_a_payment_nobody_came_back_to_check(
    client, directory, patient, pgw, db, admin
):
    from app import jobs

    save(client, patient)
    pay = lambda: client.post(  # noqa: E731
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    ).json()["ref"]
    fresh, old = pay(), pay()
    _age(db, old, 20)
    pgw.paid |= {fresh, old}
    assert jobs.run()["payments_settled"] == 1, "a payment under 15 minutes old is left alone"
    order = client.get(f"{API}/me/funeral-order", headers=auth(patient)).json()
    assert order["paidAt"] and order["confirmedAt"]

    _age(db, fresh, 20)
    assert jobs.run()["payments_settled"] == 1
    db.expire_all()
    pid = patient["account"]["patientId"]
    assert db.get(FuneralOrder, pid).payment_ref == old, (
        "the second payment does not replace the first"
    )
    assert db.query(ServiceRequest).filter_by(patient_id=pid).count() == 1
    attention = client.get(f"{API}/admin/payments/attention", headers=admin).json()
    assert [(p["ref"], p["status"]) for p in attention] == [(fresh, "refund_due")]
    assert jobs.run()["payments_settled"] == 0, "nothing is settled twice"


def test_the_job_keeps_going_when_2c2p_does_not_answer_and_hands_old_ones_to_staff(
    client, directory, patient, pgw, db, admin, monkeypatch
):
    from fastapi import HTTPException

    from app import jobs
    from app.payments import twoc2p

    save(client, patient)
    refs = [
        client.post(
            f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
        ).json()["ref"]
        for _ in range(3)
    ]
    down, unpaid, stale = refs
    for ref, minutes in ((down, 30), (unpaid, 30), (stale, 3 * 24 * 60)):
        _age(db, ref, minutes)
    asked = []

    def inquiry(ref, lang):
        asked.append(ref)
        if ref == down:
            raise HTTPException(502, "payment_provider_unreachable")
        return pgw.inquiry(ref, lang)

    monkeypatch.setattr(twoc2p, "inquiry", inquiry)
    done = jobs.run()
    assert (done["payments_settled"], done["payments_unreachable"]) == (0, 1)
    assert sorted(asked) == sorted([down, unpaid]), "too old to keep asking"
    attention = client.get(f"{API}/admin/payments/attention", headers=admin).json()
    assert [(p["ref"], p["status"]) for p in attention] == [(stale, "pending")]


def test_with_payments_off_the_job_asks_2c2p_nothing(client, directory, patient, db, monkeypatch):
    from app import jobs
    from app.models import Payment
    from app.payments import twoc2p

    pid = patient["account"]["patientId"]
    db.add(Payment(ref="PAYOLD", patient_id=pid, purpose="funeral", method="card", amount=1))
    db.commit()
    _age(db, "PAYOLD", 30)
    monkeypatch.setattr(twoc2p, "inquiry", lambda *_: pytest.fail("asked 2C2P"))
    assert jobs.run()["payments_settled"] == 0


def test_staff_record_refunds_expiries_and_chargebacks(client, directory, patient, pgw, db, admin):
    from app.models import AuditEvent, FuneralOrder
    from tests.test_console import agent

    save(client, patient)
    pay = lambda: client.post(  # noqa: E731
        f"{API}/me/funeral-order/payments", json={"method": "card"}, headers=auth(patient)
    ).json()["ref"]
    first, twice, unpaid, fresh = pay(), pay(), pay(), pay()
    pgw.paid |= {first, twice}
    for ref in (first, twice):
        client.get(f"{API}/me/funeral-order/payments/{ref}", headers=auth(patient))

    def mark(ref, status, who=admin, note="Checked in the 2C2P console today"):
        return client.post(
            f"{API}/admin/payments/{ref}/status", json={"status": status, "note": note}, headers=who
        )

    assert mark(twice, "refunded", agent(client, db)[0]).status_code == 403, "admins only"
    assert mark(twice, "refunded", note="done").status_code == 422, "a reason is needed"
    assert mark(twice, "expired").status_code == 409
    assert mark(twice, "refunded").json()["status"] == "refunded"
    assert mark(twice, "refunded").status_code == 200, "recording it twice is harmless"

    assert mark(fresh, "expired").json()["detail"] == "still_checking"
    _age(db, unpaid, 3 * 24 * 60)
    assert mark(unpaid, "expired").json()["status"] == "expired"

    assert mark(first, "expired").json()["detail"] == "cannot_mark_expired", "paid never expires"
    assert mark(first, "refunded").status_code == 409, "cancelling a paid order is not built"
    assert mark(first, "disputed").json()["status"] == "disputed"
    attention = client.get(f"{API}/admin/payments/attention", headers=admin).json()
    assert [(p["ref"], p["status"]) for p in attention] == [(first, "disputed")]
    assert mark(first, "paid").json()["status"] == "paid", "the dispute was won"
    pid = patient["account"]["patientId"]
    assert db.get(FuneralOrder, pid).payment_ref == first, "the order is untouched"
    actions = [a.action for a in db.query(AuditEvent).filter(AuditEvent.target.isnot(None))]
    assert sorted(a for a in actions if a.startswith("payment_")) == [
        "payment_disputed",
        "payment_expired",
        "payment_paid",
        "payment_refunded",
    ]

    # 2C2P later reports the expired one paid: the money arrived, so it counts.
    pgw.paid.add(unpaid)
    from app.models import Payment
    from app.services import settle

    p = db.get(Payment, unpaid)
    settle(db, p, "0000")
    db.commit()
    assert p.status == "refund_due", "the order was already paid, so this one is refunded"
