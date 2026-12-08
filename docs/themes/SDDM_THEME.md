# SDDM Theme Inventory and Colour Gap

## Installed inventory

Theme: `/usr/share/sddm/themes/caelestia` (root-owned, **not** a pacman package;
manually installed 2026-10-26, `theme.conf` regenerated 2026-10-28).

| Path | Size | sha256 | Notes |
| --- | --- | --- | --- |
| `Main.qml` | 17651 | - | upstream `themes/locklike` |
| `components/`, `config/`, `widgets/` | - | - | upstream QML |
| `metadata.desktop` | 250 | - | |
| `theme.conf.template` | 2531 | `66246b82…` | identical to `~/.config/caelestia/templates/sddm-theme.conf` |
| `theme.conf` | 2220 | `f9cc7985…` | **generated instance, stale colours** |
| `scripts/sync.sh` | 6655 | - | upstream sync helper, **not invoked automatically** |
| `assets/background` | 203441 | `9fe9828…` | current wallpaper (synced 2026-12-08) |
| `assets/avatar.face` | 14849 | `4bbfaaa…` | copied from `~/.face` (excluded from repo) |

Upstream source: `ItsABigIgloo/caelestia-sddm` @ `dd69abb`, variant `themes/locklike`.
QML is byte-identical to upstream; only `theme.conf` is instance state.

## The gap

Caelestia regenerates colours on every scheme change into:

```
~/.local/state/caelestia/theme/sddm-theme.conf   (sha256 f23b5148…, 2220 bytes)
```

That file has the **same key set** as `theme.conf` but current colours:

| Key | Installed `theme.conf` (stale) | Generated (current) |
| --- | --- | --- |
| background | `#0f0d12` | `#130d09` |
| mainCard | `#0f0d12` | `#130d09` |
| primary | `#817098` | `#9b6d49` |
| secondary | `#cec2da` | `#e3c0a6` |
| tertiary | `#ffd8eb` | `#fff9e5` |
| error | `#f97386` | `#f97758` |

The active `wallfliper-sddm-sync` only copies the **wallpaper** (and validates
its path/size), so the greeter keeps old colours.

Why the upstream `scripts/sync.sh` doesn't help automatically:
- It exists but **nothing calls it** (no `cli.json` posthook, no pacman hook, no
  systemd unit, no crontab). It is a manual helper.
- It copies `theme/sddm-theme.conf` -> `theme.conf` *and* the avatar *and* the
  wallpaper, and optionally re-generates colours via `caelestia scheme set`.
- It reads `~/.local/state/caelestia/wallpaper/current` (a symlink). For video
  wallpapers the patched Wallfliper flow points `current` at the extracted
  **frame** (because `caelestia wallpaper -f <frame>` is used) while
  `wallpaper/path.txt` and `state.json` point at the actual video. Upstream
  `sync.sh` would therefore sync the frame, not the video.
- It runs colour generation unless called with `--posthook`, which is more than
  we want at every login.

## Recommended fix (for a later task, not applied in NIQ-01)

Extend the existing root sync helper rather than adding a second privileged path.
The current helper already has the right safety shape (state read, path
allow-list, size limit, atomic replace, assets ownership checks). Add, in the
same script:

1. Read `~/.local/state/caelestia/theme/sddm-theme.conf`.
2. Validate: size <= 1 MiB, UTF-8 text, same key set as `theme.conf.template`
   (no added/removed keys, no `$(...)`/backticks/newlines in values).
3. Atomically install it as `theme.conf` (root:root 0644), then set
   `os=`/`host=` from `/etc/os-release` and `hostname`.
4. Keep the wallpaper step last (as upstream does).
5. Clear `/var/lib/sddm/.cache/sddm-greeter-qt6` after a change.

Then invoke the helper on both `hyprland.start`/`hyprland.shutdown` (already
done) and optionally from a systemd path unit watching
`~/.local/state/caelestia/theme/sddm-theme.conf` so scheme changes reach the
greeter without a relogin.

Security note: a root process must not trust arbitrary user file content beyond
the validated key/value whitelist. The existing `sudoers` rule allows only this
one script with no arguments (`/usr/local/sbin/wallfliper-sddm-sync ""`), which is
the correct shape; do not broaden it.

## Current behaviour to preserve

- The greeter shows the **last synced** wallpaper/colours; a fresh wallpaper is
  reflected only after the next start/shutdown sync.
- `theme.conf` is generated and must not be hand-edited or committed.
- `assets/avatar.face` is a personal avatar and is intentionally not captured.
