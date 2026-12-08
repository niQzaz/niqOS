# System Audit (NIQ-00)

Read-only inventory of the reference machine as of 2026-12-08. Source data:
`~/niqOS-audit/20261208-211230/` (summary.json, git-checkouts.json, sddm.json,
executables.json, package lists, configs/, desktop/, services/, system/).

## 1. Identity

| Item | Value |
| --- | --- |
| Hostname | `arch-laptop` |
| Arch | `x86_64` |
| Kernel | `7.3.7-arch1-1` |
| User | `niq` (uid 1000, group `wheel`) |
| Home | `/home/niq` |
| Login shell | `fish` |
| Session | Hyprland via `/usr/bin/start-hyprland` (SDDM started it) |
| CPU | AMD Ryzen 7 5825U with Radeon Graphics |
| GPU | AMD Radeon (integrated) |
| Wi-Fi | MediaTek MT7902 (`mt7921e`) |
| Root disk | `/dev/nvme0n1p4`, 166 GiB, ~95% used (~8.2 GiB free) |
| Boot loader | GRUB (`grub`, `efibootmgr`, `os-prober` installed) |
| AUR helper | `paru 2.1.0-2` |

## 2. Package state

| Metric | Count |
| --- | --- |
| Installed total (`pacman -Q`) | 1145 |
| Explicit native (`pacman -Qen`) | 94 |
| Explicit foreign (`pacman -Qem`) | 17 |
| Foreign total (`pacman -Qm`) | 23 |

Exact lists live in `packages/`. The full snapshot is reference only, not a
dependency list.

Key versions (`packages/key-versions.txt`):

| Package | Version |
| --- | --- |
| hyprland | 0.57.2-3 |
| caelestia-shell | 2.5.0-1 |
| caelestia-cli | 1.1.3-1 |
| quickshell-git | 0.3.2.r11.g9b0f339-1 |
| sddm | 0.21.0-7 |
| qt6-* | 6.12.1-1 |
| layer-shell-qt | 6.8.4-1 |
| pyside6 | 6.12.1-1 |
| python | 3.14.10-1 |
| fish | 4.9.3-1 |
| foot | 1.28.0-2 |
| fuzzel | 1.15.0-3 |
| awww | 0.12.1-1 |
| mpvpaper | 1.9-1 |
| ffmpeg | 2:9.1-2 |

All 17 explicit foreign packages are **not** automatically AUR: `foreign` only
means "not in the configured sync DB". Provenance is tracked in
`packages/PROVENANCE.md`.

## 3. Session / startup chain (observed)

```
sddm (root)
  -> Xorg -nolisten tcp ... vt2            (greeter runs on X11/xcb)
  -> sddm-helper --start /usr/bin/start-hyprland --user niq
     -> start-hyprland
        -> Hyprland --watchdog-fd 4
           -> reads ~/.config/hypr/hyprland.lua (Lua config)
           -> hl.on("hyprland.start") execs (execs.lua):
                gnome-keyring-daemon --start --components=secrets
                polkit-gnome-authentication-agent-1
                wl-paste ... cliphist store (text + image)
                trash-empty 30
                hyprctl setcursor / gsettings cursor
                geoclue agent, gammastep, mpris-proxy
                caelestia shell -d        -> qs -c caelestia -n -d
                thunar --daemon
                sudo -n /usr/local/sbin/wallfliper-sddm-sync
                sh -c 'sleep 3 & python /home/niq/wallfliper/main.py --restore'
```

Observed processes: `sddm`, `Xorg` (greeter), `Hyprland`, `qs -c caelestia -n -d`,
`xdg-desktop-portal-hyprland`, `awww-daemon`. Wallfliper is on-demand (not
running when idle). There is no `mpvpaper` process with the current image
wallpaper.

Session environment: `XDG_SESSION_TYPE=wayland`, `XDG_CURRENT_DESKTOP=Hyprland`,
`DESKTOP_SESSION=hyprland`. The `hyprland-uwsm.desktop` session exists but the
active session is the plain `hyprland.desktop` (`start-hyprland`).

## 4. Services

System (running): `bluetooth`, `dbus-broker`, `iwd`, `NetworkManager`, `polkit`,
`power-profiles-daemon`, `sddm`, `systemd-{hostnamed,journald,logind,timesyncd,udevd,userdbd}`,
`upower`.

User: `wifi-watch.service` (in `~/.config/systemd/user/`), `user@1000`.

Sleep is deliberately disabled: `sleep`, `suspend`, `hibernate`,
`hybrid-sleep`, `suspend-then-hibernate` targets are **masked**. The Hyprland
`sleepGestureCmd` (`systemctl suspend-then-hibernate`) therefore cannot suspend.
This is intentional for the reference machine; do not "fix" it.

## 5. Networking

- NetworkManager uses the **iwd** backend (`/etc/NetworkManager/conf.d/iwd.conf`).
- `wifi.powersave = 2` (`wifi-powersave.conf`).
- `mt7921e` module options disable ASPM (`/etc/modprobe.d/mt7921e.conf`).
- `wpa_supplicant` is installed but the service is disabled/not used.
- `wifi-watch.service` runs `~/.local/bin/wifi-watch.sh`, which logs events to
  `$XDG_STATE_HOME/wifi-watch/events.log` and monitors `mt79`/`mt76`.
- `/etc/NetworkManager/system-connections/` contents are **not** captured
  (they contain Wi-Fi credentials).

## 6. Wallpaper / theming stack

- Renderer: `awww-daemon` (swww fork) for images, `mpvpaper` for video.
- Picker: Wallfliper (Python/PySide6, `~/wallfliper`, not on `PATH`, launched
  as `python /home/niq/wallfliper/main.py`).
- Shell integration: `~/.config/quickshell/caelestia` (user override).
- Colour engine: `caelestia` CLI (Material You / dynamic scheme), with
  `python-materialyoucolor` and `qt6-m3shapes-git`.
- SDDM theme: manually installed Caelestia theme at
  `/usr/share/sddm/themes/caelestia` (not owned by pacman).
- SDDM wallpaper sync: `wallfliper-sddm-sync` copies the current wallpaper to
  the theme assets (root, via one narrow NOPASSWD rule).

See `docs/architecture/INTEGRATION.md` and `docs/themes/SDDM_THEME.md`.

## 7. Storage caution

The reference disk is ~95% full. Any reproduction step that copies large media
(wallpapers, Android SDK, Unity, Blender) or builds AUR packages needs free space
planning. Wallpapers are **not** stored in this repo.

## 8. Audit provenance

- Generated by the read-only audit on 2026-12-08 (`~/niqOS-audit/20261208-211230/`).
- Re-verified during capture: package counts (1145), process args, session env,
  services mask state, SDDM config, sudoers rule via `sudo -n -l`.
- Unreadable/blocked items are listed in `docs/audit/RISKS.md`.
