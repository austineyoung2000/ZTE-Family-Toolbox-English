#!/usr/bin/env python3
"""Create a new, partial English-localized copy. Never run toolbox commands."""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED = {"中兴家族工具箱.bat", "bin/conf/fixed.bat"}


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Original extracted toolbox folder")
    parser.add_argument("destination", type=Path, help="New folder (must not exist)")
    args = parser.parse_args()
    source = args.source.resolve(strict=True)
    destination = args.destination.resolve()
    if not source.is_dir():
        raise SystemExit("Source must be an extracted toolbox directory.")
    if destination.exists() or destination.is_relative_to(source) or source.is_relative_to(destination):
        raise SystemExit("Use a new destination directory outside the original source folder.")
    if any(p.is_symlink() for p in source.rglob("*")):
        raise SystemExit("Refusing to copy an archive containing symbolic links.")
    spec = json.loads((HERE / "main-menu.json").read_text(encoding="utf-8"))
    if {f["path"] for f in spec["files"]} != EXPECTED:
        raise SystemExit("Unexpected file in translation catalog.")
    planned = {}
    for item in spec["files"]:
        path = item["path"]
        raw = (source / path).read_bytes()
        if digest(raw) != item["sha256"]:
            raise SystemExit(f"Unrecognized source version: {path}. No files were changed.")
        enc = item["encoding"]
        lines = raw.decode(enc).splitlines(keepends=True)
        for edit in item["edits"]:
            i = edit["line"] - 1
            old = lines[i]
            if not old.endswith("\r\n") or digest(old[:-2].encode(enc)) != edit["original_line_sha256"]:
                raise SystemExit(f"Unexpected source line {i + 1}: {path}")
            new = edit["replacement"]
            if "\r" in new or "\n" in new:
                raise SystemExit("Unexpected line break in translation.")
            lines[i] = new + "\r\n"
        planned[path] = "".join(lines).encode(enc)
    # Write only after the source and all selected lines passed their checks.
    shutil.copytree(source, destination)
    for name, content in planned.items():
        (destination / name).write_bytes(content)
    print(f"Created partial localization in {destination}")
    print("Do not use this unfinished localization on a connected device.")


if __name__ == "__main__":
    main()
