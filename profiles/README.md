# Profiles

Profiles are curated, reviewed package sets. They are **not** a dump of the
machine: the reference system has 1145 installed packages, most of them
transitive dependencies or personal extras.

- `desktop.txt` - the pieces required for the captured desktop to work
  (Hyprland, Caelestia shell/CLI, SDDM, audio, fonts, core tools, wallpaper).
- `development.txt` - optional editors/IDEs/toolchains.
- `apps.txt` - optional user applications.
- `hardware-amd.txt` - reference machine GPU/CPU.
- `hardware-mt7902.txt` - reference machine Wi-Fi (see the accompanying config).
- `hardware-intel.txt`, `hardware-nvidia.txt` - **unverified** templates.

Package lists use plain `name` lines; `#` starts a comment. A helper to install
a profile lives in `installer/` (skeleton, not yet implemented). Until then:

```fish
paru -S --needed (grep -vE '^\s*(#|$)' profiles/desktop.txt)
```

`packages/system-package-snapshot.txt` is an exact `pacman -Q` snapshot from the
reference machine, kept for diffing/analysis. It is **not** authoritative and
must not be installed blindly.
