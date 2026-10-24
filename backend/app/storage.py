"""Uploaded documents, already encrypted by the caller. `STORAGE_BACKEND`
picks local disk under `FILE_DIR` or an S3-compatible bucket (Tigris on Fly)."""

from functools import lru_cache
from pathlib import Path

from .config import get_settings

# What the vault accepts, recognised from the first bytes rather than the
# name or the type the client claims.
_SIGNATURES = [
    (0, b"%PDF-", "application/pdf"),
    (0, b"\xff\xd8\xff", "image/jpeg"),
    (0, b"\x89PNG\r\n\x1a\n", "image/png"),
    (4, b"ftypheic", "image/heic"),
    (4, b"ftypheix", "image/heic"),
    (4, b"ftypmif1", "image/heic"),
]


def sniff(data: bytes) -> str | None:
    """The file's type if the vault accepts it, else None."""
    for offset, magic, kind in _SIGNATURES:
        if data[offset : offset + len(magic)] == magic:
            return kind
    return None


def save(key: str, data: bytes) -> None:
    if _bucket():
        _s3().put_object(Bucket=_bucket(), Key=key, Body=data)
        return
    path = _path(key)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def delete(key: str) -> None:
    if _bucket():
        _s3().delete_object(Bucket=_bucket(), Key=key)
        return
    _path(key).unlink(missing_ok=True)


def load(key: str) -> bytes:
    if _bucket():
        return _s3().get_object(Bucket=_bucket(), Key=key)["Body"].read()
    return _path(key).read_bytes()


def _bucket() -> str | None:
    s = get_settings()
    return s.s3_bucket if s.storage_backend == "s3" else None


@lru_cache
def _s3():
    import boto3

    # Credentials come from AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY.
    return boto3.client("s3", endpoint_url=get_settings().s3_endpoint_url)


def _path(key: str) -> Path:
    root = get_settings().file_dir.resolve()
    path = (root / key).resolve()
    if root not in path.parents:
        raise ValueError("bad storage key")
    return path
