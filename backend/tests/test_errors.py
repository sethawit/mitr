from app.errors import scrub


def test_error_reports_keep_no_personal_data():
    event = {
        "exception": {"values": [{"type": "ValueError"}]},
        "request": {
            "method": "POST",
            "url": "https://api.mitr.example/api/v1/me/files?for=person_1",
            "headers": {"Authorization": "Bearer secret"},
            "data": {"note": "มะเร็งระยะสุดท้าย"},
            "cookies": {"s": "1"},
            "query_string": "for=person_1",
        },
        "user": {"email": "noi@example.com"},
        "breadcrumbs": {"values": [{"message": "GET /me"}]},
    }
    out = scrub(event)
    assert out["request"] == {"method": "POST", "url": "https://api.mitr.example/api/v1/me/files"}
    assert "user" not in out and "breadcrumbs" not in out
    assert out["exception"] == {"values": [{"type": "ValueError"}]}
