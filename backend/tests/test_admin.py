from tests.conftest import auth

API = "/api/v1"
ADMIN = f"{API}/admin"


def test_admin_routes_need_a_staff_token(client, patient):
    assert client.get(f"{ADMIN}/requests").status_code == 401
    assert client.get(f"{ADMIN}/requests", headers=auth(patient)).status_code == 401, (
        "app tokens are not admin tokens"
    )


def test_requests_search_status_and_note(client, patient, admin):
    client.post(
        f"{API}/me/service-requests",
        json={"kind": "lawyer", "note": "call after 5pm"},
        headers=auth(patient),
    )
    rows = client.get(f"{ADMIN}/requests", params={"q": "น้อย"}, headers=admin).json()
    assert len(rows) == 1 and rows[0]["patient"]["name"] == {"th": "คุณน้อย ใจดี"}
    assert rows[0]["note"] == "call after 5pm"
    assert client.get(f"{ADMIN}/requests", params={"q": "somchai"}, headers=admin).json() == []

    rid = rows[0]["id"]
    r = client.patch(
        f"{ADMIN}/requests/{rid}", json={"status": "in_progress", "note": "called"}, headers=admin
    )
    assert r.json()["status"] == "in_progress"
    assert client.get(f"{ADMIN}/requests", params={"status": "new"}, headers=admin).json() == []
    assert (
        client.patch(f"{ADMIN}/requests/{rid}", json={"status": "lost"}, headers=admin).status_code
        == 422
    )


def test_shops_include_therapists_with_licence(client, directory, admin):
    shops = client.get(f"{ADMIN}/shops", params={"kind": "therapist"}, headers=admin).json()
    assert {s["license"] for s in shops} == {"LIC-th_child", "LIC-th_adult"}
    found = client.get(f"{ADMIN}/shops", params={"q": "shop v_wat"}, headers=admin).json()
    assert [s["id"] for s in found] == ["v_wat"]


def test_chat_threads(client, directory, admin):
    sent = client.post(
        f"{ADMIN}/shops/v_wat/messages", json={"text": "สวัสดีค่ะ"}, headers=admin
    ).json()
    assert sent["from"] == "admin"
    threads = client.get(f"{ADMIN}/chats", headers=admin).json()
    assert [(t["shop"]["id"], t["last"]["text"], t["unread"]) for t in threads] == [
        ("v_wat", "สวัสดีค่ะ", 0)
    ]
    assert (
        client.post(f"{ADMIN}/shops/nope/messages", json={"text": "x"}, headers=admin).status_code
        == 404
    )


def test_directory_crud_feeds_the_app(client, admin):
    area = client.post(
        f"{ADMIN}/areas",
        json={"name": {"th": "ศาลายา", "en": "Salaya"}, "lat": 13.8, "lng": 100.32},
        headers=admin,
    ).json()
    shop = {
        "kind": "flower",
        "name": {"th": "ดอกไม้ขาว"},
        "area": {"th": "ศาลายา"},
        "price": 4200,
        "lat": 13.8,
        "lng": 100.32,
        "tags": ["White", " budget "],
    }
    v = client.post(f"{ADMIN}/vendors", json=shop, headers=admin).json()
    assert v["tags"] == ["budget", "white"]
    app_view = client.get(
        f"{API}/funeral/vendors", params={"area": area["id"]}, headers={"Accept-Language": "en"}
    ).json()
    assert [x["name"] for x in app_view] == ["ดอกไม้ขาว"], "English falls back to Thai"

    assert client.delete(f"{ADMIN}/vendors/{v['id']}", headers=admin).status_code == 204
    assert client.get(f"{API}/funeral/vendors", params={"area": area["id"]}).json() == []
    assert (
        client.post(f"{ADMIN}/vendors", json={**shop, "kind": "car"}, headers=admin).status_code
        == 422
    )


def test_therapist_reviews_drive_the_rating(client, admin):
    body = {
        "name": {"th": "คุณฝน"},
        "licenseNo": "P-1",
        "specialties": ["child"],
        "pricePerSession": 1200,
        "lat": 13.7,
        "lng": 100.5,
    }
    t = client.post(f"{ADMIN}/therapists", json=body, headers=admin).json()
    client.post(
        f"{ADMIN}/therapists/{t['id']}/reviews",
        json={"author": "แม่ฟ้า", "rating": 5, "text": "ดีมาก"},
        headers=admin,
    )
    client.post(
        f"{ADMIN}/therapists/{t['id']}/reviews",
        json={"author": "พ่อต้น", "rating": 4, "text": "ดี"},
        headers=admin,
    )
    public = client.get(f"{API}/therapists/{t['id']}").json()
    assert (public["rating"], public["reviewCount"]) == (4.5, 2)
    assert (
        client.post(
            f"{ADMIN}/therapists", json={**body, "specialties": ["dogs"]}, headers=admin
        ).status_code
        == 422
    )
