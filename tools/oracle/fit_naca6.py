"""Fit one coefficient list A_n (n = 0..N) for each NACA 6-series family.

Source: the printed coordinates of NACA report 824 (tests/fixtures/naca6_printed.csv) and the
conformal map of NASA TM 4741 (derived form):
  psi = r sum A_n cos(n phi), eps = r sum A_n sin(n phi),
  X = 2 cosh(psi) cos(phi - eps), Y = 2 sinh(psi) sin(phi - eps),
  x = (X(0) - X) / c, y = Y / c, c = X(0) - X(pi).
A sharp trailing edge needs sum A_n (-1)^n = 0 (A_0 is solved from it) and A_1 = 1 fixes the scale.
For each printed thickness the number r is solved so that 2 max(y) = t.
Usage: fit_naca6.py [--leave-out FAMILY:T] [--rust]   (needs numpy, scipy)
"""

import csv
import math
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, least_squares

N = 31


def rust_lit(v: float) -> str:
    """Shortest round-trip decimal of v, fraction digits in groups of three (clippy readable)."""
    mant, _, exp = float.__repr__(v).partition("e")
    ip, _, fp = mant.partition(".")
    fp = "_".join((fp or "0")[k : k + 3] for k in range(0, len(fp or "0"), 3))
    return f"{ip}.{fp}" + (f"e{exp}" if exp else "")


HERE = Path(__file__).resolve().parent
CSV = HERE / ".." / ".." / "tests" / "fixtures" / "naca6_printed.csv"
PHI = np.concatenate([np.linspace(0, 0.3, 801)[:-1], np.linspace(0.3, np.pi, 1601)])
NN = np.arange(N + 1)
CM = np.cos(np.outer(PHI, NN))
SM = np.sin(np.outer(PHI, NN))


def full(a: np.ndarray) -> np.ndarray:
    """Extend A_1..A_N to A_0..A_N with the sharp-trailing-edge rule."""
    a0 = -np.sum(a * (-1.0) ** np.arange(1, N + 1))
    return np.concatenate([[a0], a])


def shape(A: np.ndarray, r: float, phi: np.ndarray = PHI) -> tuple[np.ndarray, np.ndarray]:
    """Return the section x and y (chord units) for the list A and the number r."""
    c, s = (
        (CM, SM)
        if phi is PHI
        else (np.cos(np.outer(phi, NN)), np.sin(np.outer(phi, NN)))
    )
    psi = r * c @ A
    eps = r * s @ A
    X = 2 * np.cosh(psi) * np.cos(phi - eps)
    Y = 2 * np.sinh(psi) * np.sin(phi - eps)
    ch = X[0] - X[-1]
    return (X[0] - X) / ch, Y / ch


def tmax(A: np.ndarray, r: float) -> float:
    """Return the largest thickness 2 max(y), refined by a parabola through three points."""
    x, y = shape(A, r)
    k = int(np.argmax(y))
    if 0 < k < len(y) - 1:
        # parabola through three points
        x0, x1, x2 = x[k - 1 : k + 2]
        y0, y1, y2 = y[k - 1 : k + 2]
        d = (x0 - x1) * (x0 - x2) * (x1 - x2)
        a = (x2 * (y1 - y0) + x1 * (y0 - y2) + x0 * (y2 - y1)) / d
        b = (x2 * x2 * (y0 - y1) + x1 * x1 * (y2 - y0) + x0 * x0 * (y1 - y2)) / d
        if a < 0:
            xv = -b / (2 * a)
            yv = y1 + (a * (xv * xv - x1 * x1) + b * (xv - x1))
            return float(2 * yv)
    return float(2 * y[k])


def solve_r(A: np.ndarray, t: float) -> float:
    """Find r so that the largest thickness is t; NaN when no bracket is found."""

    def f(r: float) -> float:
        return tmax(A, r) - t

    lo, hi = 1e-4, 0.05
    for _ in range(12):
        if f(lo) < 0 < f(hi):
            root = brentq(f, lo, hi, xtol=1e-15, rtol=np.float64(1e-14), full_output=False)
            return float(np.asarray(root, dtype=float))
        hi *= 2
    return float("nan")


def le_radius(A: np.ndarray, r: float) -> float:
    """Return the leading edge radius in chord units."""
    psi0 = r * A.sum()
    e1 = r * (NN * A).sum()
    s2 = r * (NN**2 * A).sum()
    ch = 2 * np.cosh(psi0) + 2
    k = (1 - e1) ** 2
    return float(2 * np.sinh(psi0) ** 2 * k / ((np.sinh(psi0) * s2 + np.cosh(psi0) * k) * ch))


