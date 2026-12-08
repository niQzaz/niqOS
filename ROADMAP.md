# Roadmap

Status values: `NOT_STARTED`, `IN_PROGRESS`, `PARTIAL`, `BLOCKED`,
`READY_FOR_REVIEW`, `ACCEPTED`.

## NIQ-00 - Deep read-only audit - ACCEPTED

Inventory of the live system: packages, services, startup chain, upstream
checkouts, Wallfliper/Caelestia/SDDM integration, absolute paths, generated
files, hardware workarounds.

Deliverables: `docs/audit/*`, `upstream/lock.json`, `packages/*`.
Acceptance: every captured file has an owner and deploy target; unknowns are
listed in `docs/audit/RISKS.md`.

## NIQ-01 - Safe configuration preservation - READY_FOR_REVIEW

Capture working configs without altering the live machine; produce patches,
profiles, manifest and reproducible tooling.

Deliverables:
- `configs/{managed,hardware,personal,system,generated}/`
- `patches/caelestia-shell/`, `patches/wallfliper/` (verified with `patch --dry-run`)
- `scripts/{capture-configs,gen-patches,localize,gen-manifest,verify-manifest,secret-scan}`
- `profiles/`, `manifest/manifest.json`, `ROADMAP.md`, `STATUS.json`, `AGENTS.md`
- `docs/REPRODUCIBILITY.md`, `docs/themes/SDDM_THEME.md`

Acceptance: capture is idempotent; patches apply to pinned bases; localize leaves
no `/home/niq`; manifest verifies; secret scan passes; no live file changed.

## NIQ-02 - Installer MVP - NOT_STARTED

Implement `installer/`:
- preflight (Arch, user, disk, `paru`), dry-run mode, no partial-upgrade.
- install profiles (desktop + hardware), verify package origin.
- build/pin AUR at locked commits.
- deploy localized config; create directories; set modes.
- install shell override (copy packaged tree + patch).
- install SDDM theme/config/sync/avatar policy.
- enable services; never unmask sleep unless asked.
- rollback plan.

Acceptance: fresh Arch VM reaches a working session; second run is idempotent;
installer refuses unsafe sudoers.

## NIQ-03 - SDDM colour sync and theme automation - NOT_STARTED

Extend the root sync helper to also install the generated `theme.conf` with a
strict key/value whitelist; optionally add a systemd path unit for live colour
updates. See `docs/themes/SDDM_THEME.md`.

Acceptance: greeter colours match the current scheme after a wallpaper change;
helper remains safe and idempotent.

## NIQ-04 - Wallfliper lifecycle - NOT_STARTED

Clone/build at pinned commit, apply patch, install `wallfliper` command, provide
`--check` verification, wallpaper bootstrap (directory without committing media),
and decide on the restore-delay fix (`&` vs `&&`).

Acceptance: image + video apply, colours sync, restore works, no blank background
on failure.

## NIQ-05 - Caelestia shell override maintenance - NOT_STARTED

Verify the local base against the v2.5.0 tarball (sha256 known), document rebase
steps, regenerate `services/qmldir` from the packaged file list, and resolve the
Anurati font.

Acceptance: patch rebases cleanly on upstream bumps; no missing singletons.

## NIQ-06 - Hardening - NOT_STARTED

Reproduce only the narrow NOPASSWD rule (never the `ALL` rule), prefer a systemd
path unit over sudo where possible, and review the root sync script.

Acceptance: least privilege; `visudo -c` passes; no broad NOPASSWD.

## NIQ-07 - Reproducibility verification - NOT_STARTED

Automated test on a clean VM/container: install, boot, run the verification
checklist; compare generated files/checksums; publish a compatibility matrix.

Acceptance: end-to-end reproducible with pinned inputs.

## NIQ-08 - Documentation and onboarding - PARTIAL

Audit and architecture docs are written. Still needed: user-facing quickstart,
troubleshooting, screenshots (optional), and a guide for non-reference hardware.

## NIQ-09 - Backup and rollback - NOT_STARTED

Document how to snapshot the existing setup before applying the installer, and
how to roll back packages/configs/SDDM theme.

## NIQ-10 - Release v0.1 - NOT_STARTED

Tag, publish (after secret review), and record the exact tested commit set.

## Immediate next steps

1. Review this NIQ-01 snapshot (`docs/audit/*`, manifest, patches).
2. Answer the open questions in `docs/audit/RISKS.md` (sudoers source, Anurati
   font, restore-delay decision, SDDM colour-sync go/no-go).
3. Start NIQ-02 with a dry-run installer and a clean VM.
