# SkillMatch AI

**AI-Powered Secure and Personalized Job Recommendation Platform**

SkillMatch AI connects job seekers with genuine employment opportunities using
real AI-driven skill matching, location-aware recommendations, employer
verification, and automated fake-job detection — with first-class support for
Tamil and English, rural job seekers, and women's safety preferences.

```
Flutter Mobile App  →  REST API (Dio)  →  Flask Backend  →  MySQL Database
                                              ↓
                                  AI/ML: TF-IDF + Cosine Similarity
                                  (recommendations) · TF-IDF + Logistic
                                  Regression (fraud detection)
```

---

## 1. Project Overview

SkillMatch AI is a full-stack mobile job platform built for demonstration,
real-time testing, and future production deployment. It has three user
roles — **Job Seeker**, **Employer**, and **Admin** — each with a dedicated
dashboard, all backed by one Flask API and one MySQL database.

## 2. Features

- OTP + JWT passwordless authentication (with a documented development mode)
- Role-based access control (job seeker / employer / admin)
- Profile, skills, education, experience, resume upload & parsing
- **Real AI job recommendations** — TF-IDF + cosine similarity, blended with
  experience, education, and location scoring (nothing hardcoded)
- **Real fraud/spam job detection** — TF-IDF + Logistic Regression classifier
  plus rule-based checks (payment requests, sensitive-info requests,
  unrealistic salary/claims)
- Location-based "nearby jobs" using GPS + Google Maps
- Women's safety preferences (verified-employer priority, travel distance)
- Rural-friendly design (simple UI, Tamil support)
- Bilingual (Tamil/English) AI chatbot for career/job questions
- Application tracking with status timeline
- Employer dashboard: post jobs, manage postings, view applicants
- Admin dashboard: verify employers, review flagged jobs, fraud reports

## 3. Technology Stack

| Layer | Stack |
|---|---|
| Frontend | Flutter, Dart, Material 3, Riverpod, Dio |
| Backend | Python 3, Flask, SQLAlchemy, PyMySQL, JWT |
| Database | MySQL 8+ |
| AI/ML | scikit-learn (TF-IDF, Cosine Similarity, Logistic Regression) |

## 4. Requirements

- Flutter SDK 3.3+ and Dart 3.3+
- Python 3.10+
- MySQL 8+
- Android Studio / Xcode (for emulators) or a physical Android device
- (Optional) Google Maps API key, Firebase project

## 5. Installation

```
git clone <your-repo-url> skillmatch_ai
cd skillmatch_ai
```

## 6. MySQL Setup

```sql
CREATE DATABASE skillmatch_ai;
```

```
mysql -u root -p skillmatch_ai < database/schema.sql
mysql -u root -p skillmatch_ai < database/seed.sql
```

`seed.sql` inserts **development-only** demo accounts (job seeker, employer,
admin) and a handful of demo jobs — clearly not real users.

## 7. Backend Setup

```
cd backend
python -m venv venv

# Windows
venv\Scripts\activate
# Linux/macOS
source venv/bin/activate

pip install -r requirements.txt
cp .env.example .env     # then edit .env with your MySQL credentials
python app.py
```

Backend runs at `http://127.0.0.1:5000`.
Health check: `http://127.0.0.1:5000/api/health`

## 8. Flutter Setup

```
cd frontend
flutter pub get
flutter doctor
flutter run
```

## 9. Environment Configuration

All backend secrets live in `backend/.env` (never committed — see
`.gitignore`). Copy `backend/.env.example` and fill in real values for
production. Key variables:

- `SECRET_KEY`, `JWT_SECRET_KEY` — set strong random values in production
- `MYSQL_*` — your database connection
- `DEV_OTP_MODE` — `true` returns the OTP in the API response for local
  testing; **must be `false` in production**, with a real `OTP_PROVIDER`
  wired into `backend/services/otp_service.py`
- `GOOGLE_MAPS_API_KEY`, `AI_API_KEY`, `FIREBASE_PROJECT_ID` — third-party
  integrations (see sections 10–11 below)

## 10. Google Maps Setup

1. Create an API key in Google Cloud Console with **Maps SDK for Android**
   (and iOS, if targeting iOS) enabled.
2. Add it to `frontend/android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_KEY_HERE"/>
   ```
3. **Never** commit the key or place it in backend source — keep it in your
   local Android config only (or inject via CI secrets for production
   builds).

