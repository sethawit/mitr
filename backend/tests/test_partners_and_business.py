from tests.conftest import auth, sign_up

API = "/api/v1"
ALL = {"temple": "v_wat", "coffin": "v_coffin_lo", "flower": "v_flower_w", "food": "v_food_th"}


def partner_login(client, admin, shop_id, email="wat@example.com"):
    r = client.post(
        f"{API}/admin/partners",
        json={
            "email": email,
            "name": "Wat office",
            "shopId": shop_id,
            "password": "partner-password",
        },
        headers=admin,
    )
    assert r.status_code == 201, r.text
    tok = client.post(
        f"{API}/partner/auth/signin", json={"email": email, "password": "partner-password"}
    ).json()["token"]
    return {"Authorization": f"Bearer {tok}"}


def test_a_shop_sees_its_jobs_and_answers(client, directory, patient, admin):
    client.put(
        f"{API}/me/funeral-order",
        json={
            "areaId": "area_bkk",
            "picks": ALL,
            "preferences": {"religion": "buddhist", "song": "ลาวดวงเดือน"},
        },
        headers=auth(patient),
    )
    client.post(f"{API}/me/funeral-order/confirm", headers=auth(patient))
    wat = partner_login(client, admin, "v_wat")
    jobs = client.get(f"{API}/partner/jobs", headers=wat).json()
    assert len(jobs) == 1
    job = jobs[0]
    assert (job["kind"], job["who"], job["status"], job["active"]) == (
        "temple",
        "น้อย",
        "pending",
        False,
    )
    assert job["wishes"]["song"] == "ลาวดวงเดือน"
    assert "patientId" not in job and "email" not in str(job)

    client.post(
        f"{API}/partner/jobs/{job['id']}/respond",
        json={"status": "accepted", "note": "ศาลา 3 ว่าง"},
        headers=wat,
    )
    view = client.get(
        f"{API}/admin/requests", params={"kind": "funeral_order"}, headers=admin
    ).json()[0]
    assert view["order"]["confirmations"]["temple"]["status"] == "accepted"
    assert (
        client.post(
            f"{API}/partner/jobs/fo:other:temple/respond", json={"status": "accepted"}, headers=wat
        ).status_code
        == 404
    )


def test_partner_profile_and_two_way_chat(client, directory, admin):
    wat = partner_login(client, admin, "v_wat")
    body = {
        "detailTh": "ศาลาพร้อมพระสวด 3 คืน",
        "price": 22000,
        "phone": "02-111-2222",
        "availability": "ทุกวัน",
        "items": [{"name": "ศาลา", "price": 12000}, {"name": "พระสวด", "price": 10000}],
    }
    me = client.put(f"{API}/partner/me", json=body, headers=wat).json()
    assert (me["price"], me["verified"], len(me["items"])) == (22000, True, 2)
    client.post(f"{API}/admin/shops/v_wat/messages", json={"text": "ว่างวันศุกร์ไหม"}, headers=admin)
    client.post(f"{API}/partner/messages", json={"text": "ว่างค่ะ"}, headers=wat)
    assert [m["from"] for m in client.get(f"{API}/partner/messages", headers=wat).json()] == [
        "admin",
        "shop",
    ]
    assert client.get(f"{API}/admin/chats", headers=admin).json()[0]["unread"] == 1
    assert client.get(f"{API}/partner/jobs", headers=admin).status_code == 401, (
        "staff tokens are not partner tokens"
    )


def test_business_api_enrols_and_reports_counts_only(client, admin):
    org = client.post(
        f"{API}/admin/organizations",
        json={"name": "Thai Life Demo", "kind": "insurer"},
        headers=admin,
    ).json()
    key = {"X-Api-Key": org["apiKey"]}
    assert client.get(f"{API}/business/v1/report", headers={"X-Api-Key": "nope"}).status_code == 401
    e = client.post(
        f"{API}/business/v1/enrollments", json={"externalRef": "policy-123"}, headers=key
    ).json()
    assert e["code"].startswith("CARE-") and not e["joined"]

    sign_up(client, email="covered@example.com")
    body = {
        "email": "member@example.com",
        "password": "correct horse",
        "name": "สมชาย",
        "securityQuestion": "care_most",
        "securityAnswer": "x",
        "orgCode": e["code"],
    }
    assert client.post(f"{API}/auth/signup", json=body).status_code == 200
    body2 = {**body, "email": "m2@example.com", "orgCode": org["joinCode"]}
    assert client.post(f"{API}/auth/signup", json=body2).status_code == 200
    assert (
        client.post(f"{API}/auth/signup", json={**body, "email": "m3@example.com"}).json()["detail"]
        == "invalid_org_code"
    )

    report = client.get(f"{API}/business/v1/report", headers=key).json()
    assert (report["members"], report["issuedInvitations"]) == (2, 1)
    assert set(report) == {
        "organization",
        "members",
        "issuedInvitations",
        "plans",
        "livingWillsDone",
        "funeralsArranged",
        "therapyBookings",
        "casesSupported",
    }
    rotated = client.post(
        f"{API}/admin/organizations/{org['id']}/rotate-key", headers=admin
    ).json()["apiKey"]
    assert client.get(f"{API}/business/v1/report", headers=key).status_code == 401
    assert (
        client.get(f"{API}/business/v1/report", headers={"X-Api-Key": rotated}).status_code == 200
    )


def test_sign_in_is_rate_limited(client, patient):
    codes = [
        client.post(
            f"{API}/auth/signin", json={"email": "noi@example.com", "password": "nope"}
        ).status_code
        for _ in range(11)
    ]
    assert codes[:10] == [401] * 10 and codes[10] == 429
