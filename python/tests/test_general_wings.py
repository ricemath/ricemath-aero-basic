# Copyright (c) 2026 Kevin J. Rice
"""Given wing reference rows, both Python backends meet the Rust test bounds."""

import math
import struct

import pytest
from pyrmathaerobasic import InvalidInputError
from support import LAYERS, ROOT, layer


@pytest.mark.parametrize("backend", LAYERS)
@pytest.mark.parametrize("small", [False, True])
def test_lifting_line_references(backend: str, *, small: bool) -> None:
    """Every linear and rational nonlinear row meets its declared bound."""
    module = layer(backend)
    suffix = "_f32" if small else ""
    epsilon = 2 ** (-23 if small else -52)
    count = 0
    for line in (ROOT / "tests/data/lifting_line_general.tsv").read_text().splitlines():
        if line.startswith(("#", "function")):
            continue
        f = line.split("\t")
        a = list(map(float, f[3].split(",")))
        if small:
            a = [struct.unpack("f", struct.pack("f", v))[0] for v in a]
        function = getattr(module, f[0] + suffix)
        if f[0] == "lifting_line_general":
            actual = function(a[0], a[1], a[4:], a[2])
        else:
            # Match each float operation of the Rust reference curve in single precision.
            def curve(_station: int, angle: float, args: list = a) -> float:
                def rounded(value: float) -> float:
                    return struct.unpack("f", struct.pack("f", value))[0] if small else value

                return rounded(
                    rounded(args[2] * angle)
                    / rounded(1 + rounded(rounded(args[3] * angle) * angle))
                )

            actual = function(a[0], a[1], a[4:], curve, (0.025, epsilon * 0.5, 20000))
        oracle, k = float(f[5]), float(f[7])
        values = (actual.cl, actual.cdi, actual.moment)
        assert values == tuple(actual)
        assert abs(values[int(f[4])] - oracle) <= k * epsilon * max(0.01, abs(oracle))
        count += 1
    assert count == 63


@pytest.mark.parametrize("backend", LAYERS)
@pytest.mark.parametrize("small", [False, True])
def test_vlm_references(backend: str, *, small: bool) -> None:
    """Camber, spacing, rows, dihedral and moment share the Rust replay tolerance."""
    function = getattr(layer(backend), "vlm_general" + ("_f32" if small else ""))
    for line in (ROOT / "tests/data/vlm_general.tsv").read_text().splitlines():
        if line.startswith(("#", "function")):
            continue
        f = line.split("\t")
        if small and f[1] == "converge_16":
            continue
        a = f[2].split(",")
        options = (
            int(a[5]),
            int(a[6]),
            int(a[7] == "cosine"),
            float(a[4]),
            [] if a[10] == "-" else list(map(float, a[10].split(";"))),
            float(a[8]),
            float(a[9]),
        )
        actual = function(*map(float, a[:4]), options=options)
        oracle = float(f[4])
        values = (actual.cl, actual.cdi, actual.moment)
        assert values == tuple(actual)
        assert abs(values[int(f[3])] - oracle) < (2e-3 if small else 1e-10) * max(1e-3, abs(oracle))


@pytest.mark.parametrize("backend", LAYERS)
@pytest.mark.parametrize("suffix", ["", "_f32"])
def test_errors_and_callback_containment(backend: str, suffix: str) -> None:
    """Bad arguments fail; a callback exception returns with its identity intact."""
    module = layer(backend)
    with pytest.raises(InvalidInputError):
        getattr(module, "lifting_line_general" + suffix)(0, 1, [0.1], 6)
    with pytest.raises(InvalidInputError):
        getattr(module, "vlm_general" + suffix)(8, 1, 0, 0.1, (2, 1, 9, 0, [], 0, 0))
    nonlinear = getattr(module, "lifting_line_nonlinear" + suffix)
    with pytest.raises(InvalidInputError):
        nonlinear(8, 1, [0.1], lambda _j, a: a, (0, 1e-6, 100))
    original = RuntimeError("section failed")

    def curve(_station: int, _angle: float) -> float:
        raise original

    with pytest.raises(RuntimeError) as error:
        nonlinear(8, 1, [0.1], curve, (0.025, 1e-6, 100))
    assert error.value is original
    assert math.isfinite(getattr(module, "lifting_line_general" + suffix)(8, 1, [0.1], 6).cl)
