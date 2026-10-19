"""Encryption at rest for uploaded files and vault references (Fernet: AES-128-CBC + HMAC)."""

import base64
import hashlib
from functools import lru_cache

from cryptography.fernet import Fernet

from .config import get_settings


@lru_cache
def _fernet() -> Fernet:
    s = get_settings()
    # Development derives a key from JWT_SECRET; production sets FILE_KEY
    # (config.check refuses to start without it).
    key = (
        s.file_key
        or base64.urlsafe_b64encode(
            hashlib.sha256(f"mitr-files:{s.jwt_secret}".encode()).digest()
        ).decode()
    )
    return Fernet(key)


def encrypt(data: bytes) -> bytes:
    return _fernet().encrypt(data)


def decrypt(token: bytes) -> bytes:
    return _fernet().decrypt(token)


def encrypt_text(text: str) -> str:
    return encrypt(text.encode()).decode() if text else ""


def decrypt_text(token: str) -> str:
    return decrypt(token.encode()).decode() if token else ""
