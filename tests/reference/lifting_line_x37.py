"""Make lifting_line_x37.tsv with mpmath at 40 digits (no code is shared with the crate).

Run: python3 -I tests/reference/lifting_line_x37.py > tests/reference/lifting_line_x37.tsv
Columns: case name, then the inputs, then the reference results.
"""

from __future__ import annotations

import sys
from typing import Any

import mpmath as mp


def wing(ar: Any, taper: Any, root: Any, washout: Any, curve: list, control: list, n: int) -> list:
    """Return CL, CDi, Cl; the section curve is piecewise linear, curve = [knots, values]."""
    delta, inner, outer, rate = control
    knots, values = curve
    theta = [mp.pi * j / (n + 1) for j in range(1, n + 1)]
    eta = [-mp.cos(t) for t in theta]
    alphas = [root - washout * abs(e) + rate * e for e in eta]
    for j, e in enumerate(eta):
        if 2 * j + 1 != n and inner <= abs(e) <= outer:
            alphas[j] -= mp.sign(e) * delta
    segment, new = [], [0] * n
    while segment != new:
        segment = new
        matrix, rhs = mp.matrix(n, n), mp.matrix(n, 1)
        for j, t in enumerate(theta):
            s = segment[j]
            mu = (1 - (1 - taper) * abs(eta[j])) / (2 * ar * (1 + taper))
            slope = (values[s + 1] - values[s]) / (knots[s + 1] - knots[s])
            for k in range(1, n + 1):
                matrix[j, k - 1] = mp.sin(k * t) * (mp.sin(t) + k * mu * slope)
            rhs[j] = mu * mp.sin(t) * (values[s] + slope * (alphas[j] - knots[s]))
        a = list(mp.lu_solve(matrix, rhs))
        new = []
        for alpha, t in zip(alphas, theta, strict=True):
            induced = sum(k * v * mp.sin(k * t) for k, v in enumerate(a, 1)) / mp.sin(t)
            new.append(max([0] + [i for i in range(len(knots) - 1) if knots[i] <= alpha - induced]))
    cdi = mp.pi * ar * sum(k * v * v for k, v in enumerate(a, 1))
    return [mp.pi * ar * a[0], cdi, mp.pi * ar * a[1] / 4]


def emit(name: str, inputs: list, outputs: list) -> None:
    """Print one row."""
    cells = [str(mp.nstr(mp.mpf(v), 20)) for v in inputs + outputs]
    sys.stdout.write("\t".join([name, *cells]) + "\n")


def main() -> None:
    """Write all rows to standard output."""
    sys.stdout.write(f"# mpmath {mp.__version__}, 40 digits, lifting_line_x37.py\n")
    # ar, taper, root, washout, a0, aileron, eta_inner, eta_outer, roll_rate, n
    for row in (
        ("8", "0.5", "0.08", "0.02", "6.2", "0.1", "0.55", "0.95", "0", 19),
        ("6", "1", "0.05", "0", "5.7", "0", "0", "1", "0.05", 12),
        ("10", "0.3", "-0.02", "-0.01", "6.0", "-0.07", "0.4", "1", "-0.03", 30),
    ):
        ar, taper, root, washout, a0, *control = [mp.mpf(v) for v in row[:9]]
        curve = [[-10, 10], [-10 * a0, 10 * a0]]
        emit("asymmetric", list(row), wing(ar, taper, root, washout, curve, control, row[9]))
    # ar, taper, root, washout, n; the curve is the one of the test file
    knots = [mp.mpf(v) for v in ("-0.5", "0.15", "0.25", "0.9")]
    curve = [knots, [mp.mpf(v) for v in ("-3", "0.9", "1.2", "1.2")]]
    for row in (("8", "0.5", "0.22", "0.02", 15), ("6", "1", "0.35", "0", 11)):
        ar, taper, root, washout = [mp.mpf(v) for v in row[:4]]
        emit("nonlinear", list(row), wing(ar, taper, root, washout, curve, [0, 0, 1, 0], row[4])[:2])
    # ar, half-chord sweep, a0
    for row in (("6", "0.5", "6.283185307179586"), ("2", "-0.9", "5.9"), ("12", "0", "6.0")):
        ar, angle, a0 = [mp.mpf(v) for v in row]
        diederich = mp.pi * ar / (1 + mp.sqrt(1 + (mp.pi * ar / (a0 * mp.cos(angle))) ** 2))
        emit("sweep", list(row), [diederich])


with mp.workdps(40):
    main()
