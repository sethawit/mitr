import json
import logging

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app import requestlog


@pytest.fixture
def lines(caplog):
    requestlog.log.addHandler(caplog.handler)
    yield lambda: [
        json.loads(r.getMessage())
        for r in caplog.records
        if r.name == "mitr.request" and not r.exc_info
    ]
    requestlog.log.removeHandler(caplog.handler)


def test_each_request_logs_its_route_template_and_returns_its_id(client, lines):
    r = client.get("/api/v1/invites/MITR-SECRET9")
    rid = r.headers["X-Request-ID"]
    [line] = lines()
    assert line["requestId"] == rid and len(rid) == 32
    assert (line["method"], line["route"], line["status"]) == (
        "GET",
        "/invites/{code}",
        r.status_code,
    )
    assert "SECRET9" not in json.dumps(line)


def test_a_callers_id_is_kept_only_when_it_is_a_plain_token(client, lines):
    assert (
        client.get("/health", headers={"X-Request-ID": "app-7f3a9c21"}).headers["X-Request-ID"]
        == "app-7f3a9c21"
    )
    forged = client.get("/health", headers={"X-Request-ID": 'x"}\n{"status": 200'}).headers[
        "X-Request-ID"
    ]
    assert forged != 'x"}\n{"status": 200' and len(forged) == 32
    assert [line["requestId"] for line in lines()] == ["app-7f3a9c21", forged]


def test_an_unhandled_error_answers_with_the_id_to_quote_to_support(lines, caplog):
    app = FastAPI()
    requestlog.install(app)

    @app.get("/boom/{name}")
    def boom(name: str):
        raise RuntimeError(f"broke on {name}")

    r = TestClient(app).get("/boom/mali")
    assert r.status_code == 500
    assert r.json() == {"detail": "server_error", "requestId": r.headers["X-Request-ID"]}
    [line] = lines()
    assert (line["route"], line["status"]) == ("/boom/{name}", 500)
    assert any(rec.levelno == logging.ERROR and rec.exc_info for rec in caplog.records)
