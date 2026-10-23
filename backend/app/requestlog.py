"""One structured log line per request, tied together by a request ID.

The line names the route's template (`/me/files/{file_id}`), never the
filled-in path or query, so invite codes, names and search terms stay out
of the logs. A caller may pass its own `X-Request-ID`; anything that is not
a short plain token is replaced, so the header cannot inject log lines.
"""

import json
import logging
import re
import time
import uuid

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

HEADER = "X-Request-ID"
_SAFE = re.compile(r"[A-Za-z0-9._-]{8,64}")

log = logging.getLogger("mitr.request")


def _setup() -> None:
    if not log.handlers:
        handler = logging.StreamHandler()
        handler.setFormatter(logging.Formatter("%(message)s"))
        log.addHandler(handler)
        log.setLevel(logging.INFO)
        log.propagate = False


def install(app: FastAPI) -> None:
    _setup()

    @app.middleware("http")
    async def request_id(request: Request, call_next):
        given = request.headers.get(HEADER, "")
        rid = given if _SAFE.fullmatch(given) else uuid.uuid4().hex
        request.state.request_id = rid
        start = time.perf_counter()
        try:
            response = await call_next(request)
        except Exception:
            _line(request, rid, 500, start, error=True)
            log.exception("unhandled error, requestId=%s", rid)
            response = JSONResponse({"detail": "server_error", "requestId": rid}, status_code=500)
        else:
            _line(request, rid, response.status_code, start)
        response.headers[HEADER] = rid
        return response


def _line(request: Request, rid: str, status: int, start: float, error=False):
    route = request.scope.get("route")
    log.log(
        logging.ERROR if error or status >= 500 else logging.INFO,
        json.dumps(
            {
                "requestId": rid,
                "method": request.method,
                "route": getattr(route, "path", "unmatched"),
                "status": status,
                "ms": round((time.perf_counter() - start) * 1000, 1),
            }
        ),
    )
