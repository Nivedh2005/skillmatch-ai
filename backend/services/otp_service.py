import random
import string
import hashlib
from datetime import datetime, timedelta

from flask import current_app
from extensions import db
from models import OtpVerification


def _hash_otp(otp: str) -> str:
    return hashlib.sha256(otp.encode("utf-8")).hexdigest()


def generate_and_store_otp(mobile_number: str, purpose: str = "login"):
    """Creates an OTP record. Returns (otp_plain_or_None, dev_mode_bool).

    otp_plain is only returned when DEV_OTP_MODE is on, so it can be
    surfaced in the API response / server logs for local testing.
    In production (DEV_OTP_MODE=false) it must be sent via the
    configured OTP_PROVIDER instead (not implemented — plug in here).
    """
    length = current_app.config["OTP_LENGTH"]
    expiry_minutes = current_app.config["OTP_EXPIRY_MINUTES"]
    max_attempts = current_app.config["OTP_MAX_ATTEMPTS"]

    otp = "".join(random.choices(string.digits, k=length))

    record = OtpVerification(
        mobile_number=mobile_number,
        otp_hash=_hash_otp(otp),
        purpose=purpose,
        attempts=0,
        max_attempts=max_attempts,
        is_used=False,
        expires_at=datetime.utcnow() + timedelta(minutes=expiry_minutes),
    )
    db.session.add(record)
    db.session.commit()

    dev_mode = current_app.config["DEV_OTP_MODE"]
    if dev_mode:
        current_app.logger.info(
            "[DEV_OTP_MODE] OTP for %s is %s (expires in %s min)",
            mobile_number, otp, expiry_minutes,
        )
        return otp, True

    # PRODUCTION: integrate real SMS provider here using
    # current_app.config["OTP_PROVIDER"] / OTP_API_KEY.
    # Intentionally not sending the OTP back to the client.
    return None, False


def verify_otp(mobile_number: str, otp_input: str, purpose: str = "login"):
    record = (
        OtpVerification.query.filter_by(
            mobile_number=mobile_number, purpose=purpose, is_used=False
        )
        .order_by(OtpVerification.created_at.desc())
        .first()
    )

    if not record:
        return False, "No OTP request found. Please request a new OTP."

    if record.expires_at < datetime.utcnow():
        return False, "OTP has expired. Please request a new OTP."

    if record.attempts >= record.max_attempts:
        return False, "Maximum verification attempts exceeded. Please request a new OTP."

    record.attempts += 1

    if _hash_otp(otp_input) != record.otp_hash:
        db.session.commit()
        remaining = max(record.max_attempts - record.attempts, 0)
        return False, f"Invalid OTP. {remaining} attempt(s) remaining."

    record.is_used = True
    db.session.commit()
    return True, "OTP verified successfully."
