# Installer (skeleton - not implemented)

This directory is a placeholder for **NIQ-02**. Nothing here is runnable yet. Do
not run it on a live host.

## Intended interface

```
installer/install.sh [--dry-run] [--user <name>] \
  [--profiles desktop,hardware-amd,hardware-mt7902] \
  [--no-sddm] [--no-hardware] [--yes]
```

- `--dry-run` prints every action and changes nothing (default until NIQ-07
  proves the flow on a clean VM).
- Refuses to run non-interactively without `--yes`.
- Never performs a partial upgrade; installs packages first, then builds AUR.

## Planned steps

1. Preflight: Arch, `pacman`/`paru`, target user exists and is in `wheel`, free
   disk, running from the repo root.
2. Packages: `profiles/desktop.txt` + selected hardware profile; verify foreign
   origins.
3. Pinned sources: build `quickshell-git`, `caelestia-shell` v2.5.0,
   `caelestia-cli` v1.1.3, etc. at locked commits (see `upstream/lock.json`).
4. Wallfliper: clone pinned commit, apply `patches/wallfliper/0001-caelestia-sync.patch`.
5. Config: `scripts/localize.sh <home> <staging>` then deploy `configs/managed`
   and `configs/personal`; create dirs; fix modes.
6. Shell override: copy `/etc/xdg/quickshell/caelestia` to
   `<home>/.config/quickshell/caelestia`, apply
   `patches/caelestia-shell/0001-niq-local-overrides.patch`, then localize the
   patched tree (`Content.qml` reintroduces `/home/niq`).
7. SDDM: install theme from pinned upstream, `configs/system/sddm/caelestia.conf`,
   `wallfliper-sddm-sync`, and the **narrow** sudoers fragment (validate with
   `visudo -c`; refuse `NOPASSWD: ALL`).
8. Services: enable NetworkManager/iwd/bluetooth/SDDM as selected; never unmask
   sleep unless explicitly requested.
9. Post-install verification checklist from `docs/REPRODUCIBILITY.md`.

## Non-goals

- Copying secrets, media, Wi-Fi profiles, browser/app data.
- Modifying the reference machine.
- Producing a "golden image"; this is a scripted install.

## TODO

- [ ] Implement CLI parsing and `--dry-run`.
- [ ] Implement package installation with origin checks.
- [ ] Implement AUR build at pinned commits.
- [ ] Implement config deployment + localization + modes.
- [ ] Implement SDDM theme install + safe sync + sudoers validation.
- [ ] Implement service setup and verification.
- [ ] Add rollback plan (NIQ-09).
- [ ] Test on a fresh VM/container (NIQ-07).
