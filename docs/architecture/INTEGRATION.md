# Integration Architecture

How Hyprland, Caelestia Shell/CLI, Quickshell, Wallfliper and SDDM cooperate on
the reference machine.

## 1. Component roles and state ownership

| Component | Responsibility | Owns / writes |
| --- | --- | --- |
| Hyprland | compositor, launches session helpers | reads `~/.config/hypr/*` |
| Caelestia Shell (`qs -c caelestia`) | bar, launcher, notifications, panels, lock | reads/writes `~/.config/caelestia/shell.json`; uses WallfliperBridge |
| Caelestia CLI (`caelestia`) | scheme/wallpaper orchestration, theme generation, installer | `~/.local/state/caelestia/*`, `~/.config/hypr/scheme/current.*`, generated GTK/Qt/fuzzel colours |
| Wallfliper | picker + wallpaper application | `~/.config/wallfliper/{config,state}.json`, `~/.cache/wallfliper/*`; calls `awww`/`mpvpaper` |
| `wallfliper-sddm-sync` (root) | copy current wallpaper into SDDM theme assets | `/usr/share/sddm/themes/caelestia/assets/*` |
| SDDM | greeter | reads theme + `theme.conf`; `/etc/sddm.conf.d/caelestia.conf` |

Rule of thumb: **Caelestia does not paint the wallpaper** on this machine
(`shell.json: background.wallpaperEnabled=false`); Wallfliper does. `background.enabled`
stays `true` for shell background effects, and `desktopClock.enabled` is `false`
(the redesigned clock is present but disabled).

## 2. Startup sequence

```
SDDM -> start-hyprland -> Hyprland
  hyprland.start (execs.lua, in order):
    keyring, polkit, cliphist, trash-empty, cursor, geoclue, gammastep, mpris
    caelestia shell -d            # -> qs -c caelestia -n -d
    thunar --daemon
    sudo -n /usr/local/sbin/wallfliper-sddm-sync     # greeter wallpaper only
    sh -c 'sleep 3 & python ~/wallfliper/main.py --restore'   # see caveat
```

`caelestia shell` resolves the user override at `~/.config/quickshell/caelestia`
(which shadows the packaged `/etc/xdg/quickshell/caelestia`).

Caveat: the restore line uses `&`, so `sleep 3` is backgrounded and `--restore`
runs immediately (no delay). Preserved; see `docs/audit/RISKS.md` R11.

## 3. Wallpaper selection flow

Triggers:
- keybind `SUPER + CTRL + W` -> `python ~/wallfliper/main.py`
- Caelestia launcher wallpaper results -> `Quickshell.execDetached([... main.py])`
- Nexus "Wallpaper & style" page -> `WallfliperBridge.openWallfliper()`
- login -> `main.py --restore`
- Hyprland shutdown -> `hyprland.shutdown` -> SDDM sync

```
Wallfliper picker
  -> backend.set_image(path) / set_video(path)      (core/backends/wlroots.py)
       image: awww img ... ; on success retire old mpvpaper ; sync_to_caelestia(path,"image")
       video: mpvpaper ... ; on each success path sync_to_caelestia(path,"video")
  -> state.json = { "path": <abs>, "kind": "image"|"video" }

sync_to_caelestia(path, kind)                        (core/integrations.py)
  image: caelestia wallpaper -f <path>   (detached)
  video: ffmpeg -> ~/.cache/wallfliper/caelestia-video-frame.png
         caelestia wallpaper -f <frame>; then write path.txt = <video path>

caelestia wallpaper -f <image>
  -> Caelestia extracts colours (materialyoucolor)
  -> writes ~/.local/state/caelestia/scheme.json
  -> writes ~/.config/hypr/scheme/current.lua + current.conf (Hyprland reload)
  -> writes ~/.config/fuzzel/fuzzel.ini, gtk-3.0/gtk.css, gtk-3.0/thunar.css,
     gtk-4.0/gtk.css, ~/.config/qtengine/caelestia.colors
  -> writes ~/.local/state/caelestia/theme/sddm-theme.conf
  -> writes ~/.local/state/caelestia/wallpaper/path.txt
```

All of `sync_to_caelestia` is best-effort; failures never affect the applied
wallpaper.

## 4. Shell UI flow (WallfliperBridge)

`~/.config/quickshell/caelestia/services/WallfliperBridge.qml` is a Quickshell
singleton that:

- watches `~/.config/wallfliper/state.json` (`FileView`, `watchChanges`);
- reads `~/.cache/wallfliper/{thumbnails,previews,firstframes}/index.json` to map
  the current path to a preview image (video: webp preview -> first frame -> jpg
  thumbnail -> `caelestia-video-frame.png` fallback);
