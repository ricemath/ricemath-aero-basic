# Copyright (c) 2026 Kevin J. Rice
"""Given the atmosphere reference rows, when both layers calculate them, then they agree."""

import math

import pytest
from pyrmathaerobasic import _types
from support import LAYERS, ROOT, layer

ROWS = [
    line.split("\t")
    for line in (ROOT / "tests/fixtures/atmosphere.tsv").read_text().splitlines()
    if not line.startswith(("#", "function"))
]


def close(got: float, want: float, rel: float, absolute: float = 0.0) -> bool:
    """Test with the relative and absolute bounds of the Rust test."""
    return abs(got - want) <= max(rel * abs(want), absolute)


@pytest.mark.parametrize("backend", LAYERS)
def test_reference_rows(backend: str) -> None:
    """Every reference row meets the bound of tests/atmosphere.rs."""
    module = layer(backend)
    for name, case, args, value in ROWS:
        a = [float(v) for v in args.split(",")]
        want = float(value)
        if name == "standard_atmosphere":
            got = module.standard_atmosphere(a[0])
            assert isinstance(got, _types.Atmosphere)
            assert close(got[["T", "P", "rho", "a"].index(case)], want, 1e-12), (name, case, a)
        elif name in {"geopotential_altitude", "geometric_altitude", "prandtl_glauert"}:
            assert close(getattr(module, name)(*a), want, 1e-14, 1e-9), (name, a)
        else:
            assert close(getattr(module, name)(*a), want, 0.0, 1e-7), (name, a)


@pytest.mark.parametrize("backend", LAYERS)
def test_f32_and_invalid_input(backend: str) -> None:
    """The single-precision form works, and an altitude out of range raises."""
    module = layer(backend)
    sea = module.standard_atmosphere_f32(0.0)
    assert math.isclose(sea.pressure, 101325.0, rel_tol=1e-5)
    assert math.isclose(sea.temperature, 288.15, rel_tol=1e-5)
    assert math.isclose(sea.density, 1.225, rel_tol=1e-4)
    assert math.isclose(sea.speed_of_sound, 340.294, rel_tol=1e-4)
    with pytest.raises(_types.InvalidInputError):
        module.standard_atmosphere(90000.0)
    with pytest.raises(_types.InvalidInputError):
        module.prandtl_glauert(1.0, 1.5)
