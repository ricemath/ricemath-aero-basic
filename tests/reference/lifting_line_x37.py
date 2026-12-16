"""Make lifting_line_x37.tsv with mpmath at 40 digits (no code is shared with the crate).

Run: python3 -I tests/reference/lifting_line_x37.py > tests/reference/lifting_line_x37.tsv
Columns: case name, then the inputs, then the reference results.
"""

from __future__ import annotations

import contextlib
import pathlib
import sys

import mpmath as mp

mp.mp.dps = 40


def solve(wing: list, n: int, curve: tuple, alphas: list) -> list:
    """Solve the collocation equations; the curve is piecewise linear (knots, values)."""
    ar, taper = wing
    knots, values = curve
    theta = [mp.pi * j / (n + 1) for j in range(1, n + 1)]
    mu = [(2 / (ar * (1 + taper))) * (1 - (1 - taper) * abs(mp.cos(t))) / 4 for t in theta]
    segment = [0] * n
    for _ in range(100):
        matrix = mp.matrix(n, n)
        rhs = mp.matrix(n, 1)
        for j, t in enumerate(theta):
            s = segment[j]
            slope = (values[s + 1] - values[s]) / (knots[s + 1] - knots[s])
            for k in range(1, n + 1):
                matrix[j, k - 1] = mp.sin(k * t) * (mp.sin(t) + k * mu[j] * slope)
            rhs[j] = mu[j] * mp.sin(t) * (values[s] + slope * (alphas[j] - knots[s]))
        a = mp.lu_solve(matrix, rhs)
        new = []
        for t in theta:
            induced = sum(k * a[k - 1] * mp.sin(k * t) for k in range(1, n + 1)) / mp.sin(t)
            effective = alphas[len(new)] - induced
            new.append(max([0] + [i for i in range(len(knots) - 1) if knots[i] <= effective]))
        if new == segment:
            return list(a)
        segment = new
    sys.exit("no convergence of the segments")


def forces(ar: mp.mpf, a: list) -> list:
    """Return CL, CDi and the rolling-moment coefficient."""
    cdi = mp.pi * ar * sum(k * v * v for k, v in enumerate(a, 1))
    return [mp.pi * ar * a[0], cdi, mp.pi * ar * a[1] / 4]


def incidence(n: int, root: mp.mpf, washout: mp.mpf, control: list) -> list:
    """Return the geometric incidence at each station."""
    delta, inner, outer, rate = control
    out = []
    for j in range(1, n + 1):
        eta = -mp.cos(mp.pi * j / (n + 1))
        side = -mp.sign(eta) if 2 * j != n + 1 and inner <= abs(eta) <= outer else 0
        out.append(root - washout * abs(eta) + side * delta + rate * eta)
    return out


def emit(name: str, inputs: list, outputs: list) -> None:
    """Print one row."""
    cells = [name] + [mp.nstr(mp.mpf(v), 20) for v in inputs + outputs]
    sys.stdout.write("\t".join(cells) + "\n")


def asymmetric() -> None:
    """Rows: ar, taper, root, washout, a0, delta, inner, outer, rate, n."""
    for row in (
        ("8", "0.5", "0.08", "0.02", "6.2", "0.1", "0.55", "0.95", "0", 19),
        ("6", "1", "0.05", "0", "5.7", "0", "0", "1", "0.05", 12),
        ("10", "0.3", "-0.02", "-0.01", "6.0", "-0.07", "0.4", "1", "-0.03", 30),
    ):
        ar, taper, root, washout, a0, *control = [mp.mpf(v) for v in row[:9]]
        n = row[9]
        curve = ([mp.mpf(-10), mp.mpf(10)], [-10 * a0, 10 * a0])
        a = solve([ar, taper], n, curve, incidence(n, root, washout, control))
        emit("asymmetric", [*row[:9], n], forces(ar, a))


def nonlinear() -> None:
    """Rows: ar, taper, root, washout, n; the curve is the one of the test file."""
    knots = [mp.mpf(v) for v in ("-0.5", "0.15", "0.25", "0.9")]
    values = [mp.mpf(v) for v in ("-3", "0.9", "1.2", "1.2")]
    for row in (("8", "0.5", "0.22", "0.02", 15), ("6", "1", "0.35", "0", 11)):
        ar, taper, root, washout = [mp.mpf(v) for v in row[:4]]
        n = row[4]
        a = solve([ar, taper], n, (knots, values), incidence(n, root, washout, [0, 0, 1, 0]))
        emit("nonlinear", list(row), forces(ar, a)[:2])


def sweep() -> None:
    """Rows: ar, half-chord sweep, a0."""
    for row in (("6", "0.5", "6.283185307179586"), ("2", "-0.9", "5.9"), ("12", "0", "6.0")):
        ar, angle, a0 = [mp.mpf(v) for v in row]
        section = a0 * mp.cos(angle)
        diederich = mp.pi * ar / (1 + mp.sqrt(1 + (mp.pi * ar / section) ** 2))
        emit("sweep", list(row), [diederich])


def main() -> None:
    """Write all rows to standard output."""
    sys.stdout.write("# mpmath " + mp.__version__ + ", 40 digits, lifting_line_x37.py\n")
    asymmetric()
    nonlinear()
    sweep()


if len(sys.argv) > 1:
    with (
        pathlib.Path(sys.argv[1]).open("w", encoding="utf-8") as out,
        contextlib.redirect_stdout(out),
    ):
        main()
else:
    main()
