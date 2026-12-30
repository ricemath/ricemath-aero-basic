# Copyright (c) 2026 Kevin J. Rice
"""The compiled module says gil_used = false: importing the package must not turn the GIL on."""

import importlib
import importlib.util
import os
import subprocess
import sys
import sysconfig
from pathlib import Path

HERE = Path(__file__).resolve().parent
_SPEC = importlib.util.spec_from_file_location("gil_probe", HERE / "gil_probe.py")
assert _SPEC is not None
assert _SPEC.loader is not None
gil_probe = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(gil_probe)

FREE = bool(sysconfig.get_config_var("Py_GIL_DISABLED"))


def test_import_keeps_the_gil_state() -> None:
    """In a fresh process the two values are the same; on a free-threaded Python both are False."""
    package = importlib.import_module("pyrmathaerobasic")
    folder = str(Path(str(package.__file__)).resolve().parent.parent)
    env = os.environ | {"PYTHONPATH": folder}
    done = subprocess.run(
        [sys.executable, str(HERE / "gil_probe.py"), "pyrmathaerobasic"],
        cwd=HERE,
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert done.returncode == 0, done.stderr
    before, after = (word == "True" for word in done.stdout.split())
    assert gil_probe.same_or_off(before=before, after=after, free_threaded=FREE)
    if FREE:
        assert (before, after) == (False, False)


def test_compare_rejects_a_wrong_pair() -> None:
    """The compare function refuses a GIL that the import turned on."""
    assert not gil_probe.same_or_off(before=False, after=True, free_threaded=True)
    assert not gil_probe.same_or_off(before=False, after=True, free_threaded=False)
    assert not gil_probe.same_or_off(before=True, after=True, free_threaded=True)
    assert gil_probe.same_or_off(before=True, after=True, free_threaded=False)
