import hashlib
import secrets
from datetime import datetime, timedelta

import jwt
from flask import current_app

from extensions import db
from models import RefreshToken


def issue_access_token(user):
    now = datetime.utcnow()
    payload = {
        "user_id": user.id,
        "mobile_number": user.mobile_number,
        "roles": user.role_names(),
        "iat": now,
        "exp": now + current_app.config["JWT_ACCESS_TOKEN_EXPIRES"],
    }
    return jwt.encode(payload, current_app.config["JWT_SECRET_KEY"], algorithm="HS256")


def issue_refresh_token(user):
    raw_token = secrets.token_urlsafe(48)
    token_hash = hashlib.sha256(raw_token.encode("utf-8")).hexdigest()
    expires_at = datetime.utcnow() + timedelta(
        days=current_app.config["JWT_REFRESH_TOKEN_EXPIRES_DAYS"]
    )
    record = RefreshToken(user_id=user.id, token_hash=token_hash, expires_at=expires_at)
    db.session.add(record)
    db.session.commit()
    return raw_token


def rotate_refresh_token(raw_token: str):
    """Validates an existing refresh token, revokes it, and issues new tokens.
    Returns (user, new_access_token, new_refresh_token) or (None, None, None).
    """
    token_hash = hashlib.sha256(raw_token.encode("utf-8")).hexdigest()
    record = RefreshToken.query.filter_by(token_hash=token_hash, is_revoked=False).first()

    if not record or record.expires_at < datetime.utcnow():
        return None, None, None

    from models import User  # local import to avoid circular import

    user = User.query.get(record.user_id)
    if not user or not user.is_active:
        return None, None, None

    record.is_revoked = True
    db.session.commit()

    new_access = issue_access_token(user)
    new_refresh = issue_refresh_token(user)
    return user, new_access, new_refresh


def revoke_refresh_token(raw_token: str):
    token_hash = hashlib.sha256(raw_token.encode("utf-8")).hexdigest()
    record = RefreshToken.query.filter_by(token_hash=token_hash).first()
    if record:
        record.is_revoked = True
        db.session.commit()
