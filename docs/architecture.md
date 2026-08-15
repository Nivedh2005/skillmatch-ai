# SkillMatch AI — Architecture

```
┌───────────────────────┐
│   Flutter Mobile App  │   Riverpod (state) → Repositories → ApiClient (Dio)
│       Frontend        │   Secure Storage (JWT) · Material 3 UI
└───────────┬───────────┘
            │ REST / JSON over HTTPS (HTTP in local dev)
┌───────────▼───────────┐
│     Flask Backend      │   Blueprints per domain (auth, jobs, profile, ...)
│  Auth · Business Logic │   JWT middleware + role-based access control
│      AI Services       │   ai/recommender.py, ai/spam_detector.py,
│                        │   ai/resume_parser.py, ai/chatbot.py
└───────────┬───────────┘
            │ SQLAlchemy ORM (PyMySQL driver)
┌───────────▼───────────┐
│     MySQL Database     │   25+ normalized tables, FKs + indexes
└───────────────────────┘
```

## Layering (Frontend)

```
Widget (UI)
   ↓ reads/calls
Riverpod Provider / StateNotifier   (providers/*.dart)
   ↓ calls
Repository                          (repositories/*.dart)
   ↓ calls
ApiClient (Dio)                     (core/network/api_client.dart)
   ↓ HTTP
Flask REST API
```

No widget talks to Dio or SQL directly — every screen reads a provider, every
provider delegates to a repository, every repository is the only place that
knows the API's JSON shape. This keeps UI code free of networking/parsing
logic and makes each layer independently testable.

## Layering (Backend)

```
routes/*.py        — HTTP request/response only, thin controllers
  ↓
services/*.py       — OTP issuance, JWT issuance/rotation
ai/*.py             — recommendation, fraud detection, resume parsing, chatbot
  ↓
models/__init__.py  — SQLAlchemy models (one class per table)
  ↓
MySQL
```

`middleware/auth.py` provides `@token_required` and `@roles_required(...)`
decorators used by any route that needs authentication/authorization.

## Request lifecycle example: AI Recommendations

1. Flutter `RecommendationsScreen` calls `JobRepository.getRecommendations()`.
2. Repository calls `GET /api/recommendations` via `ApiClient` (JWT attached
   automatically by a Dio interceptor).
3. Flask's `@token_required` decorator validates the JWT and loads the user.
4. `recommendation_routes.py` builds a `user_profile` dict (skills, education,
   experience, location, preferences) from the DB.
5. `ai/recommender.py` runs TF-IDF vectorization + cosine similarity between
   the user's text and each active job's required_skills/education, blends in
   an experience-years score and a haversine-distance location score, and
   returns a ranked list with a full score breakdown.
6. Scores are persisted to the `recommendations` table and returned as JSON.
7. Flutter renders each job as a `JobCard` with a match-score badge, and the
   `JobDetailScreen` shows the full "Why This Job?" breakdown.

## Why this structure

- **Single API configuration point** (`api_config.dart`) avoids hardcoded
  URLs scattered through the app — see also `docs/setup.md`.
- **Blueprints per domain** keep Flask routes small and let each module
  (jobs, auth, admin, ...) evolve independently.
- **AI modules are pure functions/services**, not tied to Flask request
  objects, so they're unit-testable in isolation (see `backend/tests/`).
