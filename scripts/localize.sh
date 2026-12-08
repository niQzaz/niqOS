#!/usr/bin/env bash
# Produce a copy of the deployable configuration with /home/niq rewritten to a
# target home directory. The repository itself is never modified.
#
# Usage: scripts/localize.sh <target-home> [output-dir]
#   target-home : absolute path, e.g. /home/alice
#   output-dir  : default build/localized
#
# Everything under configs/generated/ is a historical snapshot and is copied
# verbatim (it is never deployed).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_HOME="/home/niq"

TARGET_HOME="${1:-}"
OUT="${2:-$REPO/build/localized}"
if [[ -z "$TARGET_HOME" || "${TARGET_HOME:0:1}" != "/" ]]; then
  echo "usage: $0 <absolute-target-home> [output-dir]" >&2
  exit 2
fi
TARGET_HOME="${TARGET_HOME%/}"

# escape sed replacement delimiter characters
esc_target=$(printf '%s' "$TARGET_HOME" | sed -e 's/[#&]/\\&/g')

rm -rf "$OUT"
mkdir -p "$OUT"

# Copy the deployable trees verbatim first.
for sub in configs/managed configs/personal configs/system/local-bin configs/system/integration; do
  mkdir -p "$OUT/$(dirname "$sub")"
  cp -a "$REPO/$sub" "$OUT/$sub"
done

# Rewrite absolute home paths in place (within the output copy only).
find "$OUT/configs" -type f -print0 | while IFS= read -r -d '' f; do
  if grep -Iq . "$f" 2>/dev/null && grep -q "$SRC_HOME" "$f"; then
    sed -i "s#${SRC_HOME}#${esc_target}#g" "$f"
  fi
done

leftover=$(grep -rln "$SRC_HOME" "$OUT/configs" || true)
if [[ -n "$leftover" ]]; then
  echo "ERROR: unlocalized $SRC_HOME references remain:" >&2
  echo "$leftover" >&2
  exit 1
fi

echo "localized config written to $OUT (home: $TARGET_HOME)"
