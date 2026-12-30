# Copyright (c) 2026 Kevin J. Rice
"""The compiled module says gil_used = false: importing the package must not turn the GIL on."""

import importlib
import multiprocessing
import sys
import sysconfig
from pathlib import Path

HERE = Path(__file__).resolve().parent
import gil_probe

FREE = bool(sysconfig.get_config_var("Py_GIL_DISABLED"))


def test_import_keeps_the_gil_state() -> None:
    """In a fresh process the two values are the same; on a free-threaded Python both are False."""
    importlib.import_module("pyrmathaerobasic")
    with multiprocessing.get_context("spawn").Pool(1) as pool:
        before, after = pool.apply(gil_probe.probe, ("pyrmathaerobasic",))
    assert gil_probe.same_or_off(before=before, after=after, free_threaded=FREE)
    if FREE:
        assert (before, after) == (False, False)


def test_compare_rejects_a_wrong_pair() -> None:
    """The compare function refuses a GIL that the import turned on."""
    assert not gil_probe.same_or_off(before=False, after=True, free_threaded=True)
    assert not gil_probe.same_or_off(before=False, after=True, free_threaded=False)
    assert not gil_probe.same_or_off(before=True, after=True, free_threaded=True)
    assert gil_probe.same_or_off(before=True, after=True, free_threaded=False)
