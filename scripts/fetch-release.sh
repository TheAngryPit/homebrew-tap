#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
name="${1:?usage: scripts/fetch-release.sh <formula> <tag>}"
tag="${2:?missing tag}"
if [[ ! "$name" =~ ^[a-z0-9-]+$ ]]; then
  echo "formula name must be lowercase letters, digits and -" >&2
  exit 1
fi
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "tag must look like v1.2.3" >&2
  exit 1
fi
repo="TheAngryPit/$name"
version="${tag#v}"
asset="$name-$version.tar.gz"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
gh release download "$tag" --repo "$repo" --dir "$work" --pattern "$asset" --pattern SHA256SUMS
gh attestation verify "$work/$asset" --repo "$repo" --signer-workflow "$repo/.github/workflows/release.yml" --source-ref "refs/tags/$tag" --deny-self-hosted-runners
expected="$(awk -v f="$asset" '$2 == f || $2 == "*"f {print $1}' "$work/SHA256SUMS")"
actual="$(shasum -a 256 "$work/$asset" | awk '{print $1}')"
if [[ -z "$expected" || "$expected" != "$actual" ]]; then
  echo "checksum of $asset does not match SHA256SUMS" >&2
  exit 1
fi
"$ROOT/scripts/render-formula.sh" "$name" "https://github.com/$repo/releases/download/$tag/$asset" "$actual"
