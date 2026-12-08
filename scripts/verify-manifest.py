#!/usr/bin/env python3
"""Verify the working tree against manifest/manifest.json.

Usage: scripts/verify-manifest.py [--quiet]
Exit codes: 0 ok, 1 mismatch, 2 manifest missing.
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "manifest" / "manifest.json"


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    quiet = "--quiet" in sys.argv[1:]
    if not MANIFEST.is_file():
        print(f"manifest missing: {MANIFEST}", file=sys.stderr)
        return 2
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    expected = {e["path"]: e for e in data["files"]}

    problems: list[str] = []
    for rel, ent in expected.items():
        p = ROOT / rel
        if not p.is_file():
            problems.append(f"MISSING  {rel}")
            continue
        st = p.stat()
        if st.st_size != ent["size"]:
            problems.append(f"SIZE     {rel}: {st.st_size} != {ent['size']}")
            continue
        if format(st.st_mode & 0o777, "04o") != ent["mode"]:
            problems.append(
                f"MODE     {rel}: {format(st.st_mode & 0o777, '04o')} != {ent['mode']}"
            )
        if sha256(p) != ent["sha256"]:
            problems.append(f"HASH     {rel}")

    # Extra files not in the manifest (ignored dirs are not walked here).
    skip = {".git", "build", "__pycache__", "manifest"}
    actual = set()
    for p in ROOT.rglob("*"):
        if not p.is_file():
            continue
        rel = p.relative_to(ROOT).as_posix()
        if rel == "manifest/manifest.json":
            continue
        if any(part in skip for part in p.relative_to(ROOT).parts[:1]):
            continue
        actual.add(rel)
    for rel in sorted(actual - set(expected)):
        problems.append(f"EXTRA    {rel}")

    if problems:
        for line in problems:
            print(line)
        print(f"\n{len(problems)} problem(s)", file=sys.stderr)
        return 1

    if not quiet:
        print(f"ok: {len(expected)} files match manifest ({data['generated_at']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
