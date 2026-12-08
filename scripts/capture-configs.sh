#!/usr/bin/env bash
# Capture the *selected* live configuration into this repository.
#
# Read-only on the source side: nothing under $HOME, /etc or /usr/share is
# modified. Secrets, credentials, caches, browser/profile data, Wi-Fi profiles,
# machine-id, partition UUIDs and personal media are intentionally NOT captured.
#
# Usage: scripts/capture-configs.sh [--check]
#   --check   fail if any expected source path is missing; do not write
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOME_DIR="${HOME:-/home/niq}"
MODE="capture"
if [[ "${1:-}" == "--check" ]]; then MODE="check"; fi

missing=0

# mkdir: create parent dirs without touching existing content
cpm() {
  local src="$1" dst="$2"
  local out="$REPO/$dst"
  if [[ ! -e "$src" ]]; then
    echo "MISSING: $src" >&2
    missing=1
    return 0
  fi
  if [[ "$MODE" == "check" ]]; then
    echo "ok: $src -> $dst"
    return 0
  fi
  mkdir -p "$(dirname "$out")"
  cp -a "$src" "$out"
  echo "captured: $src -> $dst"
}

echo "== managed config =="
# Hyprland Lua configuration (exclude generated scheme + .bak backups)
cpm "$HOME_DIR/.config/hypr/hyprland.lua"                 configs/managed/hypr/hyprland.lua
cpm "$HOME_DIR/.config/hypr/variables.lua"                configs/managed/hypr/variables.lua
cpm "$HOME_DIR/.config/hypr/utils/json.lua"               configs/managed/hypr/utils/json.lua
cpm "$HOME_DIR/.config/hypr/utils/functions.lua"          configs/managed/hypr/utils/functions.lua
for f in execs keybinds animations input env general misc decoration group gestures rules; do
  cpm "$HOME_DIR/.config/hypr/hyprland/$f.lua"            "configs/managed/hypr/hyprland/$f.lua"
done
# Static default palette (seeds scheme/current.lua on first run)
cpm "$HOME_DIR/.config/hypr/scheme/default.lua"          configs/managed/hypr/scheme/default.lua

# Caelestia user config
cpm "$HOME_DIR/.config/caelestia/shell.json"              configs/managed/caelestia/shell.json
cpm "$HOME_DIR/.config/caelestia/hypr-vars.lua"           configs/managed/caelestia/hypr-vars.lua
cpm "$HOME_DIR/.config/caelestia/hypr-user.lua"           configs/managed/caelestia/hypr-user.lua
cpm "$HOME_DIR/.config/caelestia/user-config.fish"        configs/managed/caelestia/user-config.fish
cpm "$HOME_DIR/.config/caelestia/templates/sddm-theme.conf" configs/managed/caelestia/templates/sddm-theme.conf
# Hardware-specific monitor config: captured here, installed only by the eDP-1 profile
cpm "$HOME_DIR/.config/caelestia/monitors/eDP-1/shell.json" configs/managed/caelestia/monitors/eDP-1/shell.json

# Caelestia Shell local override (only the files that differ from caelestia-shell 2.5.0)
cpm "$HOME_DIR/.config/quickshell/caelestia/modules/background/Background.qml"            configs/managed/quickshell/caelestia/modules/background/Background.qml
cpm "$HOME_DIR/.config/quickshell/caelestia/modules/background/DesktopClock.qml"          configs/managed/quickshell/caelestia/modules/background/DesktopClock.qml
cpm "$HOME_DIR/.config/quickshell/caelestia/modules/launcher/Content.qml"                 configs/managed/quickshell/caelestia/modules/launcher/Content.qml
cpm "$HOME_DIR/.config/quickshell/caelestia/modules/nexus/pages/WallpaperAndStyle.qml"    configs/managed/quickshell/caelestia/modules/nexus/pages/WallpaperAndStyle.qml
cpm "$HOME_DIR/.config/quickshell/caelestia/services/WallfliperBridge.qml"                configs/managed/quickshell/caelestia/services/WallfliperBridge.qml
cpm "$HOME_DIR/.config/quickshell/caelestia/services/qmldir"                              configs/managed/quickshell/caelestia/services/qmldir

# Wallfliper user config (state.json is machine state; captured under generated)
cpm "$HOME_DIR/.config/wallfliper/config.json"            configs/managed/wallfliper/config.json

