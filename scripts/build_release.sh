#!/usr/bin/env bash
# Builds a signed, obfuscated Android App Bundle (.aab) for Google Play.
# Usage: ./scripts/build_release.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f android/key.properties ]]; then
  echo "android/key.properties not found." >&2
  echo "Copy android/key.properties.example to android/key.properties and fill in your upload keystore." >&2
  exit 1
fi

step() { printf '\n==> %s\n' "$1"; }

step "Flutter version";      flutter --version
step "Get packages";         flutter pub get
step "Static analysis";      flutter analyze
step "Unit & widget tests";  flutter test
step "Build App Bundle"
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

printf '\nDone.\nAAB:     build/app/outputs/bundle/release/app-release.aab\nSymbols: build/symbols\n'
