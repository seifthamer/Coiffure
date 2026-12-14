#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

flutter build apk --release \
  --dart-define=API_URL=https://dares-pacify-importer.ngrok-free.dev \
  --dart-define=APP_ENV=demo

mkdir -p dist
cp -f build/app/outputs/flutter-apk/app-release.apk dist/super_barber_demo.apk
echo "Demo APK written to $(pwd)/dist/super_barber_demo.apk"
