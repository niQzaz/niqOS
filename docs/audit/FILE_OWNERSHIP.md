# File Ownership and Deployment Map

Legend for **Repo** column: `managed`, `hardware`, `personal`, `system`,
`generated` - the directory under `configs/`. **Deploy** is the intended live
path when the installer is implemented. Source modes are recorded; the manifest
(`manifest/manifest.json`) carries the authoritative sha256 + mode.

## User configuration (managed)

| Live path | Repo | Deploy | Mode | Owner / notes |
| --- | --- | --- | --- | --- |
| `~/.config/hypr/hyprland.lua` | managed/hypr | same | 644 | dots base; seeds scheme + user configs |
| `~/.config/hypr/variables.lua` | managed/hypr | same | 644 | dots base |
| `~/.config/hypr/utils/json.lua` | managed/hypr | same | 644 | dots base |
| `~/.config/hypr/utils/functions.lua` | managed/hypr | same | 644 | dots base |
| `~/.config/hypr/hyprland/*.lua` (11 files) | managed/hypr | same | 644 | dots base + local mods (keybinds, animations, execs, input) |
| `~/.config/hypr/scheme/default.lua` | managed/hypr | same | 644 | static seed (equals dots) |
| `~/.config/caelestia/shell.json` | managed/caelestia | same | 644 | wallpaper painting disabled |
| `~/.config/caelestia/hypr-vars.lua` | managed/caelestia | same | 644 | empty overrides |
| `~/.config/caelestia/hypr-user.lua` | managed/caelestia | same | 644 | us/ru layout |
| `~/.config/caelestia/user-config.fish` | managed/caelestia | same | 644 | empty |
| `~/.config/caelestia/templates/sddm-theme.conf` | managed/caelestia | same | 644 | identical to theme template |
| `~/.config/caelestia/monitors/eDP-1/shell.json` | managed/caelestia | same | 644 | hardware-specific (eDP-1) |
| `~/.config/quickshell/caelestia/modules/background/Background.qml` | managed/quickshell | same (patched base) | 644 | local mod |
| `~/.config/quickshell/caelestia/modules/background/DesktopClock.qml` | managed/quickshell | same (patched base) | 644 | local redesign, uses Anurati |
| `~/.config/quickshell/caelestia/modules/launcher/Content.qml` | managed/quickshell | same (patched base) | 644 | launches Wallfliper |
| `~/.config/quickshell/caelestia/modules/nexus/pages/WallpaperAndStyle.qml` | managed/quickshell | same (patched base) | 644 | WallfliperBridge page |
| `~/.config/quickshell/caelestia/services/WallfliperBridge.qml` | managed/quickshell | same | 644 | new singleton |
| `~/.config/quickshell/caelestia/services/qmldir` | managed/quickshell | same | 644 | new module manifest |
| `~/.config/wallfliper/config.json` | managed/wallfliper | same | 644 | wallpaper dir + transition |
| `~/.config/fish/config.fish` | managed/fish | same | 644 | starship/direnv/zoxide/eza |
| `~/.config/fish/functions/fish_greeting.fish` | managed/fish | same | 644 | greeting |
| `~/.config/foot/foot.ini` | managed/foot | same | 644 | JetBrains Mono 12, alpha .78 |
| `~/.config/fastfetch/config.jsonc` | managed/fastfetch | same | 644 | logo auto (differs from dots) |
| `~/.config/btop/btop.conf` | managed/btop | same | 644 | |
| `~/.config/micro/settings.json` | managed/micro | same | 644 | |
| `~/.config/Thunar/accels.scm` | managed/Thunar | same | 644 | rewritten by Thunar |
| `~/.config/Thunar/thunar-volman.xml` | managed/Thunar | same | 644 | |
| `~/.config/Thunar/uca.xml` | managed/Thunar | same | 644 | |

Not captured (matches dots and not user-modified): `~/.config/starship.toml`
(identical to dots), `~/.config/btop` themes dir, `micro/{bindings,buffers}`
(editor state).

## Hardware profile (MediaTek MT7902 / AMD)

