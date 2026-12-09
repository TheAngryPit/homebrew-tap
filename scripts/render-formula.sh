#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
name="${1:?usage: scripts/render-formula.sh <formula> <url> <sha256>}"
url="${2:?missing url}"
sha="${3:?missing sha256}"
if [[ ! "$sha" =~ ^[0-9a-f]{64}$ ]]; then
  echo "sha256 must be 64 lowercase hex characters" >&2
  exit 1
fi
if [[ ! "$url" =~ ^https://github\.com/TheAngryPit/[a-z0-9-]+/releases/download/v[0-9]+\.[0-9]+\.[0-9]+/[a-z0-9-]+-[0-9]+\.[0-9]+\.[0-9]+\.tar\.gz$ && ! ( -n "${ALLOW_FILE_URL:-}" && "$url" =~ ^file:///[A-Za-z0-9._/-]+\.tar\.gz$ ) ]]; then
  echo "url must be a TheAngryPit GitHub release asset" >&2
  exit 1
fi
template="$ROOT/templates/$name.rb.in"
[[ -f "$template" ]] || { echo "no template $template" >&2; exit 1; }
sed -e "s|@URL@|$url|" -e "s|@SHA256@|$sha|" "$template" > "$ROOT/Formula/$name.rb"
echo "$ROOT/Formula/$name.rb"
