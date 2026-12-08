# Dependency Graph

## Runtime components

```
                      +---------------------+
                      |        SDDM         |  greeter (X11/xcb), theme "caelestia"
                      +----------+----------+
                                 | starts
                      +----------v----------+
                      |      Hyprland       |  Lua config: ~/.config/hypr/*
                      +----+-----------+----+
                           |           |
             starts        |           | starts
        +------------------v+         +v-------------------+
        |  caelestia shell   |         |  session helpers   |
        |  (qs -c caelestia) |         |  keyring, polkit,  |
        +----+----------+----+         |  cliphist, gammastep|
             |          |              +--------------------+
             |          |
   reads state.json     | uses
             |          v
   +---------v------+  +------------------+
   | WallfliperBridge| |  Caelestia CLI   |  `caelestia` (Python)
   | (Quickshell)   |  |  scheme/wallpaper|
   +---------+------+  +--------+---------+
             |                  |
             | launches         | writes scheme/theme state
             v                  v
   +--------------------+  ~/.local/state/caelestia/{scheme,theme,wallpaper}
   |     Wallfliper     |  ~/.config/hypr/scheme/current.lua
   | (Python/PySide6)   |
   +--+------+-------+--+
      |      |       |
      |      |       +--> writes ~/.config/wallfliper/{config,state}.json
      |      +----------> calls `caelestia wallpaper -f`   (local patch)
      +-----------------> awww (image) / mpvpaper (video), ffmpeg for frames
```

## External runtime dependencies

| Consumer | Requires | Notes |
| --- | --- | --- |
| Hyprland | `hyprland`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal(-gtk)`, `layer-shell-qt`, Qt6 | Session: `start-hyprland`. |
| Caelestia shell | `caelestia-shell`, `quickshell-git` (`qs`), `caelestia-cli`, `qt6-{base,declarative,imageformats,m3shapes-git}`, `libcava`, `networkmanager`, `lm_sensors`, `aubio`, `libpipewire`, `libqalculate`, `power-profiles-daemon`, `ddcutil`, `brightnessctl`, `swappy`, `fish`, `bash`, fonts (`material-symbols`, `rubik`, `cascadia-code-nerd`) | From the AUR `PKGBUILD` depends. |
| Caelestia CLI | `python` (3.14), `python-materialyoucolor`, `quickshell`/`caelestia-shell` assets | Provides `caelestia` on `PATH`. |
| Wallfliper | `python>=3.11`, **system** `pyside6`, `layer-shell-qt`, `awww` **or** `swww`, `mpvpaper` (video), `ffmpeg` (frames/previews), `caelestia` (local patch) | Do not `pip install PySide6`: its Qt must match `layer-shell-qt`. |
| SDDM theme | `sddm`, Qt6 declarative/svg/5compat, theme fonts, `python-materialyoucolor`, `qt6-m3shapes-git` | Theme is manually installed, not packaged. |
| SDDM sync | `python`, `sudo` NOPASSWD for one path, current user's `state.json` | Runs as root from Hyprland execs/shutdown. |
| Audio | `pipewire`, `pipewire-pulse`, `wireplumber`, `pwvucontrol` | Caelestia uses `libcava`/`aubio`. |
| Networking | `networkmanager` + `iwd` backend, `bluez` | MT7902 workarounds. |

## Key integration edges

1. **Wallpaper ownership.** `~/.config/caelestia/shell.json` sets
   `background.wallpaperEnabled = false`; Caelestia must not paint. Wallfliper
   paints via `awww`/`mpvpaper`. The Caelestia Nexus wallpaper page is redirected
   to Wallfliper by the shell override.
2. **Colour scheme.** Wallfliper (patched) calls `caelestia wallpaper -f <image>`
   after applying. Caelestia regenerates `scheme/current.lua`, `fuzzel.ini`,
   GTK/Qt colour files, and `~/.local/state/caelestia/theme/*`.
3. **Boot wallpaper.** `hyprland.start` runs restore; `hyprland.shutdown` runs
   the SDDM sync. `wallfliper-sddm-sync` copies the state wallpaper to the theme
   assets as root.
4. **Shell UI.** `WallfliperBridge` watches `state.json` + thumbnail/preview
   indexes to preview the current wallpaper and launch/restore Wallfliper.
5. **SDDM colours (gap).** Caelestia writes
   `~/.local/state/caelestia/theme/sddm-theme.conf`, but nothing copies colours
   to `/usr/share/sddm/themes/caelestia/theme.conf`. Only the wallpaper is
   synced today.

## Reproduction order (intended)

1. Base Arch + kernel/firmware + sudo + NetworkManager + git.
2. `profiles/desktop.txt` (compositor, shell, CLI, SDDM, audio, fonts, tools).
3. Hardware profile (`hardware-amd.txt`, optionally `hardware-mt7902.txt`).
4. Build/install `quickshell-git`, `caelestia-shell`, `caelestia-cli`,
   `caelestia-firefox-theme`, `mpvpaper`, `darkly-bin`, `qtengine`, etc.
5. Clone Wallfliper at the pinned commit, apply
   `patches/wallfliper/0001-caelestia-sync.patch`, install `wallfliper`
   (console script) or invoke `main.py`.
6. Deploy localized user config (`scripts/localize.sh` + installer).
7. Copy packaged `/etc/xdg/quickshell/caelestia` to
   `~/.config/quickshell/caelestia`, apply
   `patches/caelestia-shell/0001-niq-local-overrides.patch`.
8. Install the SDDM theme (upstream `themes/locklike` @ pinned commit), apply
   `configs/system/sddm/caelestia.conf`, install the sync script + sudoers
   fragment.
9. Enable services (NetworkManager, iwd if used, bluetooth, SDDM), apply
   hardware configs, mask sleep targets only if the user wants that.
10. Log in; verify wallpaper restore, scheme generation, shell pages, greeter.

## Build-only dependencies

`caelestia-shell`: `cmake`, `ninja`, `qt6-shadertools`, `gcc-libs`.
Wallfliper runs from source; no build step required.

## Known dependency risks

- `quickshell-git` and `caelestia-shell`/`caelestia-cli` are rolling; pinning
  requires either cached built packages or building at the pinned commits.
- `layer-shell-qt` (6.8.4) and Qt (6.12.1) are different release trains on this
  machine but the plugin loads; a future Qt bump can break Wallfliper's overlay.
- The shell override depends on Caelestia internals (`Config`, `Colours`,
  `Tokens`, `Audio.cava`, `VisualiserBars`, `FileView`); upstream refactors will
  break the patch.
