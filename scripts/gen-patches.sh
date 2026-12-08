#!/usr/bin/env bash
# Regenerate the upstream-delta patches from the *live* system and the local
# upstream clones. Read-only. Deterministic output (timestamps stripped).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOME_DIR="${HOME:-/home/niq}"
PKG_QML=/etc/xdg/quickshell/caelestia
LOC_QML="$HOME_DIR/.config/quickshell/caelestia"

# --- Caelestia Shell user override ------------------------------------------
# Files that differ from the packaged caelestia-shell 2.5.0 tree, plus new files.
MODIFIED=(
  modules/background/Background.qml
  modules/background/DesktopClock.qml
  modules/launcher/Content.qml
  modules/nexus/pages/WallpaperAndStyle.qml
)
ADDED=(
  services/WallfliperBridge.qml
  services/qmldir
)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/a" "$tmp/b"

for rel in "${MODIFIED[@]}"; do
  mkdir -p "$tmp/a/$(dirname "$rel")" "$tmp/b/$(dirname "$rel")"
  cp -a "$PKG_QML/$rel" "$tmp/a/$rel"
  cp -a "$LOC_QML/$rel" "$tmp/b/$rel"
done
for rel in "${ADDED[@]}"; do
  mkdir -p "$tmp/b/$(dirname "$rel")"
  cp -a "$LOC_QML/$rel" "$tmp/b/$rel"
done

out="$REPO/patches/caelestia-shell/0001-niq-local-overrides.patch"
diff -ruN "$tmp/a" "$tmp/b" 2>/dev/null \
  | sed -E "s#^--- $tmp/a/#--- a/#; s#^\+\+\+ $tmp/b/#+++ b/#; s#^diff -ruN $tmp/a/(.*) $tmp/b/(.*)#diff -ruN a/\1 b/\2#; s#^(---|\+\+\+) (a|b)/([^\t]+)\t.*#\1 \2/\3#" \
  > "$out" || true
echo "wrote $out"

# --- Wallfliper -------------------------------------------------------------
WF="$HOME_DIR/wallfliper"
if [[ -d "$WF/.git" ]]; then
  git -C "$WF" diff --no-color -- core/backends/wlroots.py core/integrations.py \
    > "$REPO/patches/wallfliper/0001-caelestia-sync.patch"
  echo "wrote $REPO/patches/wallfliper/0001-caelestia-sync.patch"
else
  echo "SKIP: $WF is not a git checkout" >&2
fi
