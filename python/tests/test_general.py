# Copyright (c) 2026 Kevin J. Rice
"""Replay the expanded wing references in place through both Python layers."""

import math
from collections.abc import Iterator

import pytest
from support import LAYERS, ROOT, layer


def references(name: str) -> Iterator[list[str]]:
    """Read independent reference rows without copying their values."""
    for line in (ROOT / "tests/data" / name).read_text().splitlines():
        if not line.startswith(("#", "function")):
            yield line.split("\t")


@pytest.mark.parametrize("backend", LAYERS)
@pytest.mark.parametrize("single", [False, True])
def test_general_references(backend: str, *, single: bool) -> None:
    """Both precisions meet the Rust reference bounds for all three wing solvers."""
    module = layer(backend)
    suffix = "_f32" if single else ""
    for row in references("vlm_general.tsv"):
        if single and row[1] == "converge_16":
            continue
        args = row[2].split(",")
        options = {
            "spacing": int(args[7] == "cosine"),
            "dihedral": float(args[4]),
            "moment_ref": [float(args[8]), float(args[9])],
            "camber_slope": [] if args[10] == "-" else list(map(float, args[10].split(";"))),
        }
        result = getattr(module, "vlm_general" + suffix)(
            *map(float, args[:4]), int(args[5]), int(args[6]), options
        )
        oracle = float(row[4])
        values = (result.cl, result.cdi, result.moment)
        assert abs(values[int(row[3])] - oracle) < (2e-3 if single else 1e-10) * max(
            abs(oracle), 1e-3
        )
    eps = 2 ** (-23 if single else -52)
    for row in references("lifting_line_general.tsv"):
        args = list(map(float, row[3].split(",")))
        call = getattr(module, row[0] + suffix)
        if row[0] == "lifting_line_general":
            result = call(args[0], args[1], args[4:], args[2])
        else:

            def curve(_station: int, angle: float, values: list[float] = args) -> float:
                return values[2] * angle / (1 + values[3] * angle * angle)

            result = call(args[0], args[1], args[4:], curve, 0.025, eps * 0.5, 20000)
        oracle = float(row[5])
        values = (result.cl, result.cdi, result.moment)
        assert abs(values[int(row[4])] - oracle) <= float(row[7]) * eps * max(abs(oracle), 0.01)


@pytest.mark.parametrize("backend", LAYERS)
def test_general_errors_and_callback_exceptions(backend: str) -> None:
    """Invalid geometry fails, and a callback exception is rethrown after either solver returns."""
    module = layer(backend)
    for suffix in ("", "_f32"):
        with pytest.raises(ValueError, match="strips"):
            getattr(module, "vlm_general" + suffix)(6, 1, 0, 0.1, 3, 1, {})
        with pytest.raises(ValueError, match="aspect_ratio"):
            getattr(module, "lifting_line_general" + suffix)(-1, 0.4, [0.1], 6)
        with pytest.raises(ValueError, match="damping"):
            getattr(module, "lifting_line_nonlinear" + suffix)(
                8, 0.4, [0.1], lambda _i, a: a, 0, 1e-6, 10
            )

        def broken(_station: int, _angle: float) -> float:
            message = "section failed"
            raise RuntimeError(message)

        with pytest.raises(RuntimeError, match="section failed"):
            getattr(module, "lifting_line_nonlinear" + suffix)(8, 0.4, [0.1], broken, 0.1, 1e-6, 10)
        assert math.isfinite(getattr(module, "lifting_line_general" + suffix)(8, 0.4, [0.1], 6).cl)
