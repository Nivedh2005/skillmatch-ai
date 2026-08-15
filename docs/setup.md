# SkillMatch AI — Setup Quick Reference

Full walkthrough lives in the root `README.md`. This page is a condensed
checklist plus the exact commands.

## 1. Database

```bash
mysql -u root -p -e "CREATE DATABASE skillmatch_ai;"
mysql -u root -p skillmatch_ai < database/schema.sql
mysql -u root -p skillmatch_ai < database/seed.sql
```

## 2. Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # edit MYSQL_* to match your local setup
python app.py                   # → http://127.0.0.1:5000
```

Verify: `curl http://127.0.0.1:5000/api/health`

## 3. Frontend

```bash
cd frontend
flutter pub get
flutter doctor                  # fix any red ✗ before continuing
flutter run
```

API base URL is set in **one file**: `frontend/lib/core/network/api_config.dart`.

| Target | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:5000/api` (default) |
| iOS simulator | `http://127.0.0.1:5000/api` |
| Physical device | your computer's LAN IP, e.g. `http://192.168.1.42:5000/api` (set `useEmulator = false`) |

## 4. First login (development)

With `DEV_OTP_MODE=true` (default), request an OTP and it's returned in the
API response / shown in a Flutter snackbar — no SMS provider needed.

Seed accounts (see `database/seed.sql`, development-only):

| Mobile | Role |
|---|---|
| 9999900001 | Job Seeker |
| 9999900002 | Employer |
| 9999900003 | Admin |

## 5. Android permissions & Google Maps

`frontend/android/app/src/main/AndroidManifest.xml` needs:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<application>
    <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_GOOGLE_MAPS_KEY"/>
</application>
```

Only request the permissions actually used — don't add extras "just in case".

## 6. Firebase (optional, for push notifications)

1. Create a project at console.firebase.google.com.
2. Add an Android app, download `google-services.json` into
   `frontend/android/app/` (git-ignored, never commit it).
3. Run `flutterfire configure` or wire `Firebase.initializeApp()` manually in
   `main.dart`.
4. The app runs fine without this step — notifications just won't fire.

See `docs/architecture.md`, `docs/database.md`, `docs/ai.md`, and
`docs/security.md` for deeper detail on each layer, and `docs/api.md` for
curl examples of every endpoint.
