#!/usr/bin/python
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path

HOME = Path("/home/niq")
STATE = HOME / ".config/wallfliper/state.json"
ASSETS = Path("/usr/share/sddm/themes/caelestia/assets")

VIDEO_EXTS = {".mp4", ".webm", ".mkv", ".mov", ".m4v", ".avi"}
IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}
MAX_VIDEO = 250 * 1024 * 1024
MAX_IMAGE = 50 * 1024 * 1024


def fail(message):
    print(f"wallfliper-sddm-sync: {message}", file=sys.stderr)
    return 1


def main():
    check_only = sys.argv[1:] == ["--check"]
    if sys.argv[1:] and not check_only:
        return fail("unknown argument")

    try:
        state = json.loads(STATE.read_text(encoding="utf-8"))
        kind = state.get("kind")
        source = Path(state["path"]).resolve(strict=True)

        # Do not allow paths outside the user's home directory.
        source.relative_to((HOME / "Pictures/wallpapers").resolve())

        if not source.is_file():
            return fail("source is not a regular file")

        ext = source.suffix.lower()
        allowed = VIDEO_EXTS if kind == "video" else IMAGE_EXTS if kind == "image" else set()
        if ext not in allowed:
            return fail("file extension does not match a supported wallpaper type")

        limit = MAX_VIDEO if kind == "video" else MAX_IMAGE
        if source.stat().st_size > limit:
            return fail("wallpaper exceeds the size limit")

        if check_only:
            print(f"State: {STATE}")
            print(f"Type: {kind}")
            print(f"Source: {source}")
            print(f"Size: {source.stat().st_size} bytes")
            print(f"Destination: {ASSETS / ('background' + ext if kind == 'video' else 'background')}")
            return 0

        if os.geteuid() != 0:
            return fail("must be run as root")

        if not ASSETS.is_dir() or ASSETS.is_symlink():
            return fail("theme assets directory is missing or invalid")
        if ASSETS.stat().st_uid != 0 or ASSETS.stat().st_mode & 0o022:
            return fail("theme assets directory ownership or permissions are unsafe")

        destination = ASSETS / (f"background{ext}" if kind == "video" else "background")

        fd, temporary = tempfile.mkstemp(prefix=".wallfliper-", dir=ASSETS)
        try:
            with os.fdopen(fd, "wb") as output, source.open("rb") as input_file:
                shutil.copyfileobj(input_file, output)
            os.chmod(temporary, 0o644)
            os.replace(temporary, destination)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)

        # Remove obsolete video variants only after a successful copy.
        for old_ext in VIDEO_EXTS:
            old = ASSETS / f"background{old_ext}"
            if old != destination and (old.exists() or old.is_symlink()):
                old.unlink()

        print(f"Synced {kind}: {source.name} -> {destination.name}")
        return 0

    except (OSError, ValueError, KeyError, TypeError, json.JSONDecodeError) as exc:
        return fail(str(exc))


if __name__ == "__main__":
    raise SystemExit(main())

