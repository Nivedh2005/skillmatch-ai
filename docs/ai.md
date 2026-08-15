# SkillMatch AI — AI/ML Components

All AI logic lives in `backend/ai/` as plain Python modules with no Flask
dependency, so each is independently testable and swappable.

## 1. Recommendation Engine — `ai/recommender.py`

**Approach:** TF-IDF vectorization + cosine similarity, blended with explicit
numeric scores. Nothing is hardcoded — every score is computed at request
time from the user's actual profile and each job's actual data.

| Component | Method | Weight |
|---|---|---|
| Skills match | TF-IDF cosine similarity (user skills text vs. job required_skills) | 45% |
| Experience match | years-ratio score (0.6) blended with TF-IDF role-relevance (0.4) | 15% |
| Education match | TF-IDF cosine similarity (degree/field vs. required_education) | 15% |
| Location match | Haversine distance decayed linearly to 0 at the user's preferred radius | 25% |

`score_job_for_user()` returns the full breakdown (`skills_score`,
`experience_score`, `education_score`, `location_score`, `match_score`,
`distance_km`), which is what powers the **"Why This Job?"** panel in
`JobDetailScreen`. `rank_jobs_for_user()` sorts all active jobs by
`match_score` descending.

## 2. Fake/Spam Job Detection — `ai/spam_detector.py`

**Approach:** a TF-IDF + Logistic Regression text classifier bootstrapped on
a small labeled dataset (swap in real historical postings in production),
combined with explicit rule-based red flags:

- Requests for sensitive info (OTP, bank password, Aadhaar, CVV, etc.)
- Upfront payment requests (registration fee, security deposit, etc.)
- Unrealistic hiring claims ("100% selection", "no interview", "earn lakhs")
- Salary sanity checks (min > max, salary far above category norms)

`analyze_job()` returns `risk_score` (0–100), `classification` (`genuine` /
`requires_review` / `suspicious`), and human-readable `reasons`. This runs
automatically on every `POST /api/jobs` and the result is shown to the
employer immediately, plus surfaced to admins under flagged jobs.

## 3. Resume Parsing — `ai/resume_parser.py`

Extracts raw text from PDF (`pypdf`) and DOCX (`python-docx`), then matches
against the platform's known `skills` table and simple education/experience
keyword heuristics. Intentionally transparent/explainable rather than a
black-box model — the exact skills/lines matched are shown back to the user
so they can correct anything mis-parsed.

## 4. AI Chatbot — `ai/chatbot.py`

Ships as a bilingual (Tamil/English) rule-based intent matcher — no external
API key needed for local development or demos. `generate_reply(message,
language)` is the single entry point; to plug in an external LLM in
production, keep the same function signature and call out using `AI_API_KEY`
(read from `backend/config.py`), which never leaves the backend.

## Extending with real data

- **Recommender:** works out of the box — the more complete a user's skills/
  education/experience and a job's required_skills/education, the better the
  match quality. No training data needed.
- **Spam detector:** replace `_TRAIN_TEXTS`/`_TRAIN_LABELS` in
  `spam_detector.py` with real historical genuine-vs-fraudulent postings
  once available; retrain is just re-running the module (fit happens at
  import time).
- **Chatbot:** swap the rule-based responder for an LLM call once you have
  an approved provider and API key.
