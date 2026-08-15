# SkillMatch AI — API Reference

Base URL (local dev): `http://127.0.0.1:5000/api`

All responses follow:
```json
{ "success": true, "message": "...", "data": { ... } }
```
Errors:
```json
{ "success": false, "message": "...", "errors": { ... } }
```

Authenticated routes require `Authorization: Bearer <access_token>`.

---

## Health

```bash
curl http://127.0.0.1:5000/api/health
```

## Auth

**Request OTP**
```bash
curl -X POST http://127.0.0.1:5000/api/auth/request-otp \
  -H "Content-Type: application/json" \
  -d '{"mobile_number": "9999900001"}'
```

**Verify OTP / Login**
```bash
curl -X POST http://127.0.0.1:5000/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{"mobile_number": "9999900001", "otp": "123456", "role": "job_seeker"}'
```

**Refresh token**
```bash
curl -X POST http://127.0.0.1:5000/api/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refresh_token": "<refresh_token>"}'
```

**Logout**
```bash
curl -X POST http://127.0.0.1:5000/api/auth/logout \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"refresh_token": "<refresh_token>"}'
```

## Profile

```bash
curl http://127.0.0.1:5000/api/profile -H "Authorization: Bearer <token>"

curl -X PUT http://127.0.0.1:5000/api/profile \
  -H "Authorization: Bearer <token>" -H "Content-Type: application/json" \
  -d '{"full_name": "Demo User", "skills": ["Python", "Flutter"]}'
```

## Jobs

```bash
curl "http://127.0.0.1:5000/api/jobs?q=flutter&page=1"

curl http://127.0.0.1:5000/api/jobs/1

curl -X POST http://127.0.0.1:5000/api/jobs \
  -H "Authorization: Bearer <employer_token>" -H "Content-Type: application/json" \
  -d '{"title": "Backend Developer", "description": "...", "required_skills": "Python, Flask"}'

curl "http://127.0.0.1:5000/api/jobs/nearby?lat=13.08&lng=80.27&radius_km=25" \
  -H "Authorization: Bearer <token>"
```

## Recommendations

```bash
curl http://127.0.0.1:5000/api/recommendations -H "Authorization: Bearer <token>"
curl -X POST http://127.0.0.1:5000/api/recommendations/refresh -H "Authorization: Bearer <token>"
```

## Applications

```bash
curl -X POST http://127.0.0.1:5000/api/jobs/1/apply -H "Authorization: Bearer <token>"
curl http://127.0.0.1:5000/api/applications -H "Authorization: Bearer <token>"
```

## Chatbot

```bash
curl -X POST http://127.0.0.1:5000/api/chatbot/message \
  -H "Authorization: Bearer <token>" -H "Content-Type: application/json" \
  -d '{"message": "How do I improve my resume?", "language": "en"}'
```

## Employer

```bash
curl http://127.0.0.1:5000/api/employer/jobs -H "Authorization: Bearer <employer_token>"
curl http://127.0.0.1:5000/api/employer/applications -H "Authorization: Bearer <employer_token>"
```

## Admin

```bash
curl http://127.0.0.1:5000/api/admin/dashboard -H "Authorization: Bearer <admin_token>"
curl -X PUT http://127.0.0.1:5000/api/admin/employers/1/verify \
  -H "Authorization: Bearer <admin_token>" -H "Content-Type: application/json" \
  -d '{"status": "verified"}'
```
