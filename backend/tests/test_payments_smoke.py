import httpx
import jwt

from app import cli
from app.config import get_settings
from app.payments import twoc2p

SECRET = "sandbox-secret"


def test_smoke_signs_requests_and_reads_signed_replies(monkeypatch, capsys):
    s = get_settings()
    monkeypatch.setattr(s, "twoc2p_merchant_id", "JT01")
    monkeypatch.setattr(s, "twoc2p_secret_key", SECRET)
    seen = []

    def post(url, json, timeout):
        body = jwt.decode(json["payload"], SECRET, algorithms=["HS256"])
        seen.append((url.rsplit("/", 1)[1], body))
        reply = {"respCode": "0000", "webPaymentUrl": "https://pay.example/t"}
        if url.endswith("paymentInquiry"):
            reply = {"respCode": "4005"}
        token = jwt.encode(reply, SECRET, algorithm="HS256")
        return httpx.Response(200, json={"payload": token}, request=httpx.Request("POST", url))

    monkeypatch.setattr(twoc2p.httpx, "post", post)
    cli.payments_smoke()

    (open_path, opened), (inquiry_path, asked) = seen
    assert (open_path, inquiry_path) == ("paymentToken", "paymentInquiry")
    assert opened["merchantID"] == "JT01" and opened["amount"] == 1.0
    assert asked["invoiceNo"] == opened["invoiceNo"]
    out = capsys.readouterr().out
    assert "https://pay.example/t" in out and "respCode 4005" in out
