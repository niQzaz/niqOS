# Package Provenance

`pacman -Qm` (foreign) means "not in the configured sync database". On this
machine all foreign packages were built locally (`Packager: Unknown Packager`),
which is consistent with `paru`/`makepkg` from the AUR or from a git checkout.
It does **not** by itself prove an AUR package name. Verify the recipe before
reinstalling.

## Explicit foreign (17) - `packages/explicit-foreign.txt`

| Package | Version | Upstream URL | Likely source | Confidence |
| --- | --- | --- | --- | --- |
| android-studio | 2026.2.2.9-1 | developer.android.com | AUR / official tarball | M |
| caelestia-cli | 1.1.3-1 | github.com/caelestia-dots/cli | AUR (v1.1.3) | H |
| caelestia-firefox-theme | 1.0.0-1 | github.com/caelestia-dots/caelestia | built from dots `packages/caelestia-firefox-theme` | H |
| caelestia-shell | 2.5.0-1 | github.com/caelestia-dots/shell | AUR (v2.5.0) | H |
| chatgpt-bin | 26.1111.21308-1 | developers.openai.com/codex/app | AUR | M |
| claude-desktop | 4.29.0-1 | claude.com/download | AUR | M |
| darkly-bin | 0.5.41-1 | github.com/Bali10050/darkly | AUR | H |
| mpvpaper | 1.9-1 | github.com/GhostNaN/mpvpaper | AUR | H |
| papirus-folders | 1.14.0-1 | github.com/PapirusDevelopmentTeam/papirus-folders | AUR | H |
| paru | 2.1.0-2 | github.com/morganamilo/paru | AUR | H |
| paru-debug | 2.1.0-2 | github.com/morganamilo/paru | debug symbols (skip) | H |
| pwvucontrol | 0.5.3-2 | github.com/saivert/pwvucontrol | AUR | M |
| qtengine | 0.2.2-1 | github.com/kossLAN/qtengine | AUR | H |
| throne | 1.3.2-1 | throneproj.github.io | AUR | M |
| tlauncher-installer | 1.0-1 | tlauncher.org | local PKGBUILD (upstream .deb) | M |
| tlauncher-installer-debug | 1.0-1 | tlauncher.org | debug symbols (skip) | M |
| unityhub | 3.21.0-1 | unity.com | AUR | M |

`debug` packages are not part of a functional reproduction; drop them.

## Foreign transitive dependencies (6) - `packages/all-foreign.txt`

| Package | Version | Why |
| --- | --- | --- |
| libcava | 1.0.0-1 | Caelestia audio visualiser (`libcava`) |
| libsoup | 2.74.3-4 | legacy dependency of the above toolchain (AUR build) |
| python-materialyoucolor | 3.0.2-1 | Caelestia scheme generation |
| qt6-m3shapes-git | r50.8a6fe89-1 | Caelestia material shapes |
| quickshell-git | 0.3.2.r11.g9b0f339-1 | `qs`, the Caelestia shell runtime |
| ttf-rubik-vf | 2.3.0-3 | Caelestia UI font |

## Explicit native (94)

`packages/explicit-native.txt`. These are repo packages (or packages that were in
a repo at install time). Not all are needed; see `profiles/`.

## AUR clone checkouts (`~/.cache/paru/clone`)

Present: `android-studio, caelestia-cli, caelestia-shell, claude-desktop,
darkly-bin, libcava, libsoup, mpvpaper, papirus-folders, pwvucontrol,
python-materialyoucolor, qt6-m3shapes-git, qtengine, quickshell-git, throne,
ttf-rubik-vf, unityhub` (plus unrelated `openclaude`, `pot-translation`,
`webkit2gtk`). Pinned HEADs are recorded in `upstream/lock.json` where they
matter; others should be read from each `.git` before rebuilding.

## Rule

Do not install the full `system-package-snapshot.txt`. Reproduce from
`profiles/`, then add personal extras deliberately. Pin AUR sources by commit or
tag; never rely on "latest".
