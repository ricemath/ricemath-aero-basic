"""Check the vendored copy of the shared number crate against its SNAPSHOT file.

Usage: check_core_snapshot.py [folder] | --self-test
Each `file <sha256> <path>` line of SNAPSHOT must match a regular file of the folder. A missing,
extra, changed or linked file is refused and named. Standard library only.
"""
import hashlib
import shutil
import sys
from pathlib import Path

DEFAULT = "vendor/generated/num-core"


def listed_files(snap: Path) -> dict[str, str]:
    """Read the path and sha256 of each `file` line of SNAPSHOT."""
    listed = {}
    for line in snap.read_text(encoding="utf-8").splitlines():
        parts = line.split(" ", 2)
        if len(parts) == 3 and parts[0] == "file":
            listed[parts[2]] = parts[1]
    return listed


def listed_problem(root: Path, rel: str, digest: str) -> str | None:
    """Give the problem of one listed file, or None."""
    path = root / rel
    if path.is_symlink() or (path.exists() and not path.is_file()):
        return f"{rel}: linked or not a regular file"
    if not path.exists():
        return f"{rel}: missing"
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        return f"{rel}: changed"
    return None


def check(folder: str | Path) -> list[str]:
    """All problems of the folder."""
    root = Path(folder)
    snap = root / "SNAPSHOT"
    if not snap.is_file():
        return [f"{snap}: missing"]
    listed = listed_files(snap)
    errors = [] if listed else ["SNAPSHOT lists no file"]
    for rel, digest in sorted(listed.items()):
        problem = listed_problem(root, rel, digest)
        if problem:
            errors.append(problem)
    for full in sorted(root.rglob("*")):
        rel = full.relative_to(root).as_posix()
        if full.is_symlink():
            errors.append(f"{rel}: linked")
        elif full.is_file() and rel != "SNAPSHOT" and rel not in listed:
            errors.append(f"{rel}: extra")
    return errors


def self_test() -> None:
    """Make bad copies below target/ and check that each one is refused."""
    base = Path("target/check_core_snapshot_selftest")
    if base.exists():
        shutil.rmtree(base)
    cases = {}
    for name in ("changed", "missing", "extra", "linked"):
        cases[name] = base / name
        shutil.copytree(DEFAULT, cases[name])
    lines = (Path(DEFAULT) / "SNAPSHOT").read_text(encoding="utf-8").splitlines()
    first = next(x.split(" ", 2)[2] for x in lines if x.startswith("file "))
    with (cases["changed"] / first).open("ab") as handle:
        handle.write(b" ")
    (cases["missing"] / first).unlink()
    (cases["extra"] / "extra.txt").write_text("x", encoding="utf-8")
    (cases["linked"] / first).unlink()
    (cases["linked"] / first).symlink_to((Path(DEFAULT) / first).resolve())
    for name, copy in cases.items():
        errors = check(copy)
        if not any(first in e or "extra.txt" in e for e in errors):
            sys.exit(f"check_core_snapshot: self-test: case {name} was not refused")
    if check(DEFAULT):
        sys.exit("check_core_snapshot: self-test: the real folder is refused")
    shutil.rmtree(base)
    print("check_core_snapshot: self-test ok")


def main(argv: list[str]) -> int:
    """Run the check or the self-test."""
    if argv[1:] == ["--self-test"]:
        self_test()
        return 0
    folder = argv[1] if len(argv) > 1 else DEFAULT
    errors = check(folder)
    for error in errors:
        print(f"gate: ERROR: core snapshot: {error}", file=sys.stderr)
    if errors:
        return 1
    print(f"core snapshot: {folder} matches SNAPSHOT")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