def load() -> dict:
    """Read the printed coordinates and radii, keyed by (family, thickness percent)."""
    d: dict = {}
    with CSV.open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            key = (row["family"], int(row["thickness_percent"]))
            e = d.setdefault(key, {"x": [], "y": [], "rad": None})
            if row["kind"] == "y":
                e["x"].append(float(row["x_percent_chord"]) / 100)
                e["y"].append(float(row["value_percent_chord"]) / 100)
            else:
                e["rad"] = float(row["value_percent_chord"]) / 100
    return d


YW = 1.0 / 2e-5  # weight of a coordinate residual
RW = 1.0 / 2e-4  # weight of a radius residual (chord units)


def residuals(a: np.ndarray, tabs: list, pen: float) -> np.ndarray:
    """Return the weighted residuals of the fit for the list a."""
    A = full(a)
    res = []
    for (_fam, tp), e in tabs:
        r = solve_r(A, tp / 100)
        if math.isnan(r):
            res.extend([1e3] * (len(e["x"]) + (e["rad"] is not None)))
            continue
        x, y = shape(A, r)
        xs = np.sqrt(np.maximum(x, 0))
        xp = np.array(e["x"])
        ym = np.interp(np.sqrt(xp), xs, y)
        res.extend((ym - np.array(e["y"])) * YW)
        if e["rad"] is not None:
            res.append((le_radius(A, r) - e["rad"]) * RW)
    res.extend(pen * (NN[1:] ** 2.0) * a * 1e-1)
    return np.array(res)


def initial(tabs: list) -> np.ndarray:
    """Return a start list from the small-thickness linearisation."""
    # small-thickness linearisation: psi(phi) = 2 y / sin(phi)
    ph = []
    ps = []
    for (_fam, tp), e in tabs:
        x = np.array(e["x"][1:-1])
        y = np.array(e["y"][1:-1])
        p = np.arccos(1 - 2 * x)
        ph.append(p)
        ps.append(2 * y / np.sin(p) / (tp / 100) * 0.12)
    ph = np.concatenate(ph)
    ps = np.concatenate(ps)
    M = np.cos(np.outer(ph, np.arange(0, 12)))
    c = np.linalg.lstsq(M, ps, rcond=None)[0]
    a = np.zeros(N)
    a[:11] = c[1:] / c[1]
    return a


def fit_family(
    d: dict, fam: str, leave: tuple | None = None, pen: float = 1e-4
) -> tuple[np.ndarray, list]:
    """Fit the list A_n of one family, leaving one printed thickness out when asked."""
    tabs = [(k, v) for k, v in sorted(d.items()) if k[0] == fam and k != leave]
    a = initial(tabs)
    sol = least_squares(
        residuals,
        a,
        args=(tabs, pen),
        method="trf",
        x_scale=1.0,
        max_nfev=250,
        xtol=1e-10,
        ftol=1e-10,
    )
    return full(sol.x), tabs


def report(d: dict, fam: str, A: np.ndarray) -> float:
    """Print the error of each printed thickness of a family; return the worst."""
    worst = 0
    for (f, tp), e in sorted(d.items()):
        if f != fam:
            continue
        r = solve_r(A, tp / 100)
        x, y = shape(A, r)
        ym = np.interp(np.sqrt(e["x"]), np.sqrt(x), y)
        err = np.max(np.abs(ym - np.array(e["y"])))
        worst = max(worst, err)
        rr = le_radius(A, r)
        pr = None if e["rad"] is None else e["rad"] * 100
        print(
            f"  {f}-{tp:03d}: max|dy| = {err:.2e} chord, r = {r:.12f}, "
            f"radius model {rr * 100:.4f} printed {pr} (percent c)"
        )
    return worst


def main() -> None:
    """Fit the four families and print the report, and the Rust constants with --rust."""
    d = load()
    leave = None
    if "--leave-out" in sys.argv:
        f, t = sys.argv[sys.argv.index("--leave-out") + 1].split(":")
        leave = (f, int(t))
    out = {}
    for fam in ("63", "64", "65", "66"):
        A, _ = fit_family(d, fam, leave)
        print(f"family {fam}:")
        report(d, fam, A)
        out[fam] = A
    if "--rust" in sys.argv:
        for fam, A in out.items():
            print(f"const A{fam}: [f64; {N + 1}] = [")
            for v in A:
                print(f"    {rust_lit(v)},")
            print("];")


if __name__ == "__main__":
    main()
