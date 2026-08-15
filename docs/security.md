# SkillMatch AI — Security

## Authentication

- **Passwordless OTP** login (`backend/services/otp_service.py`): OTPs are
  6 digits by default, **stored hashed** (SHA-256) — never in plaintext —
  with `expires_at` (5 min default) and `max_attempts` (5 default) enforced
  server-side per request.
- **`DEV_OTP_MODE`**: when `true`, the generated OTP is echoed back in the
  `/api/auth/request-otp` response and logged, clearly labeled as
  development-only, so the app is testable without an SMS provider. **Must
  be `false` in production**, with a real `OTP_PROVIDER` integration added to
  `otp_service.py` (the integration point is already isolated there).
- **JWT access tokens** (`services/token_service.py`): short-lived
  (`JWT_ACCESS_TOKEN_EXPIRES`, 60 min default), signed with `JWT_SECRET_KEY`.
- **Refresh tokens**: long-lived, **stored hashed**, and **rotated** on every
  use (`rotate_refresh_token`) — the old token is revoked the moment a new
  pair is issued, limiting the blast radius of a leaked refresh token.
- **Logout** revokes the specific refresh token passed in.

## Authorization

- `middleware/auth.py` provides `@token_required` (validates the JWT, loads
  the user, attaches to `g.current_user`) and `@roles_required(*roles)`
  (checks the JWT's embedded role claims). Every employer/admin route is
  wrapped with the appropriate role check — see `routes/employer_routes.py`
  and `routes/admin_routes.py`.

## Input validation & injection prevention

- Mobile numbers are validated against a strict regex
  (`utils/validators.py`) before any OTP is generated.
- All database access goes through SQLAlchemy's ORM/parameterized queries —
  no raw string-interpolated SQL anywhere in the codebase, so standard SQL
  injection vectors are closed by construction.
- File uploads (`routes/resume_routes.py`) validate extension
  (`ALLOWED_RESUME_EXTENSIONS`), enforce `MAX_CONTENT_LENGTH`, and write to a
  server-controlled path with a generated filename (never the user-supplied
  name) to avoid path traversal.

## Secrets management

- All secrets (`SECRET_KEY`, `JWT_SECRET_KEY`, `MYSQL_PASSWORD`,
  `GOOGLE_MAPS_API_KEY`, `AI_API_KEY`, `OTP_API_KEY`) are read from
  environment variables via `python-dotenv` — never hardcoded in source.
- `backend/.env` is git-ignored (`.gitignore`); only `.env.example` (with
  empty/placeholder values) is committed.
- The Google Maps key used by Flutter lives in Android's
  `AndroidManifest.xml` (native config), **not** in Dart source or the Flask
  backend — see `docs/setup.md` §Google Maps.
- `AI_API_KEY` (if an external LLM is wired into the chatbot) is read
  server-side only in `ai/chatbot.py`; it is never sent to or readable by the
  Flutter client.

## CORS, error handling, rate limiting

- CORS is scoped to `/api/*` with an explicit `CORS_ORIGINS` env var (`*`
  only for local development — restrict this in production).
- Global error handlers (`app.py`) return consistent, non-leaky JSON error
  bodies for 404/405/413/500 — stack traces are logged server-side
  (`app.logger.exception`) but never returned to the client.
- OTP attempts are capped (`max_attempts`) per verification record, which
  doubles as basic rate limiting against OTP brute-forcing; add a
  reverse-proxy or Flask-Limiter based IP rate limit in front of
  `/api/auth/*` before production deployment.

## Audit & activity logging

- `audit_logs` and `activity_logs` tables exist in the schema for recording
  security-relevant and general user actions respectively — wire up writes
  to these tables at the specific action points your deployment needs to
  track (e.g. employer verification decisions, admin job reviews).

## What's intentionally NOT claimed

- Verified-employer status reflects **document review by admins**, not a
  guarantee of workplace or commute safety — this is stated explicitly in
  the `/api/safety/jobs` response and should stay that way in any UI copy.
- The fraud detector reduces but does not eliminate spam/fake postings;
  flagged jobs still route to human admin review rather than auto-rejection.
