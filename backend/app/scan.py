"""Malware scan through ClamAV's `clamd` (INSTREAM over TCP) before a file
is stored. Without `CLAMAV_HOST` nothing is scanned."""

import socket
import struct

from .config import get_settings

CHUNK = 64 * 1024


class ScanUnavailable(Exception):
    pass


def is_infected(data: bytes) -> bool:
    s = get_settings()
    if not s.clamav_host:
        return False
    try:
        with socket.create_connection((s.clamav_host, s.clamav_port), timeout=30) as sock:
            sock.sendall(b"zINSTREAM\0")
            for i in range(0, len(data), CHUNK):
                chunk = data[i : i + CHUNK]
                sock.sendall(struct.pack(">I", len(chunk)) + chunk)
            sock.sendall(struct.pack(">I", 0))
            reply = b""
            while not reply.endswith(b"\0"):
                part = sock.recv(4096)
                if not part:
                    break
                reply += part
    except OSError as e:
        raise ScanUnavailable(str(e)) from e
    answer = reply.rstrip(b"\0").decode(errors="replace")
    if answer.endswith("OK"):
        return False
    if answer.endswith("FOUND"):
        return True
    raise ScanUnavailable(answer)
