from pathlib import Path

from sqlalchemy import select

from app.config import get_settings
from app.models import AuditEvent
from tests.conftest import as_, auth, sign_up
from tests.test_family_center import join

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


def _upload(client, who, owner=None, release="now"):
    kw = as_(who, owner) if owner else {"headers": auth(who)}
    return client.post(
        f"{API}/me/files",
        files={"file": ("deed.pdf", b"%PDF-1.7 deed")},
        data={"release": release},
        **kw,
    ).json()


def test_a_file_opens_only_for_the_people_its_owner_chose(client, patient, db):
    a, fam_a = join(client, patient, "a@example.com", permissions=["documents"], name="A")
    b, fam_b = join(client, patient, "b@example.com", permissions=[], name="B")
    stranger = sign_up(client, email="s@example.com", answers=[])
    f = _upload(client, patient)
    assert (f["audience"], f["sharedWith"]) == ("private", [])

    def sees(fam):
        listed = [x["id"] for x in client.get(f"{API}/me/files", **as_(fam, patient)).json()]
        got = client.get(f"{API}/me/files/{f['id']}/content", **as_(fam, patient))
        assert (f["id"] in listed) == (got.status_code == 200), "list and download agree"
        return got.status_code == 200

    assert not sees(fam_a), "documents access alone does not open a private file"
    assert not sees(fam_b)

    def share(**body):
        return client.patch(f"{API}/me/files/{f['id']}", json=body, headers=auth(patient))

    def open_files(fam):
        return client.get(f"{API}/me/family-view", **as_(fam, patient)).json()["openFiles"]

    r = share(audience="selected", sharedWith=[b["id"]])
    assert r.json()["sharedWith"] == [b["id"]]
    assert sees(fam_b) and not sees(fam_a)
    assert (open_files(fam_a), open_files(fam_b)) == (0, 1)
    seen = client.get(f"{API}/me/files", **as_(fam_b, patient)).json()[0]
    assert (seen["audience"], seen["sharedWith"]) == (None, []), "who else may see stays private"

    share(audience="private")
    assert not sees(fam_b), "revoking applies to the next read"

    share(audience="circle")
    assert sees(fam_a) and not sees(fam_b), "circle means everyone given documents access"
    assert client.get(f"{API}/me/files", **as_(stranger, patient)).status_code == 403

    actions = db.scalars(select(AuditEvent.action).where(AuditEvent.target == f["id"])).all()
    assert [x for x in actions if x.startswith("file_audience")] == [
        "file_audience_selected",
        "file_audience_private",
        "file_audience_circle",
    ]
    share(audience="circle")
    assert db.scalar(select(AuditEvent).where(AuditEvent.action == "file_audience_circle"))
    again = db.scalars(select(AuditEvent.action).where(AuditEvent.target == f["id"])).all()
    assert len(again) == len(actions), "an unchanged audience is not logged again"


def test_only_the_owner_chooses_and_only_from_their_circle(client, patient):
    c, coord = join(client, patient, "c@example.com", role="coordinator", name="C")
    other = sign_up(client, email="o@example.com", answers=[])
    outsider = client.post(
        f"{API}/me/family", json={"name": "X", "relation": "x"}, headers=auth(other)
    ).json()
    mine = _upload(client, patient)

    def share(fid, who=patient, **body):
        kw = as_(who, patient) if who is not patient else {"headers": auth(patient)}
        return client.patch(f"{API}/me/files/{fid}", json=body, **kw)

    for body in ({"audience": "selected", "sharedWith": []}, {"audience": "selected"}):
        assert share(mine["id"], **body).json()["detail"] == "choose_members"
    r = share(mine["id"], audience="selected", sharedWith=[outsider["id"]])
    assert r.json()["detail"] == "choose_members"
    assert share(mine["id"], audience="everyone").json()["detail"] == "unknown_audience"

    assert client.get(f"{API}/me/files", **as_(coord, patient)).json() == []
    gone = client.delete(f"{API}/me/files/{mine['id']}", **as_(coord, patient))
    assert gone.status_code == 404, "a coordinator cannot remove what they cannot see"

    theirs = _upload(client, coord, patient)
    assert [x["id"] for x in client.get(f"{API}/me/files", **as_(coord, patient)).json()] == [
        theirs["id"]
    ]
    owner_view = {x["id"]: x for x in client.get(f"{API}/me/files", headers=auth(patient)).json()}
    assert owner_view[theirs["id"]]["sharedWith"] == [c["id"]]
    r = share(theirs["id"], who=coord, audience="circle")
    assert (r.status_code, r.json()["detail"]) == (403, "patient_only")


def test_people_who_gain_a_file_are_told_without_its_name(client, patient):
    a, fam_a = join(client, patient, "a@example.com", permissions=["documents"], name="A")
    b, fam_b = join(client, patient, "b@example.com", permissions=[], name="B")
    now_file = _upload(client, patient)
    later = _upload(client, patient, release="after_passing")

    def share(f, **body):
        client.patch(f"{API}/me/files/{f['id']}", json=body, headers=auth(patient))

    def notices(fam):
        en = {**auth(fam), "Accept-Language": "en"}
        items = client.get(f"{API}/me/notifications", headers=en).json()["items"]
        return [(n["text"], n["link"]) for n in items if n["kind"] == "file_shared"]

    told = (
        "คุณน้อย ใจดี shared a document with you",
        f"/care/vault?for={patient['account']['personId']}",
    )
    share(now_file, audience="selected", sharedWith=[b["id"]])
    assert (notices(fam_a), notices(fam_b)) == ([], [told])
    share(now_file, audience="selected", sharedWith=[a["id"], b["id"]])
    assert (notices(fam_a), notices(fam_b)) == ([told], [told]), "only the newly added are told"
    share(now_file, audience="circle")
    assert notices(fam_a) == [told], "A could already open it"

    share(later, audience="selected", sharedWith=[b["id"]])
    assert notices(fam_b) == [told], "nothing to open until the passing is verified"
