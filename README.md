# Beep Jobs

A fresher-friendly Job Feed application consisting of a Python standard-library REST API (`jobfeed/`) and a mobile-first Flutter client (`mobile/`).

## Project Structure

- `jobfeed/` — Job cleaning, deduplication, search logic (`feed.py`), and HTTP server (`server.py`)
- `data/jobs.json` — Sample dataset of 325 job postings
- `tests/test_feed.py` — Backend unit tests
- `mobile/` — Flutter mobile & web application (models, API client, state controller, responsive UI, tests)
- `NOTES.md` — Implementation notes for the backend fixes and API

## Setup

### Prerequisites
- Python 3.11+ (with `pytest` for running backend tests)
- Flutter SDK 3.x / Dart 3.x

### Install Python test runner
```bash
pip install pytest
```

## Backend API

Run from the repository root:

```bash
python -m jobfeed.server
```

The API listens on `http://0.0.0.0:8000` (accessible locally at `http://127.0.0.1:8000`).

Example request:
```text
GET http://127.0.0.1:8000/jobs?city=Pune&q=analyst
```

Query parameters:
- `city` (optional) — Normalized city filter (e.g., `Bengaluru`, `Pune`, `Remote`)
- `q` (optional) — Case-insensitive job title substring filter
- `fresher_only` (optional, default `true`) — Pass `fresher_only=false` to include all experience levels

Results are JSON arrays sorted by `posted_on` newest first.

## Flutter App (`mobile/`)

1. Start the backend API from the repository root:
   ```bash
   python -m jobfeed.server
   ```

2. Install dependencies and run the Flutter app from `mobile/`:
   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```

### Configuring the API Base URL
- **Android emulator:** defaults to `http://10.0.2.2:8000`
- **Flutter Web / desktop / iOS simulator:** defaults to `http://127.0.0.1:8000`
- **Physical device (LAN):** pass `--dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000` or tap the top-right settings button in the app and select **Physical Device (LAN)**
- **Flutter Web local dev (CORS):** since the minimal Python `server.py` does not emit CORS headers, launch Chrome with:
  ```bash
  flutter run -d chrome --web-browser-flag "--disable-web-security"
  ```

## Running Tests

### Backend Tests
```bash
python -m pytest -q
```

### Flutter Analysis & Tests
```bash
cd mobile
flutter analyze
flutter test
```

## Deployment

### Backend API
1. Deploy the repository root (`jobfeed/` and `data/jobs.json`) to a Python 3.11+ host (e.g., Render, Railway, Fly.io, or a VPS).
2. Start the server with `python -m jobfeed.server` (listens on `0.0.0.0:8000`).
3. Place a reverse proxy (such as Nginx or Caddy) in front of port `8000` for HTTPS termination and CORS headers if hosting a separate Flutter Web origin.

### Flutter Android Release APK
```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<your-api-domain>
```
Output: `mobile/build/app/outputs/flutter-apk/app-release.apk`.

### Flutter Web Build
```bash
cd mobile
flutter build web --release --dart-define=API_BASE_URL=https://<your-api-domain>
```
Deploy the generated `mobile/build/web/` directory to any static host (Vercel, Netlify, Cloudflare Pages, or GitHub Pages).
