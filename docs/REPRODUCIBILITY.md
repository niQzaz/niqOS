# Reproducibility Guide

## Goal

Recreate the reference desktop (Hyprland + Caelestia + Wallfliper + SDDM) on a
fresh Arch install with the same user-facing behaviour, while keeping personal
data and secrets out of the repository.

## Non-goals (for now)

- A fully automated, unattended installer. NIQ-02 will add it; this repo holds
  the sources, patches, pins and a skeleton.
- Copying personal media, app data, browser profiles, keys, or Wi-Fi configs.
- Guaranteeing bit-identical package versions forever. Pins are recorded; rebuild
  at pinned commits when exactness matters.

## Repository layout

```
configs/managed/     static user config to deploy (localized)
configs/hardware/    opt-in hardware workarounds (MT7902, AMD)
configs/personal/    path/app references, localized, not transplanted blindly
configs/system/      /etc and /usr/local files (privileged step)
configs/generated/   snapshots of generated output (never deployed)
patches/caelestia-shell/  user override on top of caelestia-shell 2.5.0
patches/wallfliper/       Caelestia sync on top of wallfliper 83a5a72
upstream/lock.json   pinned upstream commits/tags/artifacts
profiles/            curated package sets (desktop/dev/apps/hardware)
packages/            explicit lists, full snapshot, provenance
manifest/            sha256 manifest, exclusions, verify/scan scripts
scripts/             capture, patch generation, localization, manifest, scan
docs/                audit + architecture + theme notes
installer/           skeleton (NIQ-02)
```

## Install order

1. Base Arch (UEFI, GRUB or another bootloader), `base`, `base-devel`, `linux`,
   `linux-firmware`, `sudo`, `networkmanager`, `git`, a user in `wheel`.
   Do not copy the reference package snapshot.
2. GPU/hardware profile: `profiles/hardware-amd.txt` (or intel/nvidia template).
3. Desktop profile: `profiles/desktop.txt`.
4. Wi-Fi (only if MT7902): `profiles/hardware-mt7902.txt` + the captured
   `configs/hardware/mt7902/` files. Do **not** copy Wi-Fi credentials.
5. Build/pin AUR sources per `upstream/lock.json`:
   `quickshell-git`, `caelestia-shell` v2.5.0, `caelestia-cli` v1.1.3,
   `caelestia-firefox-theme`, `mpvpaper`, `darkly-bin`, `qtengine`, etc.
6. Wallfliper: clone at `83a5a72`, apply
   `patches/wallfliper/0001-caelestia-sync.patch`, install the console script
   (or keep running `python <path>/main.py`).
7. Localize and deploy user config:
   `scripts/localize.sh "$HOME" build/localized` then copy the trees to `$HOME`.
   (The copy step is part of NIQ-02; do it manually for now.)
8. Caelestia shell override: copy the packaged
   `/etc/xdg/quickshell/caelestia` to `~/.config/quickshell/caelestia`, then
   `patch -p1 < patches/caelestia-shell/0001-niq-local-overrides.patch`.
   The patch is byte-faithful to the reference machine and therefore reintroduces
   `/home/niq` in `modules/launcher/Content.qml`; localize the patched tree
   afterward:
   `grep -rl /home/niq ~/.config/quickshell/caelestia | xargs sed -i "s#/home/niq#$HOME#g"`.
9. SDDM: install the theme from upstream `themes/locklike` at `dd69abb`, copy
   `configs/system/sddm/caelestia.conf` to `/etc/sddm.conf.d/`, install
   `wallfliper-sddm-sync` to `/usr/local/sbin`, install the narrow sudoers
   fragment (verify), enable `sddm`.
10. Log in. Verify the checklist below.

## Regenerating generated files

Never deploy `configs/generated/` verbatim. Instead:

```fish
caelestia scheme set --name dynamic --mode dark --variant tonalspot
caelestia wallpaper -f ~/Pictures/wallpapers/<file>   # or use Wallfliper
```

Caelestia then rewrites `hypr/scheme/current.*`, `fuzzel.ini`, GTK/Qt colours and
`~/.local/state/caelestia/theme/sddm-theme.conf`. The greeter `theme.conf` still
needs the colour-sync step described in `docs/themes/SDDM_THEME.md`.

## Path localization

`scripts/localize.sh <home>` copies the deployable trees to a staging dir and
rewrites `/home/niq` -> `<home>`, failing if any reference remains. It does not
touch the live system and does not modify the repo.

## Verification checklist

- [ ] `qs -c caelestia` runs; bar/launcher/nexus load; no QML errors.
- [ ] `python ~/wallfliper/main.py --check` passes (PySide6, layer-shell-qt,
      awww, mpvpaper, ffmpeg).
- [ ] `SUPER + CTRL + W` opens Wallfliper; image and video apply.
- [ ] Caelestia launcher wallpaper result opens Wallfliper.
- [ ] Nexus "Wallpaper & style" shows the preview and Open/Resync buttons.
- [ ] After applying a wallpaper, colours change system-wide.
- [ ] Logout or reboot: wallpaper restored; SDDM shows the synced wallpaper.
- [ ] `sudo -n /usr/local/sbin/wallfliper-sddm-sync` works with no password and
      only that command.
- [ ] Sleep targets remain masked only if that is desired.
- [ ] `scripts/secret-scan.sh` and `scripts/verify-manifest.py` pass.

## Known blockers

See `docs/audit/RISKS.md`. The important ones for reproduction: shell base not
byte-verified, Anurati font provenance, SDDM colour sync, rolling AUR pins, and
the restore delay bug.

## Status

NIQ-00 (audit) and NIQ-01 (preservation) only. No packages were installed and no
live configuration was modified. The installer is a documented skeleton.
