# Copyright (c) 2026 Kevin J. Rice
"""Given Python number types, dispatch preserves plain bits and checks exact inputs."""

from fractions import Fraction

import numpy as np
import pyrmathaerobasic as aero
import pytest
from support import outcome, rows
from test_docs import run


def test_exact_result() -> None:
    """Integral and fractional arguments select the exact geometric altitude formula."""
    assert aero.geopotential_altitude(10, 100) == Fraction(100, 11)
    assert isinstance(aero.geopotential_altitude(10, 100), Fraction)
    assert aero.geopotential_altitude(Fraction(1, 2), 100) == Fraction(100, 201)


def test_rounded_integer_is_checked() -> None:
    """A rounded form refuses the first integer above the consecutive binary64 range."""
    with pytest.raises((ValueError, OverflowError, aero.InvalidInputError)):
        aero.joukowski_cp(2**53 + 1, 0, 0, 0)
    with pytest.raises((ValueError, OverflowError)):
        aero.geopotential_altitude(2**53 + 1, 100.0)


def test_bool_and_zero_denominator() -> None:
    """Boolean real arguments and zero denominators cannot silently reach floating math."""
    with pytest.raises(TypeError):
        aero.naca4_thickness(t=True, x=0.3, te=0)
    with pytest.raises(ZeroDivisionError):
        aero.geopotential_altitude(Fraction(1, 0), 100)


def test_numpy_dispatch() -> None:
    """All single-precision real arguments select the existing f32 backend."""
    args = (np.float32(0.12), np.float32(0.3), 0)
    assert aero.naca4_thickness(*args) == aero.naca4_thickness_f32(*args)
    with pytest.raises((ValueError, OverflowError)):
        aero.geopotential_altitude_f32(1e40, 1e40)


def test_import_does_not_import_numpy() -> None:
    """A fresh import of the package leaves NumPy unloaded."""
    assert run("import sys; import pyrmathaerobasic; print('numpy' in sys.modules)") == "False\n"


def test_plain_package_fixture_bits() -> None:
    """All plain package calls retain every fixture result bit and error of the Rust core."""
    differences = [row for row in rows() if outcome(aero, row) != (row[5], int(row[6]), row[7])]
    assert not differences


def test_large_exact_integer_and_zero_divisor() -> None:
    """The exact route keeps large integers and refuses a zero divisor through the core."""
    big = 2**53 + 1
    assert aero.geopotential_altitude(big, 1) == Fraction(big, big + 1)
    with pytest.raises(aero.InvalidInputError):
        aero.thwaites_lambda(Fraction(1), Fraction(0), Fraction(1))


def test_mixed_float_and_fraction_use_the_plain_backend() -> None:
    """A float selects the rounded backend even beside an exact Fraction input."""
    assert aero.geopotential_altitude(Fraction(1, 2), 100.0) == aero.geopotential_altitude(
        0.5, 100.0
    )
    assert isinstance(aero.geopotential_altitude(Fraction(1, 2), 100.0), float)
    assert aero.geopotential_altitude(2**60, 100.0) == aero.geopotential_altitude(
        float(2**60), 100.0
    )


def test_numpy_array_selects_existing_single_precision_binding() -> None:
    """A float32 array uses the existing caller-buffer f32 binding without a new library buffer."""
    system = np.array([2, 1, 5, 1, 3, 7], dtype=np.float32)
    assert aero.solve_dense(system, 2) == aero.solve_dense_f32(system, 2)
