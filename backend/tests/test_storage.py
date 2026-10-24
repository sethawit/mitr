import boto3
import pytest
from moto import mock_aws

from app import storage
from app.config import get_settings
from tests.conftest import auth, sign_up

PDF = b"%PDF-1.4\n%test\n"


@pytest.fixture
def bucket(monkeypatch):
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "test")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "test")
    monkeypatch.setenv("AWS_DEFAULT_REGION", "auto")
    with mock_aws():
        s3 = boto3.client("s3", region_name="us-east-1")
        s3.create_bucket(Bucket="mitr-files")
        monkeypatch.setattr(get_settings(), "storage_backend", "s3")
        monkeypatch.setattr(get_settings(), "s3_bucket", "mitr-files")
        storage._s3.cache_clear()
        yield s3
        storage._s3.cache_clear()


def test_vault_files_live_in_the_bucket_encrypted(client, bucket):
    s = sign_up(client)
    r = client.post(
        "/api/v1/me/files",
        headers=auth(s),
        files={"file": ("will.pdf", PDF, "application/pdf")},
        data={"category": "other", "release": "now"},
    )
    assert r.status_code == 200, r.text
    file_id = r.json()["id"]
    [obj] = bucket.list_objects_v2(Bucket="mitr-files")["Contents"]
    stored = bucket.get_object(Bucket="mitr-files", Key=obj["Key"])["Body"].read()
    assert PDF not in stored

    got = client.get(f"/api/v1/me/files/{file_id}/content", headers=auth(s))
    assert got.status_code == 200 and got.content == PDF

    assert client.delete(f"/api/v1/me/files/{file_id}", headers=auth(s)).status_code == 204
    assert "Contents" not in bucket.list_objects_v2(Bucket="mitr-files")


def test_s3_without_a_bucket_refuses_to_start():
    from app.config import Settings

    with pytest.raises(RuntimeError):
        Settings(_env_file=None, storage_backend="s3").check()
