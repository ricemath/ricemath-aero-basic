# Copyright (c) 2026 Kevin J. Rice
"""The 6-series thickness forms replay `tests/data/naca6_thickness.tsv` in both layers."""

import pyrmathaerobasic as aero
import pytest
from support import LAYERS, ROOT, layer


def _rows() -> list[list[str]]:
    text = (ROOT / "tests" / "data" / "naca6_thickness.tsv").read_text(encoding="utf-8")
    return [
        line.split("\t")
        for line in text.splitlines()
        if line and not line.startswith(("#", "function"))
    ]


@pytest.mark.parametrize("name", LAYERS)
def test_replay_and_other_forms(name: str) -> None:
    """Each printed row is within the bound of the Rust test; the other forms give sane values."""
    module = layer(name)
    rows = _rows()
    assert len(rows) > 500
    for row in rows:
        family, t, x = (float(value) for value in row[2].split(","))
        want, bound = float(row[4]), float(row[5]) * 1e-5
        assert abs(module.naca6_thickness(int(family), t / 100, x / 100).y - want) <= bound, row
        assert isinstance(module.naca6_thickness(int(family), t / 100, x / 100).slope, float), row
        small = module.naca6_thickness_f32(int(family), t / 100, x / 100).y
        assert abs(small - want) <= bound + 1e-6, row
    assert 0.3 < module.naca6_thickness_max(64) < 0.5
    assert module.naca6_leading_edge_radius(63, 0.09) > 0
    assert module.naca6_surface(64, 0.12, 1.0, 0.4, 0.5).yu > 0


@pytest.mark.parametrize("name", LAYERS)
def test_invalid_family(name: str) -> None:
    """An unknown family is an invalid input."""
    module = layer(name)
    with pytest.raises(aero.InvalidInputError):
        module.naca6_thickness(62, 0.12, 0.5)
