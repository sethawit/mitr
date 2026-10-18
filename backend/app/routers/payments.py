from fastapi import APIRouter, Depends, Request
from sqlalchemy.orm import Session

from ..db import get_db
from ..models import Payment
from ..payments import twoc2p
from ..services import settle

router = APIRouter(tags=["payments"])


@router.post("/payments/2c2p/notify")
async def twoc2p_notify(request: Request, db: Session = Depends(get_db)):
    """2C2P's backend notification: `{"payload": <JWT signed with our secret>}`."""
    body = await request.json()
    data = twoc2p.decode(body.get("payload", ""))
    payment = db.get(Payment, data.get("invoiceNo", ""))
    if payment is not None:
        settle(db, payment, data.get("respCode"))
        db.commit()
    return {"ok": True}
