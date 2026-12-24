# Copyright (c) 2026 Kevin J. Rice
"""Scenarios of tests/features/aerobasic_python_uncertainty.feature (pytest, offline doubles)."""

import ast
import importlib
import math
import sys
import warnings
from pathlib import Path
from typing import cast

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))
aero = importlib.import_module("pyrmathaerobasic")
uncertain = importlib.import_module("pyrmathaerobasic._uncertain")


class Dual:
    """Offline test number: nominal value and the coefficients of independent unit sources."""

    def __init__(self, nominal: float, terms: dict) -> None:
        """Test double: __init__."""
        self.nominal, self.terms = nominal, terms

    @classmethod
    def new(cls, nominal: float, std_dev: float) -> "Dual":
        """Test double: new."""
        return cls(nominal, {object(): std_dev})

    @property
    def std_dev(self) -> float:
        """Test double: std_dev."""
        return math.sqrt(sum(c * c for c in self.terms.values()))

    def covariance(self, other: "Dual") -> float:
        """Test double: covariance."""
        return sum(c * other.terms.get(k, 0.0) for k, c in self.terms.items())

    def _lift(self, other: object) -> "Dual":
        """Test double: _lift."""
        return other if isinstance(other, Dual) else Dual(float(cast("float", other)), {})

    def __add__(self, other: object) -> "Dual":
        """Test double: __add__."""
        o = self._lift(other)
        keys = self.terms.keys() | o.terms.keys()
        terms = {k: self.terms.get(k, 0.0) + o.terms.get(k, 0.0) for k in keys}
        return Dual(self.nominal + o.nominal, terms)

    __radd__ = __add__

    def __neg__(self) -> "Dual":
        """Test double: __neg__."""
        return Dual(-self.nominal, {k: -c for k, c in self.terms.items()})

    def __sub__(self, other: object) -> "Dual":
        """Test double: __sub__."""
        return self + -self._lift(other)

    def __rsub__(self, other: object) -> "Dual":
        """Test double: __rsub__."""
        return self._lift(other) - self

    def __mul__(self, other: object) -> "Dual":
        """Test double: __mul__."""
        o = self._lift(other)
        keys = self.terms.keys() | o.terms.keys()
        terms = {
            k: self.terms.get(k, 0.0) * o.nominal + o.terms.get(k, 0.0) * self.nominal
            for k in keys
        }
        return Dual(self.nominal * o.nominal, terms)

    __rmul__ = __mul__


class Fixed:
    """Offline test number with a stated deviation that is not checked."""

    def __init__(self, nominal: float, std_dev: float) -> None:
        """Test double: __init__."""
        self.nominal, self.std_dev = nominal, std_dev


def test_plain_calls_remain_unchanged() -> None:
    """Scenario: Plain Python calls remain unchanged."""
    assert aero.thwaites_l_cb(0.03) == pytest.approx(0.26600160583941607, rel=1e-15)
    assert type(aero.naca4_camber(0.02, 0.4, 0.3)) is aero.Camber
    assert "pyrmathuncertain" not in sys.modules
    with pytest.raises(TypeError):
        aero.thwaites_l_cb("x")
    with pytest.raises(aero.InvalidInputError):
        aero.thwaites_l_cb(float("nan"))


def test_propagates_and_matches_reference() -> None:
    """Scenario: Python propagates measured inputs."""
    rows = [
        line.split("\t")
        for line in (ROOT / "tests/data/uncertain_reference.tsv")
        .read_text()
        .splitlines()
        if line.count("\t") == 5
    ]
    checked = 0
    for name, output, x, sd, _value, out_sd in rows:
        if ":" in name or "," in x or not hasattr(aero, name):
            continue
        result = getattr(aero, name)(Dual.new(float(x), float(sd)))
        got = result if isinstance(result, Dual) else result[int(output)]
        plain = getattr(aero, name)(float(x))
        assert got.nominal == (
            plain if isinstance(result, Dual) else plain[int(output)]
        )
        assert got.std_dev == pytest.approx(float(out_sd), rel=1e-9, abs=1e-12)
        checked += 1
    assert checked >= 10
    mixed = aero.naca4_camber(0.02, 0.4, Dual.new(0.3, 0.01))
    assert mixed.unavailable == {}
    assert mixed.yc.std_dev == pytest.approx(0.00025, rel=1e-9)
    exact = aero.naca4_camber(Dual.new(0.02, 0.0), 0.4, Dual.new(0.3, 0.0))
    assert exact.yc.std_dev == 0.0


def test_preserves_correlations_across_calls() -> None:
    """Scenario: Python preserves correlations across calls."""
    lam = Dual.new(0.03, 0.004)
    same = aero.thwaites_l_cb(lam) - aero.thwaites_l_cb(lam)
    assert same.std_dev == 0.0
    other = aero.thwaites_h_cb(lam)
    both = aero.thwaites_l_cb(lam) - other
    assert both.std_dev > 0.0
    x = Dual.new(0.3, 0.01)
    pair = aero.naca4_camber(Dual.new(0.02, 0.001), 0.4, x)
    assert (pair.yc - pair.yc).std_dev == 0.0


def test_rejects_invalid_measured_inputs() -> None:
    """Scenario: Python rejects invalid measured inputs."""
    for bad in (-1.0, math.inf, math.nan):
        with pytest.raises(aero.InvalidInputError, match="std_dev"):
            aero.thwaites_l_cb(Fixed(0.03, bad))
    with pytest.raises(aero.InvalidInputError, match="lambda"):
        aero.thwaites_l_cb(Dual.new(5.0, 0.1))
    with pytest.raises(TypeError, match="plain numbers only"):
        aero.solve_dense([[Dual.new(1.0, 0.1)]], 1)
    with pytest.raises(TypeError, match="exact"):
        aero.naca4_thickness(0.12, 0.3, Dual.new(0.0, 0.0))


def test_reports_limits_and_corners() -> None:
    """Scenario: Python reports limits and corners."""
    assert issubclass(aero.NearLimitWarning, UserWarning)
    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        result = aero.naca4_thickness(Dual.new(0.12, 0.01), Dual.new(0.001, 0.01), 0)
    near = [w for w in caught if issubclass(w.category, aero.NearLimitWarning)]
    assert near
    assert "x" in str(near[0].message)
    assert result.std_dev > 0.0


def test_reports_unavailable_outputs() -> None:
    """Scenario: Python reports unavailable outputs."""
    with pytest.raises(aero.AeroBasicError):
        aero.thwaites_l_cb(Dual.new(math.nan, 0.1))
    error = uncertain.status_error(10, "out", "jump")
    assert isinstance(error, aero.NotFiniteError)
    assert error.name == "out"


def test_stub_overloads() -> None:
    """Scenario: Python exposes plain and uncertain overloads."""
    tree = ast.parse((ROOT / "python/pyrmathaerobasic/__init__.pyi").read_text())
    found = [
        n
        for n in tree.body
        if isinstance(n, ast.FunctionDef) and n.name == "naca4_camber"
    ]
    assert len(found) == 2
    plain, measured = (ast.unparse(n.args) for n in found)
    assert "float" in plain
    assert "Real" in measured
