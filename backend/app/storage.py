"""Uploaded documents on local disk under `FILE_DIR`. Swap for object storage
(S3, GCS) by keeping these three functions."""

from pathlib import Path

from .config import get_settings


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
