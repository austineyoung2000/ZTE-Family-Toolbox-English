#!/usr/bin/env python3
"""Apply reviewed English display-text patches to the exact original archive.

No toolbox program or command is executed. Inputs remain unmodified.
"""
import argparse
import hashlib
import json
import re
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
META = re.compile(r'\{[^{}]+\}|%(?:[0-9*]|~[a-zA-Z]*[0-9]|%[a-zA-Z]|[a-zA-Z_][a-zA-Z0-9_]*(?::[^%]+)?%)|\^.|[&|<>^()%!"]')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def inventory(root):
    files = {}
    for p in sorted(root.rglob("*")):
        require(not p.is_symlink(), f"Symlink refused: {p}")
        if p.is_file():
            files[p.relative_to(root).as_posix()] = {
                "sha256": sha(p.read_bytes()), "size": p.stat().st_size
            }
    return files


def apply_record(raw, rec):
    name = rec["path"]
    require(sha(raw) == rec["sha256"], f"Unexpected source: {name}")
    enc = rec["encoding"]
    original = raw.decode(enc)
    if "text" in rec:
        require(rec["kind"] == "document", f"Non-document replacement: {name}")
        out = rec["text"].encode(enc)
    else:
        lines = original.splitlines(keepends=True)
        seen = set()
        for n, patches in rec["edits"]:
            require(1 <= n <= len(lines) and n not in seen, f"Invalid line: {name}:{n}")
            seen.add(n)
            line = lines[n-1]
            limit = len(line.rstrip("\r\n"))
            for start, end, replacement, role in reversed(patches):
                require(0 <= start < end <= limit and "\r" not in replacement and "\n" not in replacement,
                        f"Invalid range: {name}:{n}")
                old = line[start:end]
                if role in ("console", "log"):
                    require(rec["kind"] == "batch-display" and META.findall(old) == META.findall(replacement),
                            f"Shell metacharacter mismatch: {name}:{n}")
                    if role == "log":
                        require(len(re.findall(r'\s+', old)) == len(re.findall(r'\s+', replacement)),
                                f"Log token count mismatch: {name}:{n}")
                elif role == "display-value":
                    require(rec["kind"] == "batch-display" and not re.search(r'[&|<>^()%!\r\n"{}]', replacement),
                            f"Unexpected display value: {name}:{n}")
                elif role == "csv-field":
                    require(rec["kind"] == "csv-label" and not re.search(r'[,\[\]&|<>^%!()"]', replacement),
                            f"Unexpected CSV delimiter: {name}:{n}")
                else:
                    require(role == "document" and rec["kind"] == "document", f"Unknown patch role: {role}")
                line = line[:start] + replacement + line[end:]
                limit = start
            lines[n-1] = line
        translated = "".join(lines)
        if rec["kind"] == "csv-label":
            for i, (a,b) in enumerate(zip(original.splitlines(), translated.splitlines())):
                aa,bb = a.split(","),b.split(",")
                require(len(aa) == len(bb), f"CSV column count: {name}:{i+1}")
                if i > 0 or not name.endswith("/dev.csv"):
                    require(aa[:1] == bb[:1] and aa[2:] == bb[2:], f"CSV identifier changed: {name}:{i+1}")
        out = translated.encode(enc)
    require(sha(out) == rec["result_sha256"], f"Unexpected translated output: {name}")
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Exact extracted toolbox root")
    parser.add_argument("destination", type=Path, help="New destination directory")
    args = parser.parse_args()
    src, dst = args.source.resolve(), args.destination.resolve()
    require(src.is_dir(), "Missing source directory")
    require(not dst.exists() and not args.destination.is_symlink(), "Destination must not exist")
    require(src != dst and src not in dst.parents and dst not in src.parents,
            "Destination must be outside source")
    expected = read_json(HERE / "inventory.json")
    actual = inventory(src)
    require(actual == expected, "Source archive inventory differs. No files have been copied.")
    catalog = read_json(HERE / "catalog.json")
    require(catalog["version"] == 2, "Unsupported catalog version")
    records = [rec for part in catalog["parts"] for rec in read_json(HERE / part)]
    require(len(records) == catalog["file_count"], "Incomplete catalog")
    changed = {}
    for rec in records:
        name = rec["path"]
        require(name in expected and name not in changed, f"Unrecognized or repeated path: {name}")
        changed[name] = apply_record((src / name).read_bytes(), rec)
    shutil.copytree(src, dst)
    for name, data in changed.items():
        (dst / name).write_bytes(data)
    result = inventory(dst)
    expected_result = dict(expected)
    for name,data in changed.items():
        expected_result[name] = {"sha256": sha(data), "size": len(data)}
    require(result == expected_result, "Output inventory mismatch; do not use output")
    require(inventory(src) == expected, "Original source unexpectedly changed")
    print(f"Verified {len(result)} files: {len(changed)} translated; {len(result)-len(changed)} byte-identical.")
    print("No toolbox commands or executables were run. Windows runtime testing is still required.")


if __name__ == "__main__":
    main()
