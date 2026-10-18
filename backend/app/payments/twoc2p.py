"""2C2P Payment Token API (v4.3, JWT-signed payloads).

The app never sees card numbers: card payments and PromptPay both continue
on 2C2P's hosted page (`webPaymentUrl`). 2C2P posts the result to
`/api/v1/payments/2c2p/notify`; the app's "check payment" also runs a
payment inquiry, so a missed notification still settles.
"""

from typing import Any

import httpx
import jwt
from fastapi import HTTPException

from ..config import get_settings

CHANNELS = {"card": ["CC"], "promptpay": ["PPQR"]}
SUCCESS = "0000"


def _keys() -> tuple[str, str]:
    s = get_settings()
    if not (s.twoc2p_merchant_id and s.twoc2p_secret_key):
        raise HTTPException(503, "payments_not_configured")
    return s.twoc2p_merchant_id, s.twoc2p_secret_key


def _post(path: str, body: dict[str, Any]) -> dict[str, Any]:
    merchant_id, secret = _keys()
    payload = jwt.encode({"merchantID": merchant_id, **body}, secret, algorithm="HS256")
    try:
        r = httpx.post(
            f"{get_settings().twoc2p_base_url}/{path}",
            json={"payload": payload},
            timeout=20,
        )
        r.raise_for_status()
        data = r.json()
    except httpx.HTTPError:
        raise HTTPException(502, "payment_provider_unreachable") from None
    if "payload" in data:
        return decode(data["payload"])
    # Errors come back unsigned: {"respCode": "...", "respDesc": "..."}.
    return data


def decode(payload: str) -> dict[str, Any]:
    _, secret = _keys()
    try:
        return jwt.decode(payload, secret, algorithms=["HS256"])
    except jwt.PyJWTError:
        raise HTTPException(400, "bad_payment_signature") from None


def create_token(ref: str, amount: float, method: str, description: str, lang: str) -> str:
    """Opens a payment; returns the hosted page URL."""
    s = get_settings()
    body = {
        "invoiceNo": ref,
        "description": description[:250],
        "amount": round(amount, 2),
        "currencyCode": s.twoc2p_currency,
        "paymentChannel": CHANNELS[method],
        "locale": lang,
        "backendReturnUrl": f"{s.public_base_url}/api/v1/payments/2c2p/notify",
    }
    if s.twoc2p_frontend_return_url:
        body["frontendReturnUrl"] = s.twoc2p_frontend_return_url
    data = _post("paymentToken", body)
    if data.get("respCode") != SUCCESS or not data.get("webPaymentUrl"):
        raise HTTPException(502, f"payment_provider_error:{data.get('respCode')}")
    return data["webPaymentUrl"]


def inquiry(ref: str, lang: str) -> str | None:
    """2C2P's response code for [ref]; `0000` means paid."""
    return _post("paymentInquiry", {"invoiceNo": ref, "locale": lang}).get("respCode")
