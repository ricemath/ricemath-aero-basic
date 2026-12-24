"""Generate full-span references from independent high-precision collocation equations.

Route O solves with mpmath LU / multidimensional Newton at 60 digits. Route X uses
numpy.linalg.solve / scipy.optimize.root, never the Rust solver or its iteration.
No source text or fitted constants are used. Run with Python's -I flag.
"""

from __future__ import annotations

import hashlib
import pathlib
import platform
from typing import Any

import mpmath as mp
import numpy as np
import scipy
from scipy.optimize import root

ROOT = pathlib.Path(__file__).resolve().parents[2]
VERSION = "1"
Num = Any


def reference(ar: str, taper: str, angles: list[str], slope: str,
              beta: str) -> tuple[list[Num], list[float]]:
    """Solve circulation/section-lift consistency, then integrate Fourier coefficients."""
    n = len(angles)
    ar_m, taper_m, slope_m, beta_m = map(mp.mpf, (ar, taper, slope, beta))
    theta = [mp.pi * j / (n + 1) for j in range(1, n + 1)]
    sine = mp.matrix([[mp.sin(k * t) for k in range(1, n + 1)] for t in theta])
    induced = mp.matrix([[k * mp.sin(k * t) / mp.sin(t) for k in range(1, n + 1)]
                         for t in theta])
    chord = [2 * (1 - (1 - taper_m) * abs(mp.cos(t))) / (ar_m * (1 + taper_m))
             for t in theta]
    alpha = mp.matrix(list(map(mp.mpf, angles)))
    matrix = mp.matrix([[4 * sine[j, k] / chord[j] + slope_m * induced[j, k]
                         for k in range(n)] for j in range(n)])
    linear = mp.lu_solve(matrix, slope_m * alpha)

    def residual(*coefficients: Num) -> tuple[Num, ...]:
        a = mp.matrix(coefficients)
        effective = alpha - induced * a
        section = [slope_m * e / (1 + beta_m * e * e) for e in effective]
        circulation = sine * a
        return tuple(4 * circulation[j] / chord[j] - section[j] for j in range(n))

    a = linear if beta_m == 0 else mp.findroot(residual, tuple(linear), tol=mp.mpf("1e-55"))
    values = [mp.pi * ar_m * a[0],
              mp.pi * ar_m * sum((k + 1) * a[k] ** 2 for k in range(n)),
              -mp.pi * ar_m * a[1] / 4 if n > 1 else mp.mpf(0)]
    sm = np.array(sine.tolist(), dtype=float)
    im = np.array(induced.tolist(), dtype=float)
    cm = np.array(chord, dtype=float).reshape(n)
    am = np.array(angles, dtype=float)
    sl, be = float(slope), float(beta)
    start = np.linalg.solve(4 * sm / cm[:, None] + sl * im, sl * am)

    def residual_x(coefficients: Num) -> Num:
        effective = am - im @ coefficients
        return 4 * (sm @ coefficients) / cm - sl * effective / (1 + be * effective**2)

    if be:
        solved = root(residual_x, start, tol=1e-11)
        if np.max(np.abs(residual_x(solved.x))) > 1e-10:
            msg = "route X did not converge"
            raise ValueError(msg)
        start = solved.x
    x = [np.pi * float(ar) * start[0],
         np.pi * float(ar) * np.sum(np.arange(1, n + 1) * start**2),
         -np.pi * float(ar) * start[1] / 4 if n > 1 else 0.0]
    for o, coarse in zip(values, x, strict=True):
        if abs(float(o) - coarse) > 1e-10 * max(1, abs(float(o))):
            msg = "independent routes disagree"
            raise ValueError(msg)
    return values, list(map(float, x))


def render() -> str:
    """Return deterministic TSV references; bounds apply to both float types."""
    lines = [(f"# generator: tools/oracle/gen_lifting_line_general.py {VERSION}; "
             f"Python {platform.python_version()}; mpmath {mp.__version__}; "
             f"numpy {np.__version__}; scipy {scipy.__version__}; 2026-12-22; 60 digits"),
             "# bound: k * type_epsilon * max(0.01, abs(o)); X bound: 1e-10 * max(1, abs(o))",
             "# curve: slope * effective_angle / (1 + beta * effective_angle**2)",
             "function\tmethod\tcase\targs\tindex\to\tx\tk"]
    with mp.workdps(60):
        cases = [("8", "0.4", ["0.1"], "6"),
                 ("4", "0", ["-0.04", "0.12"], "5"),
                 ("8", "1", ["0.12", "0.08", "0.04"], "6"),
                 ("20", "10", ["0.05", "0.08", "0.1", "0.12", "0.15"], "7"),
                 ("8", "0.4", [str(mp.mpf("0.04") + mp.mpf(j) / 100)
                                  for j in range(9)], "6"),
                 ("8", "0.4", ["0"] * 5, "6"),
                 ("8", "0.4", ["-0.1", "0.05", "0.1", "0.05", "-0.1"], "6")]
        for case, (ar, taper, alpha, slope) in enumerate(cases):
            for beta in ("0", "12"):
                o, x = reference(ar, taper, alpha, slope, beta)
                names = ["lifting_line_nonlinear"]
                if beta == "0":
                    names.append("lifting_line_general")
                for name in names:
                    args = ",".join([ar, taper, slope, beta, *alpha])
                    for index, (value, coarse) in enumerate(zip(o, x, strict=True)):
                        lines.append("\t".join([name, f"n:{len(alpha)}", str(case), args,
                                                str(index), str(mp.nstr(value, 50)), repr(coarse),
                                                "65536" if "nonlinear" in name else "2048"]))
    return "\n".join(lines) + "\n"


def main() -> None:
    """Write data and its generator/data hashes without changing earlier fixtures."""
    data = ROOT / "tests/data/lifting_line_general.tsv"
    data.write_text(render(), encoding="utf-8")
    paths = [data, pathlib.Path(__file__).resolve()]
    manifest = [hashlib.sha256(p.read_bytes()).hexdigest() + "  " + str(p.relative_to(ROOT))
                for p in paths]
    (data.parent / "lifting_line_general.sha256").write_text("\n".join(manifest) + "\n",
                                                           encoding="utf-8")


if __name__ == "__main__":
    main()
