#!/usr/bin/env bash
# Fail if the repository contains obvious credentials or forbidden files.
# Usage: scripts/secret-scan.sh [--all]
#   default: scan text files under the repository (excluding .git/build/manifest.json)
#   --all:   also scan files that look binary (slower, noisier)
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
ALL=0
[[ "${1:-}" == "--all" ]] && ALL=1

status=0

# 1. Forbidden filenames anywhere in the tree.
while IFS= read -r -d '' f; do
  echo "FORBIDDEN FILE: ${f#./}" >&2
  status=1
done < <(find . -path ./.git -prune -o -type f \
  \( -iname 'id_rsa*' -o -iname 'id_ed25519*' -o -iname '*.pem' -o -iname '*.key' \
     -o -iname '*.nmconnection' -o -iname '.netrc' -o -iname 'credentials' \
     -o -iname '*.p12' -o -iname '*.pfx' \) -print0)

# 2. Content patterns. Keep these specific to real credential shapes.
PATTERNS=(
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  '(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{30,}'
  'github_pat_[A-Za-z0-9_]{30,}'
  'xox[baprs]-[0-9A-Za-z-]{10,}'
  'AKIA[0-9A-Z]{16}'
  'AIza[0-9A-Za-z_-]{35}'
  'sk-[A-Za-z0-9]{32,}'
  'aws_secret_access_key[[:space:]]*=[[:space:]]*[^[:space:]]{16,}'
  '(secret|password|passwd|api[_-]?key|access[_-]?token)[[:space:]]*[:=][[:space:]]*["'"'"'][A-Za-z0-9/+_-]{16,}["'"'"']'
  '://[^/[:space:]:]+:[^/[:space:]]{6,}@'
  'Bearer[[:space:]]+[A-Za-z0-9._-]{24,}'
)

# Build include list of text files.
mapfile -t FILES < <(
  find . -path ./.git -prune -o -path ./build -prune -o -type f \
    ! -name 'manifest.json' -print | sed 's#^\./##'
)

for pat in "${PATTERNS[@]}"; do
  while IFS= read -r hit; do
    echo "SECRET PATTERN ($pat): $hit" >&2
    status=1
  done < <(
    if [[ "$ALL" -eq 1 ]]; then
      grep -rInE -- "$pat" "${FILES[@]}" 2>/dev/null
    else
      grep -rInE -I -- "$pat" "${FILES[@]}" 2>/dev/null
    fi
  )
done

if [[ "$status" -ne 0 ]]; then
  echo "secret-scan: FAILED" >&2
else
  echo "secret-scan: ok"
fi
exit "$status"
