# AGENTS.md

Instructions and context for anyone (human or AI) working on **niqOS**, a
reproducible personal Arch Linux + Hyprland/Caelestia desktop.

## Current state

- Phase: **NIQ-01** (safe configuration preservation), status `READY_FOR_REVIEW`.
- NIQ-00 audit is `ACCEPTED`. NIQ-02 (installer) is not implemented.
- The reference machine is live and must not be modified by audit/preservation
  tasks. There is one user (`niq`) and no spare disk for experiments.

## Hard rules

1. **Do not modify the live environment** (`~/.config`, `~/.local`, `/etc`,
   `/usr/share`, packages, services) unless the task explicitly says to install
   or apply. Capture and patch generation are read-only.
2. **Never install packages** or upgrade the system as part of audit work. Never
   do a partial upgrade.
3. **No broad sudo.** Reproduce at most the single-command rule in
   `configs/system/sddm/sudoers.d/`. Never `NOPASSWD: ALL`.
4. **Do not unmask sleep** targets; that is intentional.
5. **Never `pip install PySide6`.** Wallfliper requires the distro `pyside6` so
   its Qt matches `layer-shell-qt`.
6. **No secrets or personal data.** See `docs/audit/SECRETS_AND_EXCLUSIONS.md`.
   Do not commit keys, tokens, Wi-Fi profiles, app data, avatars, media, caches,
   machine-id or partition UUIDs.
7. **Do not publish** the repo or push anywhere without explicit instruction.
8. **Do not run the installer on the host.** Test on a fresh VM/container.
9. **Preserve local behaviour byte-for-byte** unless the task asks for a fix.
   The `sleep 3 &` restore quirk is preserved on purpose (see risks).
10. **Status honesty.** Never mark a milestone `ACCEPTED` until it was verified
    end-to-end. Use the vocabulary below.

Status vocabulary: `NOT_STARTED`, `IN_PROGRESS`, `PARTIAL`, `BLOCKED`,
`READY_FOR_REVIEW`, `ACCEPTED`.

## Repository map

```
configs/managed/    deployable user config (localized at apply time)
configs/hardware/   opt-in hardware workarounds (MT7902, AMD)
configs/personal/   paths/app refs (localized, not transplanted blindly)
configs/system/     /etc and /usr/local files (privileged step)
configs/generated/  snapshots of generated output; never deploy
patches/            upstream deltas (caelestia-shell, wallfliper)
upstream/lock.json  pinned commits/tags/artifacts
profiles/           curated package sets
packages/           explicit lists, full snapshot, provenance
manifest/           manifest.json, exclusions, tooling inputs
scripts/            capture, patches, localize, manifest, secret scan
docs/               audit, architecture, theme, reproducibility
installer/          skeleton only (NIQ-02)
```

Start with: `README.md`, `ROADMAP.md`, `STATUS.json`,
`docs/audit/SYSTEM_AUDIT.md`, `docs/audit/LOCAL_CHANGES.md`,
`docs/architecture/INTEGRATION.md`, `upstream/lock.json`.

## Standard workflow after editing configs

```bash
scripts/capture-configs.sh          # read-only copy from the live system
scripts/gen-patches.sh              # regenerate caelestia + wallfliper patches
scripts/localize.sh /home/<user>    # verify no /home/niq leaks (temp dir)
scripts/gen-manifest.py             # update manifest/manifest.json
scripts/secret-scan.sh              # must pass
scripts/verify-manifest.py          # must pass
```

Then commit logically (audit docs vs capture vs tooling). Do not commit
generated build output (`build/`, `__pycache__`, `*.pyc`, package tarballs).

## Pinned facts (see `upstream/lock.json` for the full set)

- Hyprland 0.57.2, Qt 6.12.1, SDDM 0.21.0, `quickshell-git` 0.3.2.r11.g9b0f339.
- caelestia-shell v2.5.0 = commit `d999d4878ee4cec134168e60d913714566a8cfa6`,
  tarball sha256 `6bef9feff9f9c6afeb6fdf0b9bb1cfc3cfd7dff4c2a020e8079d6720975f3b6a`.
- caelestia-cli v1.1.3 = commit `82265df3665b40184e8bdc2165541e072c5a4971`.
- caelestia-dots = `c034621845453260b245692b13ce514e7371d735`.
- wallfliper = `83a5a72482ccc861e8eead6d20cbc6400e73ecf8` + local patch.
- caelestia-sddm = `dd69abbb7eb122546cbabe84e116ba03e67a4ccc` (`themes/locklike`).

## Verifying patches

```bash
tmp=$(mktemp -d); cp -a /etc/xdg/quickshell/caelestia/. "$tmp/"
(cd "$tmp" && patch -p1 --dry-run < patches/caelestia-shell/0001-niq-local-overrides.patch)
tmp=$(mktemp -d); git -C ~/wallfliper archive 83a5a72 | tar -x -C "$tmp"
(cd "$tmp" && patch -p1 --dry-run < patches/wallfliper/0001-caelestia-sync.patch)
```

## Style

- Docs: concise technical English, ASCII only, no emojis.
- No comments in code unless they explain a non-obvious constraint.
- Keep patches minimal and rebase-friendly; avoid reformatting unrelated lines.
- Prefer scripts over manual steps; make them idempotent and `set -euo pipefail`.

## Known open questions

See `docs/audit/RISKS.md` (sudoers source, Anurati font, SDDM colour sync,
restore-delay fix, shell base verification). Ask rather than guess.

## Token-efficient development

- Start with STATUS.json and the relevant ROADMAP.md item. Read the required
  project context above; inspect other files only as needed. Do not repeat
  a full audit or create another roadmap without a reason.
- Complete one concrete task at a time. Prioritize working functionality;
  reuse components, avoid unrelated refactoring, and do not expand scope.
- Do not change protected data, schemas, or public contracts without approval.
- Search code instead of reading every file. Use scripts for bulk processing
  and repeatable checks; process only new or changed records when safe.
- Do not print entire changed files in chat or repeat known information.
  Update existing documentation and status selectively; avoid duplicate logs.
- Run relevant tests and mandatory regression checks. Never claim an unrun
  test passed. Report PASS, FAIL, NOT_RUN or BLOCKED accurately, including
  the exact blocker and smallest next step. Do not weaken acceptance criteria.
- Follow existing branch, commit, PR and approval rules. The hard rules above,
  manifest integrity, secret scanning and VM-only installer tests take priority.
- Final summary: at most 150 words unless mandatory reporting requires more.
  Include implementation, checks, remaining work and commit SHA if created.
