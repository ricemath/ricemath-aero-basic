# Copyright (c) 2026 Kevin J. Rice
"""Given each fixture row, when a layer calculates it, then bits and errors equal the Rust core."""

from concurrent.futures import ThreadPoolExecutor

import pytest
from pyrmathaerobasic import _types
from support import LAYERS, function_name, layer, outcome, rows


@pytest.mark.parametrize("name", LAYERS)
def test_every_fixture_row_has_the_bits_of_the_core(name: str) -> None:
    """Each row gives the result bits, or the status and the argument name, of the core."""
    module = layer(name)
    lines = rows()
    assert {function_name(row) for row in lines} == set(_types.FORMS)
    differences = [
        (
            function_name(row),
            row[3],
            outcome(module, row),
            (row[5], int(row[6]), row[7]),
        )
        for row in lines
        if outcome(module, row) != (row[5], int(row[6]), row[7])
    ]
    assert not differences, f"{len(differences)} rows differ: {differences[:5]}"


@pytest.mark.parametrize("name", LAYERS)
def test_eight_threads_have_the_bits_of_the_core(name: str) -> None:
    """The layers keep no state between calls: parallel calls give the same bits and errors."""
    module = layer(name)
    lines = rows()
    with ThreadPoolExecutor(max_workers=8) as pool:
        results = list(pool.map(lambda row: outcome(module, row), lines))
    assert results == [(row[5], int(row[6]), row[7]) for row in lines]
