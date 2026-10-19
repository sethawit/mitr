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
