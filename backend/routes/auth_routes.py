from flask import Blueprint, request, g

from extensions import db
from models import User, Role, UserRole
from utils.responses import ok, fail
from utils.validators import is_valid_mobile
from services.otp_service import generate_and_store_otp, verify_otp
from services.token_service import issue_access_token, issue_refresh_token, rotate_refresh_token, revoke_refresh_token
from middleware.auth import token_required

auth_bp = Blueprint("auth", __name__, url_prefix="/api/auth")


@auth_bp.post("/request-otp")
def request_otp():
    body = request.get_json(silent=True) or {}
    mobile = (body.get("mobile_number") or "").strip()
    purpose = body.get("purpose", "login")

    if not is_valid_mobile(mobile):
        return fail("Enter a valid 10-digit mobile number", 422)

    otp_plain, dev_mode = generate_and_store_otp(mobile, purpose)

    data = {"mobile_number": mobile, "dev_mode": dev_mode}
    if dev_mode:
        # DEVELOPMENT ONLY: OTP is echoed back because no SMS provider is
        # configured. This must never happen when DEV_OTP_MODE=false.
        data["dev_otp"] = otp_plain
        data["note"] = "DEVELOPMENT MODE — OTP returned in response for testing only."

    return ok(data, "OTP sent successfully")


@auth_bp.post("/verify-otp")
def verify_otp_route():
    body = request.get_json(silent=True) or {}
    mobile = (body.get("mobile_number") or "").strip()
    otp = (body.get("otp") or "").strip()
    role_name = body.get("role", "job_seeker")

    if not is_valid_mobile(mobile):
        return fail("Enter a valid 10-digit mobile number", 422)
    if not otp:
        return fail("OTP is required", 422)
    if role_name not in ("job_seeker", "employer", "admin"):
        return fail("Invalid role", 422)

    success, message = verify_otp(mobile, otp)
    if not success:
        return fail(message, 401)

    user = User.query.filter_by(mobile_number=mobile).first()
    if not user:
        user = User(mobile_number=mobile, is_verified=True)
        db.session.add(user)
        db.session.flush()

        role = Role.query.filter_by(name=role_name).first()
        if role:
            db.session.add(UserRole(user_id=user.id, role_id=role.id))
        db.session.commit()
    elif not user.is_verified:
        user.is_verified = True
        db.session.commit()

    access_token = issue_access_token(user)
    refresh_token = issue_refresh_token(user)

    return ok(
        {
            "access_token": access_token,
            "refresh_token": refresh_token,
            "user": user.to_dict(),
        },
        "Login successful",
    )


@auth_bp.post("/refresh")
def refresh():
    body = request.get_json(silent=True) or {}
    raw_refresh = body.get("refresh_token")
    if not raw_refresh:
        return fail("refresh_token is required", 422)

    user, access_token, refresh_token = rotate_refresh_token(raw_refresh)
    if not user:
        return fail("Invalid or expired refresh token", 401)

    return ok(
        {"access_token": access_token, "refresh_token": refresh_token},
        "Token refreshed",
    )


@auth_bp.post("/logout")
@token_required
def logout():
    body = request.get_json(silent=True) or {}
    raw_refresh = body.get("refresh_token")
    if raw_refresh:
        revoke_refresh_token(raw_refresh)
    return ok(None, "Logged out successfully")
