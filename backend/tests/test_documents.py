from pathlib import Path

from app.config import get_settings
from tests.conftest import auth

API = "/api/v1"


def test_upload_list_and_delete_a_file(client, patient):
    r = client.post(
        f"{API}/me/files", files={"file": ("deed.pdf", b"%PDF-1.7 hello")}, headers=auth(patient)
    )
    f = r.json()
    assert (f["name"], f["sizeBytes"]) == ("deed.pdf", 14)
    stored = Path(get_settings().file_dir) / patient["account"]["patientId"] / f["id"]
    assert b"%PDF" not in stored.read_bytes(), "encrypted at rest"
    got = client.get(f"{API}/me/files/{f['id']}/content", headers=auth(patient))
    assert got.content == b"%PDF-1.7 hello"
    assert [x["id"] for x in client.get(f"{API}/me/files", headers=auth(patient)).json()] == [
        f["id"]
    ]

    assert client.delete(f"{API}/me/files/{f['id']}", headers=auth(patient)).status_code == 204
    assert not stored.exists()
    assert client.get(f"{API}/me/files", headers=auth(patient)).json() == []


def test_files_over_the_limit_are_refused(client, patient, monkeypatch):
    monkeypatch.setattr(get_settings(), "max_upload_mb", 0)
    r = client.post(f"{API}/me/files", files={"file": ("big.bin", b"x")}, headers=auth(patient))
    assert r.status_code == 413


def test_only_documents_and_photos_are_accepted_whatever_they_claim(client, patient):
    def up(name, data, kind):
        return client.post(
            f"{API}/me/files", files={"file": (name, data, kind)}, headers=auth(patient)
        )

    script = up("deed.pdf", b"<script>alert(1)</script>", "application/pdf")
    assert (script.status_code, script.json()["detail"]) == (415, "unsupported_file_type")
    assert up("run.exe", b"MZ\x90\x00", "application/octet-stream").status_code == 415

    photo = up("id.txt", b"\x89PNG\r\n\x1a\n....", "text/html").json()
    got = client.get(f"{API}/me/files/{photo['id']}/content", headers=auth(patient))
    assert got.headers["content-type"] == "image/png"
    assert got.headers["x-content-type-options"] == "nosniff"
    for name, data in [("a.jpg", b"\xff\xd8\xff\xe0"), ("b.heic", b"\x00\x00\x00\x18ftypheic")]:
        assert up(name, data, "").status_code == 200


def test_the_vault_has_a_quota_per_person(client, patient, monkeypatch):
    monkeypatch.setattr(get_settings(), "max_storage_mb", 1)
    half = b"%PDF-" + b"x" * (600 * 1024)
    ok = client.post(f"{API}/me/files", files={"file": ("a.pdf", half)}, headers=auth(patient))
    assert ok.status_code == 200
    full = client.post(f"{API}/me/files", files={"file": ("b.pdf", half)}, headers=auth(patient))
    assert (full.status_code, full.json()["detail"]) == (413, "storage_full")


def test_messages(client, patient):
    m = client.post(
        f"{API}/me/messages", json={"recipients": "ฟ้า", "body": " รักนะ "}, headers=auth(patient)
    ).json()
    assert m["body"] == "รักนะ"
    u = client.put(
        f"{API}/me/messages/{m['id']}",
        json={"recipients": "ฟ้า, ต้น", "body": "รักทุกคน"},
        headers=auth(patient),
    ).json()
    assert u["recipients"] == "ฟ้า, ต้น"
    assert client.delete(f"{API}/me/messages/{m['id']}", headers=auth(patient)).status_code == 204
    assert client.get(f"{API}/me/messages", headers=auth(patient)).json() == []