| Live path | Repo | Deploy | Mode |
| --- | --- | --- | --- |
| `/etc/modprobe.d/mt7921e.conf` | hardware/mt7902 | same | 644 |
| `/etc/NetworkManager/conf.d/iwd.conf` | hardware/mt7902 | same | 644 |
| `/etc/NetworkManager/conf.d/wifi-powersave.conf` | hardware/mt7902 | same | 644 |
| `~/.config/systemd/user/wifi-watch.service` | hardware/mt7902 | same | 644 |
| `~/.local/bin/wifi-watch.sh` | hardware/mt7902 | same | 700 |

AMD GPU packages: `profiles/hardware-amd.txt`. No AMD-specific config file was
found beyond packages.

## Personal (localized, not transplanted verbatim)

| Live path | Repo | Deploy | Mode | Note |
| --- | --- | --- | --- | --- |
| `~/.config/fish/fish_variables` | personal/fish | same | 600 | Android SDK, npm, ROCm paths |
| `~/.config/autostart/Throne.desktop` | personal/autostart | same | 644 | Throne tray autostart |
| `~/.config/mimeapps.list` | personal/xdg | same | 644 | default apps |
| `~/.config/user-dirs.dirs` | personal/xdg | same | 600 | XDG dirs |

## System integration (privileged)

| Live path | Repo | Deploy | Mode | Note |
| --- | --- | --- | --- | --- |
| `/etc/sddm.conf.d/caelestia.conf` | system/sddm | same | 644 | greeter env + theme |
| `/usr/local/sbin/wallfliper-sddm-sync` | system/integration | same | 755 | root wallpaper sync |
| `~/.local/bin/wallfliper-sddm-sync.py` | system/local-bin | same | 755 | identical copy (dev) |
| `/etc/sudoers` rule (not readable) | system/sddm/sudoers.d/*.fragment | `/etc/sudoers.d/` | 440 | proposed; source unconfirmed |

The manual SDDM theme tree `/usr/share/sddm/themes/caelestia` is **not** copied
into this repository (large asset tree, sourced from the pinned upstream). The
installer will fetch/copy it and sync the wallpaper. `theme.conf` is generated
and intentionally excluded from version control; use the template.

## Generated snapshots (never deployed verbatim)

| Live path | Repo | Why captured |
| --- | --- | --- |
| `~/.config/hypr/scheme/current.lua` | generated/hypr | colour scheme at audit time |
| `~/.config/hypr/scheme/current.conf` | generated/hypr | Hyprland colour snapshot |
| `~/.config/fuzzel/fuzzel.ini` | generated/fuzzel | generated; has duplicate `[colors]` |
| `~/.config/gtk-3.0/gtk.css`, `thunar.css` | generated/gtk-3.0 | generated colours |
| `~/.config/gtk-4.0/gtk.css` | generated/gtk-4.0 | generated colours |
| `~/.config/qtengine/caelestia.colors`, `config.json` | generated/qtengine | generated Qt colours |
| `~/.config/wallfliper/state.json` | generated/wallfliper | current wallpaper + kind |
| `~/.local/state/caelestia/theme/sddm-theme.conf` | generated/caelestia-theme | current greeter colours |

## Upstream checkouts (not copied; pinned in `upstream/lock.json`)

| Path | Repo | Commit |
| --- | --- | --- |
| `~/.local/state/caelestia/dots` | caelestia-dots/caelestia | `c034621` |
| `~/wallfliper` | Roberth-Souza/wallfliper | `83a5a72` (+ local patch) |
| `~/caelestia-sddm-preview` | ItsABigIgloo/caelestia-sddm | `dd69abb` |
| `~/.cache/paru/clone/*` | AUR recipes | see lock |

## Explicitly not captured

SSH/GPG keys, keyrings, Wi-Fi profiles, browser profiles, Obsidian/Telegram
data, notification history, shell history, cookies, caches, `machine-id`,
partition UUIDs, `~/.face` avatar, Android SDK, Unity/TLauncher/JetBrains app
data, build artifacts, large wallpapers/videos.

## Candidate paths that do **not** exist (verified)

No `waybar`, `rofi`, `wofi`, `kitty`, `alacritty`, `swaync`, `dunst`, `mako`,
`hyprpaper`, `swww` config, `hyprlock`, `hypridle`, `qt5ct`/`qt6ct`, `Kvantum`,
`nwg-look`, `matugen`, `uwsm` user config, `niri`, `kdeglobals`. The audit's
`missing_candidate_paths` list is informational only.

Note: the Wallfliper config directory is `~/.config/wallfliper` (single `p`),
not `~/.config/wallflipper`.
