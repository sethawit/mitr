"""Error reporting to Sentry when `SENTRY_DSN` is set. Mitr holds health and
end-of-life records, so events carry the stack and the route, never request
bodies, headers, query strings or who was signed in."""

from .config import get_settings


def install() -> None:
    s = get_settings()
    if not s.sentry_dsn:
        return
    import sentry_sdk

    sentry_sdk.init(
        dsn=s.sentry_dsn,
        environment=s.environment,
        send_default_pii=False,
        max_request_body_size="never",
        include_local_variables=False,
        traces_sample_rate=0.0,
        before_send=scrub,
    )


def scrub(event: dict, hint: dict | None = None) -> dict:
    request = event.get("request")
    if request:
        event["request"] = {k: request[k] for k in ("method", "url") if k in request}
        if "url" in event["request"]:
            event["request"]["url"] = event["request"]["url"].split("?", 1)[0]
    event.pop("user", None)
    event.pop("breadcrumbs", None)
    return event
