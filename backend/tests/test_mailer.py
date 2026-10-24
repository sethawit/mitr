import smtplib

import pytest

from app import mailer
from app.config import get_settings
from app.models import OutboxEmail


class FakeSMTP:
    sent: list = []
    fail = False

    def __init__(self, host, port, timeout):
        self.host = host

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def ehlo(self):
        pass

    def has_extn(self, name):
        return False

    def login(self, user, password):
        pass

    def send_message(self, msg):
        if FakeSMTP.fail:
            raise smtplib.SMTPServerDisconnected("gone")
        FakeSMTP.sent.append((msg["To"], msg["Subject"]))


@pytest.fixture
def smtp(monkeypatch):
    FakeSMTP.sent = []
    FakeSMTP.fail = False
    monkeypatch.setattr(get_settings(), "smtp_host", "smtp.test")
    monkeypatch.setattr(smtplib, "SMTP", FakeSMTP)

    class Inline:
        def __init__(self, target, args, daemon):
            self.run = lambda: target(*args)

        def start(self):
            self.run()

    monkeypatch.setattr(mailer.threading, "Thread", Inline)
    return FakeSMTP


def test_mail_is_sent_once_after_commit(db, smtp):
    mailer.send(db, "noi@example.com", "Your code", "123456")
    assert smtp.sent == []
    db.commit()
    assert smtp.sent == [("noi@example.com", "Your code")]
    assert mailer.deliver() == 0
    assert smtp.sent == [("noi@example.com", "Your code")]
    row = db.query(OutboxEmail).one()
    db.refresh(row)
    assert row.sent_at is not None and row.attempts == 1


def test_rolled_back_mail_is_never_sent(db, smtp):
    mailer.send(db, "noi@example.com", "Your code", "123456")
    db.rollback()
    assert mailer.deliver() == 0
    assert smtp.sent == []


def test_failed_mail_is_retried_then_given_up(db, smtp):
    smtp.fail = True
    mailer.send(db, "noi@example.com", "Your code", "123456")
    db.commit()
    for _ in range(mailer.MAX_ATTEMPTS):
        mailer.deliver()
    row = db.query(OutboxEmail).one()
    db.refresh(row)
    assert row.sent_at is None
    assert row.attempts == mailer.MAX_ATTEMPTS
    assert "gone" in row.last_error
    smtp.fail = False
    assert mailer.deliver() == 0
    assert smtp.sent == []


def test_without_smtp_mail_stays_in_the_outbox(db, monkeypatch):
    monkeypatch.setattr(smtplib, "SMTP", FakeSMTP)
    FakeSMTP.sent = []
    mailer.send(db, "noi@example.com", "Your code", "123456")
    db.commit()
    assert mailer.deliver() == 0
    assert FakeSMTP.sent == []
    assert db.query(OutboxEmail).count() == 1


def test_signup_code_reaches_smtp(client, smtp):
    from tests.conftest import sign_up

    sign_up(client)
    assert any(to == "noi@example.com" for to, _ in smtp.sent)
