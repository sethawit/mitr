import socket
import struct
import threading

import pytest

from app.config import get_settings
from tests.conftest import auth, sign_up

API = "/api/v1"
EICAR_PDF = b"%PDF-1.4\nX5O!P%@AP[4\\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"


def fake_clamd(listener: socket.socket) -> None:
    """Answers like clamd: FOUND when the stream holds the EICAR string."""
    while True:
        try:
            conn, _ = listener.accept()
        except OSError:
            return
        with conn:
            buf = b""
            while not buf.startswith(b"zINSTREAM\0"):
                buf += conn.recv(4096)
            buf = buf[len(b"zINSTREAM\0") :]
            data = b""
            while True:
                while len(buf) < 4:
                    buf += conn.recv(4096)
                (n,) = struct.unpack(">I", buf[:4])
                buf = buf[4:]
                if n == 0:
                    break
                while len(buf) < n:
                    buf += conn.recv(65536)
                data, buf = data + buf[:n], buf[n:]
            found = b"EICAR-STANDARD-ANTIVIRUS-TEST-FILE" in data
            conn.sendall(b"stream: Eicar-Signature FOUND\0" if found else b"stream: OK\0")


@pytest.fixture
def clamd(monkeypatch):
    listener = socket.socket()
    listener.bind(("127.0.0.1", 0))
    listener.listen()
    threading.Thread(target=fake_clamd, args=(listener,), daemon=True).start()
    monkeypatch.setattr(get_settings(), "clamav_host", "127.0.0.1")
    monkeypatch.setattr(get_settings(), "clamav_port", listener.getsockname()[1])
    yield
    listener.close()


def upload(client, session, data):
    return client.post(f"{API}/me/files", files={"file": ("doc.pdf", data)}, headers=auth(session))


def test_clean_files_are_stored(client, clamd):
    s = sign_up(client)
    assert upload(client, s, b"%PDF-1.7 hello" + b"x" * 200_000).status_code == 200


def test_infected_files_are_refused_and_not_stored(client, clamd):
    s = sign_up(client)
    r = upload(client, s, EICAR_PDF)
    assert r.status_code == 422 and r.json()["detail"] == "file_infected"
    assert client.get(f"{API}/me/files", headers=auth(s)).json() == []


def test_uploads_fail_closed_when_the_scanner_is_down(client, monkeypatch):
    s = sign_up(client)
    closed = socket.socket()
    closed.bind(("127.0.0.1", 0))
    port = closed.getsockname()[1]
    closed.close()
    monkeypatch.setattr(get_settings(), "clamav_host", "127.0.0.1")
    monkeypatch.setattr(get_settings(), "clamav_port", port)
    r = upload(client, s, b"%PDF-1.7 hello")
    assert r.status_code == 503 and r.json()["detail"] == "scan_unavailable"
    assert client.get(f"{API}/me/files", headers=auth(s)).json() == []
