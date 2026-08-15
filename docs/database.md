# SkillMatch AI — Database

MySQL 8+. Full DDL: `database/schema.sql`. Development seed data:
`database/seed.sql` (clearly marked, not real users).

## Table groups

**Identity & Auth**
`roles`, `users`, `user_roles`, `otp_verifications`, `refresh_tokens`

**Job Seeker Profile**
`user_profiles`, `skills`, `user_skills`, `education`, `experience`, `resumes`

**Employers**
`companies`, `employers`, `employer_verifications`

**Jobs**
`job_categories`, `jobs`, `job_skills`

**Matching & Activity**
`recommendations`, `applications`, `saved_jobs`

**Safety, Notifications, Chat, Trust & Safety**
`safety_preferences`, `notifications`, `chat_sessions`, `chat_messages`,
`fraud_reports`, `audit_logs`, `activity_logs`

## Key relationships

- `users` 1—1 `user_profiles`, 1—N `user_skills`/`education`/`experience`/`resumes`
- `users` 1—1 `employers` (when the user has the employer role) → N `jobs`
- `employers` N—1 `companies`
- `jobs` N—1 `employers`, N—1 `companies`, N—1 `job_categories`, N—N `skills`
  (via `job_skills`)
- `applications` and `saved_jobs` are join tables between `users` and `jobs`,
  each with a `UNIQUE(user_id, job_id)` constraint to prevent duplicates
- `recommendations` stores the last computed AI match score per (user, job)
  pair, refreshed by `POST /api/recommendations/refresh`

## Design notes

- Every table uses `AUTO_INCREMENT` primary keys, explicit foreign keys with
  `ON DELETE CASCADE`/`SET NULL` as appropriate, and `created_at`/`updated_at`
  timestamps where the data changes over time.
- `jobs.review_status` (`genuine` / `suspicious` / `requires_review`) and
  `jobs.risk_score` are written by the fraud-detection AI at posting time and
  can be overridden by an admin via `PUT /api/admin/jobs/<id>/review`.
- `jobs` has a `FULLTEXT` index on `(title, description, required_skills)` to
  support the keyword search endpoint (`GET /api/jobs?q=...`).
- OTPs are stored **hashed** (`otp_hash`), never in plaintext, with
  `attempts`, `max_attempts`, and `expires_at` enforced server-side
  (`services/otp_service.py`).
- Refresh tokens are stored **hashed** too, with rotation on every refresh
  (`services/token_service.py`) so a leaked old token can't be replayed after
  the legitimate client refreshes.

## Applying the schema

```bash
mysql -u root -p -e "CREATE DATABASE skillmatch_ai;"
mysql -u root -p skillmatch_ai < database/schema.sql
mysql -u root -p skillmatch_ai < database/seed.sql
```
