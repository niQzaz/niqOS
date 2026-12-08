# Risks and Open Questions

Severity: **H**igh / **M**edium / **L**ow.

## Security

| # | Sev | Risk | Evidence | Mitigation |
| --- | --- | --- | --- | --- |
| S1 | H | Broad passwordless sudo | `sudo -n -l`: `(ALL : ALL) ALL` **and** `(root) NOPASSWD: /usr/local/sbin/wallfliper-sddm-sync ""` | Do not reproduce the `ALL` NOPASSWD rule. Ship only the single-path fragment (see `configs/system/sddm/sudoers.d/`). Confirm the user actually needs it. |
| S2 | H | Root-run sync reads a user-writable path | `wallfliper-sddm-sync` (`/usr/local/sbin`, root) reads `~/.config/wallfliper/state.json` owned by `niq` | Script restricts source to `~/Pictures/wallpapers`, validates extension/size, uses `mkstemp` + `os.replace`, checks assets dir ownership/mode. Keep as is; review on any change. |
| S3 | M | Manually installed SDDM theme not tracked by pacman | `/usr/share/sddm/themes/caelestia` has no package owner | Pin upstream commit and reinstall from source; don't blindly copy an unknown tree. |
| S4 | M | Secrets could leak into the repo | Repo aims to be publishable | `scripts/secret-scan.sh` + exclusion policy (`docs/audit/SECRETS_AND_EXCLUSIONS.md`); never capture keys, tokens, Wi-Fi profiles, app data. |

## Reproducibility

| # | Sev | Risk | Evidence | Mitigation |
| --- | --- | --- | --- | --- |
| R1 | H | Rolling AUR packages drift | `quickshell-git`, `caelestia-shell`, `caelestia-cli` are version-pinned only by the current snapshot | `upstream/lock.json` pins commits/tags; prefer building at pinned commits or caching built packages. |
| R2 | H | Shell override is tied to Caelestia internals | patch touches tokens/`FileView`/`Audio.cava`/`VisualiserBars` | Keep patch small, re-verify on every upstream bump; document rebase steps. |
| R3 | H | Local shell base not byte-verified | audit used packaged `/etc/xdg` as proxy for v2.5.0 | Download `caelestia-shell-v2.5.0.tar.gz` (sha256 known), extract, diff; update `known_gaps`. |
| R4 | M | Absolute `/home/niq` paths | 8 files (see `LOCAL_CHANGES.md` §8) | `scripts/localize.sh`; installer must require an explicit target user. |
| R5 | M | Missing Anurati font | `DesktopClock.qml` uses `font.family: "Anurati"`; not in repo | Find/license the font, or change to a repo font; otherwise the clock silently falls back. |
| R6 | M | `services/qmldir` drifts from upstream | Upstream 2.5.0 ships no `qmldir`; local adds a full 20-entry manifest | On upstream bump, regenerate the qmldir from the packaged `services/*.qml` list; add only `WallfliperBridge`. |
| R7 | M | Wallfliper is a dirty checkout | 2 modified files + 3 untracked `.before-*` backups | Use `patches/wallfliper/0001-caelestia-sync.patch` on the pinned commit; do not copy the working tree. |
| R8 | M | Generated vs managed confusion | `scheme/current.*`, `fuzzel.ini`, GTK/Qt colours, SDDM `theme.conf` are generated | Captured under `configs/generated/`, never deployed; Caelestia regenerates them. |
| R9 | M | Duplicate `[colors]` in `fuzzel.ini` | stale `282c34` block + generated `130d09` block | Leave generation to Caelestia; don't hand-merge. |
| R10 | M | `theme.conf` colour sync is manual | installed `#0f0d12` vs current `#130d09` | Add a colour-sync step (see `docs/themes/SDDM_THEME.md`). |
| R11 | M | Restore delay bug | `sh -c 'sleep 3 & python … --restore'` runs immediately | Decide whether to change to `&&`; changing behaviour is out of NIQ-01 scope. |
| R12 | M | Wallpapers/media not in repo | image is `~/Pictures/wallpapers/swiss-alps…jpg` | Document a wallpaper bootstrap step; do not commit copyrighted media without permission. |
| R13 | L | Monitor config is machine-specific | `monitors/eDP-1/shell.json` | Apply only via a named profile. |
| R14 | L | Sleep is masked | all sleep targets `masked` | Intentional; installer must not unmask. Document. |
| R15 | L | MT7902 workarounds may be unnecessary on other hardware | modprobe/iwd/powersave | Isolated hardware profile; opt-in. |
| R16 | L | Qt 6.12 vs `layer-shell-qt` 6.8.4 | both installed; overlay works today | Pin known-good versions or test after Qt bumps. |
| R17 | L | PySide6 must be the distro package | Wallfliper README warns pip Qt mismatches `layer-shell-qt` | Install `pyside6` from pacman; never pip-install Qt. |

## Operational

| # | Sev | Risk | Mitigation |
| --- | --- | --- | --- |
| O1 | M | Disk ~95% full (8.2 GiB free) | Avoid full cache builds; use `paru --cleanafter`; do not clone media. |
| O2 | M | `/etc/sudoers` unreadable without password | Rule known via `sudo -l`; ship a proposed fragment, verify on apply. |
| O3 | L | No commits existed in `~/niqOS` before NIQ-01 | Create logical commits with clear messages; see git log. |

## Blocked / unresolved (needs user or privileged action)

1. Exact source file/line of the existing NOPASSWD rule (need password to read
   `/etc/sudoers`). `sudo -n -l` is the only evidence.
2. `caelestia-cli` tarball sha256 and full `quickshell-git` commit.
3. Byte-for-byte confirmation of the local shell base against the v2.5.0 tarball.
4. Provenance and license of the Anurati font.
5. Whether the restore delay bug should be fixed, and whether to sync SDDM
   colours automatically.
