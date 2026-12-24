"""Fail when a tracked file is a scratch, build or compiled leftover.

Run from the repository root (the gate does this). By default the list is every file
under the folder, except `target/` and `.git/`, which is the file list of a copy without
git. With `--stdin`, the paths come from standard input: the gate pipes `git ls-files`
into it when git is present. `--self-test` checks the pattern rules themselves.
Standard library only.
"""

import fnmatch
import os
import sys
from pathlib import Path

# Directory names (any depth) that must never be tracked.
DIR_GLOBS = (".scratch*", "obj")
# Path prefixes that must never be tracked.
PREFIXES = ("perl/blib/", "python/build/")
# Whole paths or path globs that must never be tracked.
PATH_GLOBS = ("perl/pm_to_blib", "perl/MYMETA.*")
# File-name globs that must never be tracked, at any depth.
NAME_GLOBS = ("*.orig", "*.tmp", ".grok-write-*")
# Extensions of compiled or built output.
EXTENSIONS = (".o", ".so", ".a", ".dll", ".exe", ".class", ".pyc")


def dir_reason(path: str) -> str | None:
    """Return why a path sits inside a forbidden folder, or None."""
    for part in path.split("/")[:-1]:
        for glob in DIR_GLOBS:
            if fnmatch.fnmatchcase(part, glob):
                return f"inside a {glob} folder"
    for prefix in PREFIXES:
        if path.startswith(prefix):
            return f"under {prefix}"
    return None


def name_reason(path: str) -> str | None:
    """Return why a file name or path is forbidden, or None."""
    name = path.rsplit("/", 1)[-1]
    for glob in PATH_GLOBS:
        if fnmatch.fnmatchcase(path, glob):
            return f"matches {glob}"
    for glob in NAME_GLOBS:
        if fnmatch.fnmatchcase(name, glob):
            return f"matches {glob}"
    for extension in EXTENSIONS:
        if name.endswith(extension):
            return f"ends in {extension}"
    return None


def bad_reason(path: str) -> str | None:
    """Return why a tracked path is bad, or None when it is allowed."""
    return dir_reason(path) or name_reason(path)


def walk_copy() -> list[str]:
    """Return every file under the folder, leaving out target/ and .git/."""
    paths = []
    for root, dirs, files in os.walk("."):
        dirs[:] = [d for d in dirs if d not in ("target", ".git")]
        for name in files:
            relative = (Path(root) / name).relative_to(".")
            paths.append(relative.as_posix())
    return sorted(paths)


def self_test() -> None:
    """Check the rules on one path of each kind, and on allowed paths."""
    bad = [
        "perl/MYMETA.json",
        "perl/MYMETA.yml",
        "perl/pm_to_blib",
        "perl/blib/lib/X.pm",
        "python/build/x",
        "obj/a.txt",
        "src/obj/a.txt",
        ".scratch-1/a",
        "a/b.orig",
        "notes.tmp",
        ".grok-write-7",
        "x/y.o",
        "lib/z.so",
        "q.a",
        "w.dll",
        "e.exe",
        "J.class",
        "m.pyc",
    ]
    good = ["perl/Makefile.PL", "src/lib.rs", "tools/gate.sh", "docs/objects.md", "perl/blib.txt"]
    for path in bad:
        if bad_reason(path) is None:
            message = f"self-test: {path} should be refused"
            raise SystemExit(message)
    for path in good:
        if bad_reason(path) is not None:
            message = f"self-test: {path} should be allowed"
            raise SystemExit(message)
    print(f"self-test: {len(bad)} refused, {len(good)} allowed")


def main(argv: list[str]) -> int:
    """Check the tracked files, or the paths on standard input with --stdin."""
    if "--self-test" in argv:
        self_test()
        return 0
    if "--stdin" in argv:
        paths = [line.strip() for line in sys.stdin if line.strip()]
    else:
        paths = walk_copy()
    refused = []
    for path in paths:
        reason = bad_reason(path)
        if reason is not None:
            refused.append(path)
            print(f"gate: ERROR: tracked scratch or build file: {path} ({reason})", file=sys.stderr)
    if refused:
        message = (
            f"gate: ERROR: {len(refused)} tracked scratch or build file(s); "
            "git rm them and add a .gitignore pattern"
        )
        raise SystemExit(message)
    print(f"tracked files: {len(paths)} checked, none is a scratch or build file")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
