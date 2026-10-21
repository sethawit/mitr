"""Uploaded documents on local disk under `FILE_DIR`. Swap for object storage
(S3, GCS) by keeping these three functions."""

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


def _path(key: str) -> Path:
    root = get_settings().file_dir.resolve()
    path = (root / key).resolve()
    if root not in path.parents:
        raise ValueError("bad storage key")
    return path


def save(key: str, data: bytes) -> None:
    path = _path(key)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def delete(key: str) -> None:
    _path(key).unlink(missing_ok=True)


def load(key: str) -> bytes:
    return _path(key).read_bytes()
