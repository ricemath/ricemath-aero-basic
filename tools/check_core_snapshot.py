"""Check the vendored copy of the shared number crate against its SNAPSHOT file.

Usage: check_core_snapshot.py [folder] | --self-test
Each `file <sha256> <path>` line of SNAPSHOT must match a regular file of the folder. A missing,
extra, changed or linked file is refused and named. Standard library only.
"""
import hashlib
import os
import shutil
import sys
from pathlib import Path

DEFAULT = "vendor/generated/num-core"


def check(folder):
    root = Path(folder)
    snap = root / "SNAPSHOT"
    if not snap.is_file():
        return [f"{snap}: missing"]
    errors = []
    listed = {}
    for line in snap.read_text(encoding="utf-8").splitlines():
        parts = line.split(" ", 2)
        if len(parts) == 3 and parts[0] == "file":
            listed[parts[2]] = parts[1]
    if not listed:
        errors.append("SNAPSHOT lists no file")
    for rel, digest in sorted(listed.items()):
        path = root / rel
        if path.is_symlink() or (path.exists() and not path.is_file()):
            errors.append(f"{rel}: linked or not a regular file")
        elif not path.exists():
            errors.append(f"{rel}: missing")
        elif hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            errors.append(f"{rel}: changed")
    for dirpath, dirnames, filenames in os.walk(root):
        for name in list(dirnames) + filenames:
            full = Path(dirpath) / name
            rel = full.relative_to(root).as_posix()
            if full.is_symlink():
                errors.append(f"{rel}: linked")
            elif full.is_file() and rel != "SNAPSHOT" and rel not in listed:
                errors.append(f"{rel}: extra")
    return errors


def self_test():
    base = Path("target/check_core_snapshot_selftest")
    if base.exists():
        shutil.rmtree(base)
    cases = {}
    for name in ("changed", "missing", "extra", "linked"):
        copy = base / name
        shutil.copytree(DEFAULT, copy)
        cases[name] = copy
    first = next(l.split(" ", 2)[2] for l in (Path(DEFAULT) / "SNAPSHOT").read_text().splitlines()
                 if l.startswith("file "))
    with open(cases["changed"] / first, "ab") as f:
        f.write(b" ")
    (cases["missing"] / first).unlink()
    (cases["extra"] / "extra.txt").write_text("x")
    (cases["linked"] / first).unlink()
    os.symlink(Path(DEFAULT).resolve() / first, cases["linked"] / first)
    for name, copy in cases.items():
        errs = check(copy)
        if not any(first in e or "extra.txt" in e for e in errs):
            sys.exit(f"check_core_snapshot: self-test: case {name} was not refused")
    if check(DEFAULT):
        sys.exit("check_core_snapshot: self-test: the real folder is refused")
    shutil.rmtree(base)
    print("check_core_snapshot: self-test ok")


def main(argv):
    if argv[1:] == ["--self-test"]:
        self_test()
        return 0
    folder = argv[1] if len(argv) > 1 else DEFAULT
    errors = check(folder)
    for e in errors:
        print(f"gate: ERROR: core snapshot: {e}", file=sys.stderr)
    if errors:
        return 1
    print(f"core snapshot: {folder} matches SNAPSHOT")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
