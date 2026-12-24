#!/usr/bin/env python3
"""Fail when a tracked file is a scratch, build or compiled leftover.

Run from the repository root (the gate does this). With git, the file list is
`git ls-files`. In a copy without git, the list is every file under the folder,
except `target/` and `.git/`. Use `--stdin` to check a list of paths read from
standard input, and `--self-test` to check the pattern rules themselves.
Standard library only.
"""
import fnmatch
import os
import subprocess
import sys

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


def bad_reason(path):
    """Return why a tracked path is bad, or None when it is allowed."""
    parts = path.split("/")
    name = parts[-1]
    for part in parts[:-1]:
        for glob in DIR_GLOBS:
            if fnmatch.fnmatchcase(part, glob):
                return f"inside a {glob} folder"
    for prefix in PREFIXES:
        if path.startswith(prefix):
            return f"under {prefix}"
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


def tracked_paths():
    """Return the file list: git's index, or the files of a copy without git."""
    if os.path.exists(".git"):
        listing = subprocess.run(["git", "ls-files", "-z"], capture_output=True, check=False)
        if listing.returncode == 0:
            return [p for p in listing.stdout.decode("utf-8", "replace").split("\0") if p]
    paths = []
    for root, dirs, files in os.walk("."):
        dirs[:] = [d for d in dirs if d not in ("target", ".git")]
        for name in files:
            paths.append(os.path.relpath(os.path.join(root, name), ".").replace(os.sep, "/"))
    return sorted(paths)


def self_test():
    """Check the rules on one path of each kind, and one good path."""
    bad = [
        "perl/MYMETA.json", "perl/MYMETA.yml", "perl/pm_to_blib", "perl/blib/lib/X.pm",
        "python/build/x", "obj/a.txt", "src/obj/a.txt", ".scratch-1/a", "a/b.orig",
        "notes.tmp", ".grok-write-7", "x/y.o", "lib/z.so", "q.a", "w.dll", "e.exe",
        "J.class", "m.pyc",
    ]
    good = ["perl/Makefile.PL", "src/lib.rs", "tools/gate.sh", "docs/objects.md", "perl/blib.txt"]
    for path in bad:
        if bad_reason(path) is None:
            raise SystemExit(f"self-test: {path} should be refused")
    for path in good:
        if bad_reason(path) is not None:
            raise SystemExit(f"self-test: {path} should be allowed")
    print(f"self-test: {len(bad)} refused, {len(good)} allowed")


def main(argv):
    if "--self-test" in argv:
        self_test()
        return 0
    if "--stdin" in argv:
        paths = [line.strip() for line in sys.stdin if line.strip()]
    else:
        paths = tracked_paths()
    refused = [(p, bad_reason(p)) for p in paths if bad_reason(p) is not None]
    for path, reason in refused:
        print(f"gate: ERROR: tracked scratch or build file: {path} ({reason})", file=sys.stderr)
    if refused:
        raise SystemExit(f"gate: ERROR: {len(refused)} tracked scratch or build file(s); "
                         "git rm them and add a .gitignore pattern")
    print(f"tracked files: {len(paths)} checked, none is a scratch or build file")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