## 11. Firebase Setup (push notifications)

1. Create a Firebase project at console.firebase.google.com.
2. Add an Android app with your package name; download `google-services.json`
   into `frontend/android/app/` (this file is git-ignored — never commit it).
3. Run `flutterfire configure` or manually wire `firebase_core` initialization
   in `main.dart`.
4. The app **compiles and runs without Firebase configured** — push
   notifications simply won't fire until it's set up. This is intentional
   development behavior, not a bug.

## 12. AI Configuration

- The **recommendation engine** (`backend/ai/recommender.py`) and **spam
  detector** (`backend/ai/spam_detector.py`) run entirely locally with
  scikit-learn — no external API key required.
- The **chatbot** (`backend/ai/chatbot.py`) ships with a rule-based bilingual
  responder that needs no key. To use an external LLM instead, set
  `AI_API_KEY` in `.env` and replace the body of `generate_reply()` — the
  key stays server-side and is never sent to Flutter.

## 13. OTP Configuration

- Development: `DEV_OTP_MODE=true` — OTP is logged server-side and returned
  in the `/api/auth/request-otp` response so you can test without SMS.
- Production: set `DEV_OTP_MODE=false` and implement your `OTP_PROVIDER`
  integration inside `backend/services/otp_service.py` (the function
  signature is already in place).

## 14. API Configuration

Flutter's API base URL is configured in **one place**:
`frontend/lib/core/network/api_config.dart`.

- Android emulator (default): `http://10.0.2.2:5000/api`
- iOS simulator: `http://127.0.0.1:5000/api`
- Physical device: set `useEmulator = false` and replace
  `physicalDeviceBaseUrl` with your computer's LAN IP, e.g.
  `http://192.168.1.42:5000/api`. Your phone and computer must be on the
  same Wi-Fi network.

## 15. Running the Project (full flow)

1. Start MySQL and confirm `skillmatch_ai` database exists with schema+seed loaded.
2. `cd backend && python app.py` → confirm `http://127.0.0.1:5000/api/health` returns success.
3. `cd frontend && flutter run` → app should reach splash → onboarding → login.
4. Log in with a seed number, e.g. `9999900001` (job seeker), `9999900002`
   (employer), or `9999900003` (admin). With `DEV_OTP_MODE=true`, the OTP
   is shown directly in the app via a snackbar.

## 16. Testing

- Backend: `cd backend && python -m pytest tests/`
- Flutter: `cd frontend && flutter test`

(Add test cases under `backend/tests/` and `frontend/test/` as you extend
each module — the folders are already scaffolded.)

## 17. Troubleshooting

| Problem | Fix |
|---|---|
| `flutter pub get` fails | Run `flutter doctor`, ensure Flutter SDK ≥ 3.3, delete `pubspec.lock` and retry |
| Gradle build failure | Ensure Android SDK/Gradle versions match `flutter doctor` output; `cd frontend/android && ./gradlew clean` |
| MySQL connection failure | Check `MYSQL_HOST/PORT/USER/PASSWORD` in `.env`, confirm MySQL service is running |
| Flask fails to start | Check `.env` exists (copied from `.env.example`), check Python version, re-run `pip install -r requirements.txt` |
| CORS errors in Flutter | Confirm `CORS_ORIGINS` in `.env` allows your client origin (`*` for dev) |
| API unreachable from emulator | Use `10.0.2.2`, not `localhost`, on Android emulator |
| API unreachable from physical device | Set `useEmulator = false` and use your computer's LAN IP in `api_config.dart`; disable VPN; same Wi-Fi network |
| Google Maps blank/grey | Confirm API key is in `AndroidManifest.xml` and Maps SDK is enabled in Cloud Console |
| Firebase errors on build | Confirm `google-services.json` is present, or skip Firebase features entirely for local dev |
| Missing env vars | Compare your `.env` against `.env.example` — every key must exist |
| JWT "invalid token" errors | Confirm `JWT_SECRET_KEY` hasn't changed between issuing and verifying (e.g. after restarting with a new random key) |

## 18. Project Architecture

See `docs/architecture.md`, `docs/api.md`, `docs/database.md`,
`docs/ai.md`, and `docs/security.md` for deeper documentation of each layer.

---

### Development data disclaimer

All accounts and jobs in `database/seed.sql` are clearly marked development
data. They are not real users, employers, or job postings, and must not be
treated as such in any deployed environment.
