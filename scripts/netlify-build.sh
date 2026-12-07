#!/usr/bin/env bash
set -euo pipefail

API_URL="${API_BASE_URL:-https://beep-jobs-api.onrender.com}"
FLUTTER_DIR="${HOME}/flutter"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -d "${FLUTTER_DIR}" ]; then
    echo "Installing Flutter stable SDK into ${FLUTTER_DIR}..."
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
  fi
  git config --global --add safe.directory "${FLUTTER_DIR}" || true
  export PATH="${FLUTTER_DIR}/bin:${PATH}"
fi

flutter --version
flutter config --enable-web --no-analytics

cd mobile
flutter pub get
flutter build web --release --dart-define="API_BASE_URL=${API_URL}"
