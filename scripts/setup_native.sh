#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v flutter >/dev/null || {
  echo "Flutter SDK >= 3.47 is required on PATH." >&2
  exit 1
}
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
flutter create --no-pub --platforms=android,ios --project-name mon --org app.momentsmine "$temp/mon"
for name in android ios .metadata; do
  if [[ ! -e "$root/$name" ]]; then
    cp -R "$temp/mon/$name" "$root/$name"
  else
    echo "Preserved existing $name"
  fi
done
cd "$root"
flutter pub get
echo "Native bootstrap complete. Run flutter analyze and flutter test."