# Shell / terminal / TUI
cpm "$HOME_DIR/.config/fish/config.fish"                  configs/managed/fish/config.fish
cpm "$HOME_DIR/.config/fish/functions/fish_greeting.fish" configs/managed/fish/functions/fish_greeting.fish
cpm "$HOME_DIR/.config/foot/foot.ini"                     configs/managed/foot/foot.ini
cpm "$HOME_DIR/.config/fastfetch/config.jsonc"            configs/managed/fastfetch/config.jsonc
cpm "$HOME_DIR/.config/btop/btop.conf"                    configs/managed/btop/btop.conf
cpm "$HOME_DIR/.config/micro/settings.json"               configs/managed/micro/settings.json
cpm "$HOME_DIR/.config/Thunar/accels.scm"                 configs/managed/Thunar/accels.scm
cpm "$HOME_DIR/.config/Thunar/thunar-volman.xml"          configs/managed/Thunar/thunar-volman.xml
cpm "$HOME_DIR/.config/Thunar/uca.xml"                    configs/managed/Thunar/uca.xml

echo "== hardware profile: MediaTek MT7902 =="
cpm "/etc/modprobe.d/mt7921e.conf"                        configs/hardware/mt7902/modprobe.d/mt7921e.conf
cpm "/etc/NetworkManager/conf.d/iwd.conf"                 configs/hardware/mt7902/NetworkManager/iwd.conf
cpm "/etc/NetworkManager/conf.d/wifi-powersave.conf"      configs/hardware/mt7902/NetworkManager/wifi-powersave.conf
cpm "$HOME_DIR/.config/systemd/user/wifi-watch.service"   configs/hardware/mt7902/systemd/user/wifi-watch.service
cpm "$HOME_DIR/.local/bin/wifi-watch.sh"                  configs/hardware/mt7902/local-bin/wifi-watch.sh

echo "== personal config (paths are rewritten at apply time) =="
cpm "$HOME_DIR/.config/fish/fish_variables"               configs/personal/fish/fish_variables
cpm "$HOME_DIR/.config/autostart/Throne.desktop"          configs/personal/autostart/Throne.desktop
cpm "$HOME_DIR/.config/mimeapps.list"                     configs/personal/xdg/mimeapps.list
cpm "$HOME_DIR/.config/user-dirs.dirs"                    configs/personal/xdg/user-dirs.dirs

echo "== system integration =="
cpm "/etc/sddm.conf.d/caelestia.conf"                     configs/system/sddm/caelestia.conf
cpm "$HOME_DIR/.local/bin/wallfliper-sddm-sync.py"        configs/system/local-bin/wallfliper-sddm-sync.py
cpm "/usr/local/sbin/wallfliper-sddm-sync"                configs/system/integration/wallfliper-sddm-sync
# The sudoers rule is unreadable without a password; a proposed fragment is
# shipped as configs/system/sddm/sudoers.d/caelestia-wallfliper.fragment.

echo "== generated snapshots (never deployed verbatim) =="
cpm "$HOME_DIR/.config/hypr/scheme/current.lua"           configs/generated/hypr/scheme/current.lua
cpm "$HOME_DIR/.config/hypr/scheme/current.conf"          configs/generated/hypr/scheme/current.conf
cpm "$HOME_DIR/.config/fuzzel/fuzzel.ini"                 configs/generated/fuzzel/fuzzel.ini
cpm "$HOME_DIR/.config/gtk-3.0/gtk.css"                   configs/generated/gtk-3.0/gtk.css
cpm "$HOME_DIR/.config/gtk-3.0/thunar.css"                configs/generated/gtk-3.0/thunar.css
cpm "$HOME_DIR/.config/gtk-4.0/gtk.css"                   configs/generated/gtk-4.0/gtk.css
cpm "$HOME_DIR/.config/qtengine/caelestia.colors"         configs/generated/qtengine/caelestia.colors
cpm "$HOME_DIR/.config/qtengine/config.json"              configs/generated/qtengine/config.json
cpm "$HOME_DIR/.config/wallfliper/state.json"             configs/generated/wallfliper/state.json
cpm "$HOME_DIR/.local/state/caelestia/theme/sddm-theme.conf" configs/generated/caelestia-theme/sddm-theme.conf

if [[ "$missing" -ne 0 ]]; then
  echo "ERROR: one or more expected source paths are missing" >&2
  exit 1
fi
echo "capture complete"
