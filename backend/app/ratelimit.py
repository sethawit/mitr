"""Slows down guessing at sign-in, password reset and codes. In-process; put
the same limits at the proxy when running more than one API process."""

import time
from collections import defaultdict, deque

from fastapi import HTTPException, Request

_hits: dict[str, deque[float]] = defaultdict(deque)


def limit(name: str, per_minute: int = 10):
    def dep(request: Request) -> None:
        key = f"{name}:{request.client.host if request.client else '?'}"
        now = time.monotonic()
        q = _hits[key]
        while q and now - q[0] > 60:
            q.popleft()
        if len(q) >= per_minute:
            raise HTTPException(429, "too_many_attempts")
        q.append(now)

    return dep


def reset() -> None:
    _hits.clear()
