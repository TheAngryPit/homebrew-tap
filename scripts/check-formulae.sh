#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TAP="${TAP:-theangrypit/tap}"
shopt -s nullglob
formulae=("$ROOT"/Formula/*.rb)
if (( ${#formulae[@]} == 0 )); then
  echo "no formulae yet"
  exit 0
fi
brew style "${formulae[@]}"
brew tap --custom-remote "$TAP" "$ROOT"
brew trust --tap "$TAP" 2>/dev/null || true
for file in "${formulae[@]}"; do
  name="$(basename "$file" .rb)"
  brew audit --strict --online "$TAP/$name"
  brew install --build-from-source "$TAP/$name"
  brew test "$TAP/$name"
done
