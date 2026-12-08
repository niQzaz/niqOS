# Secrets and Exclusions Policy

This repository is intended to be publishable. Anything that could authenticate,
identify the machine, or leak personal data stays out.

## Hard exclusions (never commit)

- SSH keys/config, GPG keys/trust DB, `~/.local/share/keyrings`, `~/.pki`,
  `~/.gnupg`, `~/.password-store`, browser key stores.
- Wi-Fi/EAP/VPN credentials: `/etc/NetworkManager/system-connections/*`,
  `*.nmconnection`, VPN private keys, WireGuard configs.
- Tokens/API keys: shell history, `.env`, cloud/CLI credential files
  (`~/.config/gh`, `~/.aws`, `~/.config/gcloud`, `~/.npmrc`, `~/.pypirc`,
  `~/.docker/config.json`, Android `adbkey`, `~/.git-credentials`).
- Browser profiles, cookies, sessions, Obsidian vaults, Telegram/Throne data,
  Unity/TLauncher/JetBrains app data, notification databases.
- Machine identity: `/etc/machine-id`, `dbus-machine-id`, partition/filesystem
  UUIDs, hostname-specific certificates.
- Personal media/avatars: `~/.face`, wallpapers, videos, screenshots, caches.
- Build artifacts and caches: `__pycache__`, `*.pyc`, AUR `pkg/`, `src/`,
  package tarballs, model caches.

The captured config set was reviewed file by file: it contains paths, colours
and app preferences only. `fish_variables` and `Throne.desktop` contain
`/home/niq` paths (personal, not secret).

## Secret scan

`scripts/secret-scan.sh` greps tracked/captured text files for common patterns
(private keys, tokens, passwords, bearer headers, connection strings, long
secret assignments) and fails on a match. It is intentionally noisy-but-strict:
review false positives before adding an allowlist.

Rules:

1. Run `scripts/secret-scan.sh` before every commit that touches `configs/`,
   `docs/`, `patches/` or `scripts/`.
2. `scripts/verify-manifest.py` also re-hashes files; a mismatch means the tree
   changed after capture (re-run capture or update the manifest deliberately).
3. Never paste secrets into issues/PRs either.

## Git history

`~/niqOS` had **no commits** before this work, so there is no history to scrub.
If a secret is ever committed, rotate the credential first, then rewrite history
(`git filter-repo`); deleting the file in a new commit is not enough.

## Privileged files

`/etc/sudoers` is root-only (0440). Only the *proposed* rule fragment is stored
(`configs/system/sddm/sudoers.d/caelestia-wallfliper.fragment`). It contains no
secret, but treat it as security-sensitive and review before installing.

## Third-party assets

- SDDM theme tree and Wallfliper/QML sources are not copied; they are pinned by
  upstream commit (`upstream/lock.json`) and fetched/built by the installer.
- The Anurati font is **not** included. Verify its license before adding it.
- Wallpaper media is not included (copyright + size).

## What *is* intentionally included

- Colour values (`#rrggbb`), layout/shortcut settings, package names/versions,
  upstream commit hashes, absolute `/home/niq` paths (personal profile).
