# niqOS

Reproducible personal Arch Linux desktop: Hyprland + Caelestia (shell/CLI) +
Quickshell, Wallfliper for wallpapers, and a themed SDDM greeter.

This repository captures the reference machine's configuration, the small local
patches that make the pieces cooperate, curated package profiles, and pinned
upstream sources. It does **not** contain secrets, personal media, browser/app
data or Wi-Fi profiles.

## Status

- **NIQ-00 audit**: `ACCEPTED`.
- **NIQ-01 preservation**: `READY_FOR_REVIEW` (this snapshot).
- **NIQ-02 installer**: not implemented; `installer/` is a skeleton.

See `ROADMAP.md` and `STATUS.json` for the authoritative state.

## What works today

- Read-only capture of the live config into `configs/` (`scripts/capture-configs.sh`).
- Deterministic, verified patches for the Caelestia shell override and the
  Wallfliper -> Caelestia colour sync (`scripts/gen-patches.sh`).
- Path localization for a different user (`scripts/localize.sh`).
- Manifest of sha256/size/mode for every tracked file, plus verifier
  (`scripts/gen-manifest.py`, `scripts/verify-manifest.py`).
- Secret scan (`scripts/secret-scan.sh`).
- Curated install profiles (`profiles/`) and package provenance (`packages/`).
- Pinned upstreams (`upstream/lock.json`).

## What is not done

- No automated installer (NIQ-02). Do not treat `installer/` as runnable.
- No fresh-VM end-to-end verification yet (NIQ-07).
- SDDM colours are not auto-synced to the greeter (NIQ-03); only the wallpaper is.
- Anurati font (used by the custom clock) is not resolved.

## Layout

```
configs/managed/    user config to deploy (localized)
configs/hardware/   MT7902 / AMD workarounds
configs/personal/   paths/app refs (localized)
configs/system/     /etc and /usr/local files (privileged)
configs/generated/  snapshots of generated output (never deploy)
patches/            caelestia-shell + wallfliper deltas
upstream/lock.json  pinned commits/tags/artifacts
profiles/           desktop/dev/apps/hardware package sets
packages/           explicit lists, full snapshot, provenance
manifest/           manifest.json + exclusions
scripts/            capture, patch, localize, manifest, secret scan
docs/               audit, architecture, theme, reproducibility
installer/          skeleton (NIQ-02)
```

## Quick start (review only)

```bash
scripts/capture-configs.sh --check   # dry-run: are all sources present?
scripts/localize.sh /home/someuser /tmp/niqos-check
scripts/gen-manifest.py
scripts/secret-scan.sh
scripts/verify-manifest.py
```

These commands do not modify the live system. Reproduction instructions are in
`docs/REPRODUCIBILITY.md`; the startup/wallpaper/theming flow is documented in
`docs/architecture/INTEGRATION.md`.

## Documentation

- `docs/audit/SYSTEM_AUDIT.md` - what the machine is.
- `docs/audit/LOCAL_CHANGES.md` - every deviation from upstream.
- `docs/audit/DEPENDENCY_GRAPH.md` - components and edges.
- `docs/audit/FILE_OWNERSHIP.md` - path -> repo -> deploy map.
- `docs/audit/RISKS.md` - risks and open questions.
- `docs/audit/SECRETS_AND_EXCLUSIONS.md` - what is deliberately excluded.
- `docs/themes/SDDM_THEME.md` - greeter theme + colour gap.
- `AGENTS.md` - rules for contributors/agents.

## Safety

The reference machine is live and single-user. Audit/preservation commands are
read-only. Never run an installer on the host; test on a fresh VM/container. Do
not publish without a secret review.
