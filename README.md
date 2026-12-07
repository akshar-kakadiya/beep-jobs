# Beep Jobs

A fresher-friendly Job Feed application consisting of a Python standard-library REST API (`jobfeed/`) and a mobile-first Flutter client (`mobile/`).

## Project Structure

- `jobfeed/` — Job cleaning, deduplication, search logic (`feed.py`), and HTTP server (`server.py`)
- `data/jobs.json` — Sample dataset of 325 job postings
- `tests/test_feed.py` — Backend unit tests
- `mobile/` — Flutter mobile & web application (models, API client, state controller, responsive UI, tests)
- `render.yaml` — Render Blueprint configuration for deploying the Python API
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

The API reads `PORT` from the environment (default `8000`), binds to `0.0.0.0`, and includes CORS headers for `GET` and `OPTIONS` requests.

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
- **Production builds (`--dart-define`):** pass `--dart-define=API_BASE_URL=https://<your-api-domain>` (required for production Flutter Web builds, which do not fall back to `localhost`).
- **Android emulator (dev):** defaults to `http://10.0.2.2:8000`
- **Flutter Web / desktop / iOS simulator (dev):** defaults to `http://127.0.0.1:8000`
- **Physical device (LAN):** pass `--dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000` or tap the top-right settings button in the app and select **Physical Device (LAN)**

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

### 1. Deploy Backend API to Render (`render.yaml`)
The repository includes [render.yaml](render.yaml) configured for a Render Python Web Service:
- **Runtime:** Python 3.11.9
- **Build command:** verifies `jobfeed` and `data/jobs.json` load cleanly
- **Start command:** `python -m jobfeed.server` (binds `0.0.0.0:$PORT` with CORS enabled for `GET` and `OPTIONS`)
- **Health check:** `GET /jobs`

Steps:
1. Push this repository to GitHub.
2. In Render, choose **New + → Blueprint** (or **New Web Service**) and connect the repository.
3. Deploy — Render automatically supplies `PORT` and exposes your API URL (e.g. `https://beep-jobs-api.onrender.com`).

### 2. Deploy Flutter Web on Netlify (`netlify.toml`)
The repository includes [netlify.toml](netlify.toml) and [scripts/netlify-build.sh](scripts/netlify-build.sh) configured for Netlify:
- **Build command:** `bash scripts/netlify-build.sh` (installs/uses Flutter `stable` SDK and runs `flutter build web --release --dart-define=API_BASE_URL=https://beep-jobs-api.onrender.com`)
- **Publish directory:** `mobile/build/web`
- **SPA routing:** `/* -> /index.html` (`200` rewrite in `netlify.toml`)

Steps:
1. In Netlify, choose **Add new site → Import an existing project** and connect the GitHub repository.
2. Netlify automatically detects `netlify.toml` (override `API_BASE_URL` in Site Environment Variables if needed).
3. Deploy — Netlify builds `mobile/build/web` and serves the app pointing to `https://beep-jobs-api.onrender.com`.

Manual local release build:
```bash
cd mobile
flutter build web --release --dart-define=API_BASE_URL=https://beep-jobs-api.onrender.com
```

### 3. Build Flutter Android Release APK
```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://beep-jobs-api.onrender.com
```
Output: `mobile/build/app/outputs/flutter-apk/app-release.apk`.
