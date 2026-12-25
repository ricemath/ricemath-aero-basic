# Copyright (c) 2026 Kevin J. Rice
"""Given the replay rows, when 4 threads run them, then each result has the bits of one thread."""

import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import pytest
from support import LAYERS, layer, outcome, rows


@pytest.mark.parametrize("name", LAYERS)
def test_four_threads_have_the_bits_of_one_thread(name: str) -> None:
    """Four threads over all rows give the results of a run in one thread, row by row."""
    module = layer(name)
    lines = rows()
    single = [outcome(module, row) for row in lines]
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(lambda row: outcome(module, row), lines))
    assert results == single


def test_the_import_does_not_turn_the_gil_on() -> None:
    """When the GIL is off before the import of the module, it is still off after it."""
    is_enabled = getattr(sys, "_is_gil_enabled", None)
    if is_enabled is None or is_enabled():
        pytest.skip("no free-threaded run: the GIL is on or sys._is_gil_enabled is missing")
    layer("_native_pyo3")
    assert not is_enabled()