- exposes `currentWallpaperPath`, `isVideoWallpaper`, `currentPreviewPath`,
  `wallpaperAvailable`, `statusMessage`, `openWallfliper()`, `restoreWallfliper()`.

`WallpaperAndStyle.qml` uses it for the preview, video badge, filename, "Open
picker" and "Resync" buttons. `launcher/Content.qml` routes wallpaper selection
to Wallfliper. The service is registered in the local `services/qmldir`.

## 5. SDDM greeter flow

Config: `/etc/sddm.conf.d/caelestia.conf`

```
[General]
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1,QT_QPA_PLATFORM=xcb
[Theme]
Current=caelestia
```

The greeter runs on X11/xcb; `QML_XHR_ALLOW_FILE_READ=1` lets the QML theme read
local files (avatar/wallpaper). `/usr/lib/sddm/sddm.conf.d/default.conf` sets
`DisplayServer=x11` and `ThemeDir=/usr/share/sddm/themes`. The `caelestia` theme
is the upstream `locklike` variant (pinned `dd69abb`).

Wallpaper sync:

```
hyprland.start  -> sudo -n wallfliper-sddm-sync
hyprland.shutdown -> sudo -n wallfliper-sddm-sync

wallfliper-sddm-sync (root):
  read ~/.config/wallfliper/state.json
  require path under ~/Pictures/wallpapers, allowed ext, size limit
  atomically copy -> /usr/share/sddm/themes/caelestia/assets/background[.ext]
  remove stale video variants
```

Sudo rule (only this command, no arguments): see
`configs/system/sddm/sudoers.d/caelestia-wallfliper.fragment`.

**Colour gap:** the wallpaper is synced, but `theme.conf` colours are not.
`~/.local/state/caelestia/theme/sddm-theme.conf` is current while the installed
`theme.conf` is stale. Fix proposal in `docs/themes/SDDM_THEME.md`.

## 6. Theme consumers

| Generated file | Consumed by |
| --- | --- |
| `~/.config/hypr/scheme/current.lua` | Hyprland `variables.lua` (borders/shadows) |
| `~/.config/hypr/scheme/current.conf` | Hyprland `source =` colours |
| `~/.config/fuzzel/fuzzel.ini` | `fuzzel` launcher |
| `~/.config/gtk-3.0/gtk.css`, `thunar.css` | GTK3 apps, Thunar |
| `~/.config/gtk-4.0/gtk.css` | GTK4 apps |
| `~/.config/qtengine/caelestia.colors` | Qt apps via `QT_QPA_PLATFORMTHEME=qtengine` |
| `~/.local/state/caelestia/theme/sddm-theme.conf` | intended for SDDM `theme.conf` (not wired) |
| `~/.local/state/caelestia/wallpaper/path.txt` | Caelestia/shell consumers |

`~/.config/qtengine/config.json` uses `Papirus-Dark` icons, `Darkly` style, and
`Sans Serif`/`Monospace` fonts. `env.lua` sets `QT_QPA_PLATFORMTHEME=qtengine`.

## 7. State schemas

`~/.config/wallfliper/config.json`:

```json
{
  "wallpaper_dir": "/home/niq/Pictures/wallpapers",
  "color_hook": "",
  "transition": "random",
  "transition_duration": 1.0,
  "card_layout": "push"
}
```

`~/.config/wallfliper/state.json`:

```json
{ "path": "/home/niq/Pictures/wallpapers/<file>", "kind": "image" }
```

`~/.local/state/caelestia/scheme.json`: `{name, flavour, mode, variant, colours{...}}`
(current: `dynamic/default/dark/tonalspot`, background `130d09`).

## 8. Ordering and failure-mode rules

- Apply wallpaper first, then scheme sync. The sync is fire-and-forget and must
  never block the picker.
- For video, Caelestia is fed a still frame (the CLI rejects video paths); then
  `path.txt` is restored to the real video.
- On image apply, existing `mpvpaper` instances are retired only after `awww img`
  succeeds, to avoid a blank background on failure.
- SDDM sync must be idempotent and safe to run twice (login + shutdown); it uses
  a temp file + `os.replace`.
- The greeter reads the *last synced* wallpaper, so a fresh wallpaper change is
  only reflected in SDDM after the next login/shutdown sync (by design).
- If `caelestia` is missing, Wallfliper still paints but no colours/scheme update.
- If `ffmpeg` is missing, video wallpapers still work but no colour sync/preview.
