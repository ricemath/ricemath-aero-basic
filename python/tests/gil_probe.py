"""Report `sys._is_gil_enabled()` before and after the import of the package, in a fresh process.

Usage: gil_probe.py PACKAGE. It prints two words, the values before and after the import.
"""

import importlib
import sys


def gil_enabled() -> bool:
    """Return True when the GIL is on (a Python with no such function always has it)."""
    probe = getattr(sys, "_is_gil_enabled", None)
    return True if probe is None else bool(probe())


def same_or_off(*, before: bool, after: bool, free_threaded: bool) -> bool:
    """Return True when the import did not turn the GIL on."""
    return before == after and (not free_threaded or not after)


def main() -> None:
    """Import the package and print the two values."""
    before = gil_enabled()
    importlib.import_module(sys.argv[1])
    print(before, gil_enabled())


if __name__ == "__main__":
    main()
