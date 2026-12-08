#!/usr/bin/env python3
"""Generate manifest/manifest.json: sha256 + size + mode for every tracked file.

Usage: scripts/gen-manifest.py
"""
from __future__ import annotations

import hashlib
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXCLUSIONS = ("manifest/manifest.json",)
SKIP_DIRS = {".git", "build", "__pycache__"}
SKIP_SUFFIXES = {".pyc", ".pyo"}
SKIP_NAMES = {".DS_Store"}


def excluded(rel: str) -> bool:
    return rel in EXCLUSIONS


def walk() -> list[Path]:
    out: list[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = sorted(d for d in dirnames if d not in SKIP_DIRS)
        for name in sorted(filenames):
            p = Path(dirpath) / name
            rel = p.relative_to(ROOT).as_posix()
            if excluded(rel) or p.suffix in SKIP_SUFFIXES or name in SKIP_NAMES:
                continue
            out.append(p)
    return out


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    files = []
    total = 0
    for p in walk():
        st = p.stat()
        files.append(
            {
                "path": p.relative_to(ROOT).as_posix(),
                "sha256": sha256(p),
                "size": st.st_size,
                "mode": format(st.st_mode & 0o777, "04o"),
            }
        )
        total += st.st_size

    manifest = {
        "schema": 1,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "file_count": len(files),
        "total_bytes": total,
        "excluded": list(EXCLUSIONS),
        "files": files,
    }
    out = ROOT / "manifest" / "manifest.json"
    out.write_text(json.dumps(manifest, indent=2, sort_keys=False) + "\n", encoding="utf-8")
    print(f"wrote {out.relative_to(ROOT)} ({len(files)} files, {total} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
