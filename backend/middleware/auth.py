from functools import wraps
from flask import request, current_app, g
import jwt

from models import User
from utils.responses import fail


def _get_token_from_header():
    auth_header = request.headers.get("Authorization", "")
    if auth_header.startswith("Bearer "):
        return auth_header.split(" ", 1)[1].strip()
    return None


def token_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        token = _get_token_from_header()
        if not token:
            return fail("Authentication token is missing", 401)
        try:
            payload = jwt.decode(
                token, current_app.config["JWT_SECRET_KEY"], algorithms=["HS256"]
            )
        except jwt.ExpiredSignatureError:
            return fail("Token has expired", 401)
        except jwt.InvalidTokenError:
            return fail("Invalid authentication token", 401)

        user = User.query.get(payload.get("user_id"))
        if not user or not user.is_active:
            return fail("User not found or inactive", 401)

        g.current_user = user
        g.current_user_roles = payload.get("roles", [])
        return f(*args, **kwargs)

    return decorated


def roles_required(*allowed_roles):
    def wrapper(f):
        @wraps(f)
        def decorated(*args, **kwargs):
            user_roles = getattr(g, "current_user_roles", [])
            if not any(r in user_roles for r in allowed_roles):
                return fail("You do not have permission to perform this action", 403)
            return f(*args, **kwargs)

        return decorated

    return wrapper
