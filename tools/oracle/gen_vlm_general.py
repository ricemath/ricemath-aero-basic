"""Write tests/data/vlm_general.tsv: reference values of the general vortex lattice.

Independent of the Rust crate (no code shared, no call to it). mpmath at 60 digits. The same
lattice as the module doc of src/vlm_general.rs, but evaluated differently: every vortex piece,
the two trailing legs too, is a finite straight segment (the legs end 1e40 away) and the
velocity of a segment is the angle form (cos theta_1 - cos theta_2) / (4 pi h) along the unit
vector of r0 x r1. The linear system is solved with mpmath.lu_solve.

Run from the repository root:  python3 -I tools/oracle/gen_vlm_general.py
"""

from __future__ import annotations

import pathlib
import sys
from typing import Protocol, Self, SupportsFloat

import mpmath as mp

VERSION = "1.0"
ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "tests" / "data" / "vlm_general.tsv"
FAR = 10**40


class Scalar(SupportsFloat, Protocol):
    """Arithmetic used here, supplied dynamically by mpmath's numeric class."""

    def __add__(self, _other: object) -> Self:
        """Add a scalar."""
        ...

    def __radd__(self, _other: object) -> Self:
        """Add a scalar from the left."""
        ...

    def __sub__(self, _other: object) -> Self:
        """Subtract a scalar."""
        ...

    def __mul__(self, _other: object) -> Self:
        """Multiply by a scalar."""
        ...

    def __truediv__(self, _other: object) -> Self:
        """Divide by a scalar."""
        ...

    def __rmul__(self, _other: object) -> Self:
        """Multiply by a scalar from the left."""
        ...

    def __lt__(self, _other: object) -> bool:
        """Compare with a scalar."""
        ...

    def __neg__(self) -> Self:
        """Negate a scalar."""
        ...

    def __abs__(self) -> Self:
        """Return the magnitude."""
        ...


Vector = list[Scalar]
Case = tuple[float, float, float, float, float, int, int, str, float, float, list[float] | None]


def vsub(a: Vector, b: Vector) -> Vector:
    """Subtract two vectors."""
    return [x - y for x, y in zip(a, b, strict=True)]


def vdot(a: Vector, b: Vector) -> Scalar:
    """Return the scalar product."""
    return sum((x * y for x, y in zip(a, b, strict=True)), start=mp.mpf(0))


def vcross(a: Vector, b: Vector) -> Vector:
    """Return the vector product."""
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def vnorm(a: Vector) -> Scalar:
    """Return the Euclidean norm."""
    return mp.sqrt(vdot(a, a))


def segment(p: Vector, p1: Vector, p2: Vector) -> Vector:
    """Velocity at p of a unit filament p1 -> p2 (angle form)."""
    r0, r1 = vsub(p2, p1), vsub(p, p1)
    r2 = vsub(p, p2)
    d = vcross(r0, r1)
    h = vnorm(d) / vnorm(r0)
    c1 = vdot(r0, r1) / (vnorm(r0) * vnorm(r1))
    c2 = vdot(r0, r2) / (vnorm(r0) * vnorm(r2))
    direction = [x / vnorm(d) for x in d]
    mag = (c1 - c2) / (4 * mp.pi * h)
    return [mag * x for x in direction]


def horseshoe(p: Vector, a: Vector, b: Vector) -> Vector:
    """Sum the three finite filament velocities."""
    far_a = [a[0] + FAR, a[1], a[2]]
    far_b = [b[0] + FAR, b[1], b[2]]
    parts = [segment(p, far_a, a), segment(p, a, b), segment(p, b, far_b)]
    return [sum((v[i] for v in parts), start=mp.mpf(0)) for i in range(3)]


def edges(spacing: str, n: int) -> Vector:
    """Return the full-span strip edges."""
    if spacing == "cosine":
        return [-mp.cos(mp.pi * k / n) for k in range(n + 1)]
    return [-1 + mp.mpf(2) * k / n for k in range(n + 1)]


def solve(case: Case) -> Vector:
    """Solve the discrete lattice at reference precision."""
    ar, taper, sweep, alpha, dih, n, m, spacing, xref, zref, slopes = case
    ar, taper, sweep, alpha, dih = (mp.mpf(v) for v in (ar, taper, sweep, alpha, dih))
    area = 4 / ar
    cr = area / (1 + taper)
    tl, td = mp.tan(sweep), mp.tan(dih)

    def pt(y: Scalar, f: Scalar) -> Vector:
        chord = cr * (1 - (1 - taper) * abs(y))
        return [abs(y) * tl + chord * f, y, abs(y) * td]

    ys = edges(spacing, n)
    nn = n * m
    bounds = [(pt(ys[k], (r + mp.mpf(1) / 4) / m), pt(ys[k + 1], (r + mp.mpf(1) / 4) / m))
              for k in range(n) for r in range(m)]
    v = [mp.cos(alpha), 0, mp.sin(alpha)]
    a_mat, rhs = mp.matrix(nn, nn), mp.matrix(nn, 1)
    for i in range(nn):
        k, r = divmod(i, m)
        yc = (ys[k] + ys[k + 1]) / 2
        p = pt(yc, (r + mp.mpf(3) / 4) / m)
        s = mp.mpf(slopes[i]) if slopes else mp.mpf(0)
        d = -td if yc < 0 else td
        normal = [-s, -d, 1]
        for j in range(nn):
            a_mat[i, j] = vdot(normal, horseshoe(p, *bounds[j]))
        rhs[i] = -vdot(normal, v)
    g = mp.lu_solve(a_mat, rhs)
    lift = my = 0
    for j in range(nn):
        a, b = bounds[j]
        length = vsub(b, a)
        f = vcross(v, length)
        mid = [(x + y) / 2 for x, y in zip(a, b, strict=True)]
        rx, rz = mid[0] - mp.mpf(xref), mid[2] - mp.mpf(zref)
        lift += g[j] * length[1]
        my += g[j] * (rz * f[0] - rx * f[2])
    gs = [sum(g[k * m + r] for r in range(m)) for k in range(n)]
    cdi = 0
    for i in range(n):
        yc = (ys[i] + ys[i + 1]) / 2
        y0, z0 = yc, abs(yc) * td
        uy = uz = 0
        for q in range(n):
            for sign, e in ((-1, ys[q]), (1, ys[q + 1])):
                ry, rz = y0 - e, z0 - abs(e) * td
                k2 = sign * gs[q] / (2 * mp.pi * (ry * ry + rz * rz))
                uy += -rz * k2
                uz += ry * k2
        dy = ys[i + 1] - ys[i]
        dz = (abs(ys[i + 1]) - abs(ys[i])) * td
        cdi += gs[i] * (uy * dz - uz * dy)
    return [2 * lift / area, cdi / area, 2 * my / (area * area / 2)]


def camber(n: int, m: int) -> Vector:
    """Slopes 0.05 (1 - 2 xi) at the chord fraction xi of each control point (a test input)."""
    return [mp.mpf("0.05") * (1 - 2 * (r + mp.mpf(3) / 4) / m) for _ in range(n) for r in range(m)]


def cases() -> list[tuple[str, Case]]:
    """Return reference inputs covering plain and optional geometry."""
    flat = (6.0, 0.5, 0.3, 0.05)
    return [
        ("plain_1row", (6.0, 1.0, 0.0, 0.1, 0.0, 10, 1, "equal", 0.0, 0.0, None)),
        ("plain_3rows", (*flat, 0.0, 8, 3, "equal", 0.0, 0.0, None)),
        ("cosine_3rows", (*flat, 0.0, 8, 3, "cosine", 0.0, 0.0, None)),
        ("dihedral_cosine", (*flat, 0.15, 8, 2, "cosine", 0.2, 0.05, None)),
        ("dihedral_negative", (4.0, 0.3, -0.2, 0.08, -0.25, 6, 2, "equal", 0.1, -0.02, None)),
        ("camber_2rows", (*flat, 0.0, 6, 2, "equal", 0.3, 0.0,
                          [float(s) for s in camber(6, 2)])),
        ("all_options", (5.0, 0.4, 0.4, 0.03, 0.1, 8, 3, "cosine", 0.25, 0.0,
                         [float(s) for s in camber(8, 3)])),
        ("converge_4", (6.0, 0.5, 0.2, 0.05, 0.0, 4, 2, "cosine", 0.0, 0.0, None)),
        ("converge_8", (6.0, 0.5, 0.2, 0.05, 0.0, 8, 2, "cosine", 0.0, 0.0, None)),
        ("converge_16", (6.0, 0.5, 0.2, 0.05, 0.0, 16, 2, "cosine", 0.0, 0.0, None)),
    ]


@mp.workdps(60)
def main() -> None:
    """Write the reference table from independent lattice evaluations."""
    lines = [(f"# generator: tools/oracle/gen_vlm_general.py {VERSION}; python "
             f"{sys.version.split()[0]}; mpmath {mp.__version__}; precision 60 digits"),
             ("# args: ar,taper,sweep,alpha,dihedral,strips,rows,spacing,xref,zref,slopes "
              "(split by ;);"
             " index 0 CL, 1 CDi, 2 CM"),
             "function\tcase\targs\tindex\tvalue"]
    for name, c in cases():
        res = solve(c)
        slopes = ";".join(repr(s) for s in c[10]) if c[10] else "-"
        args = ",".join([*(repr(float(v)) if isinstance(v, float) else str(v) for v in c[:10]),
                         slopes])
        for idx, val in enumerate(res):
            lines.append(f"vlm_general\t{name}\t{args}\t{idx}\t{mp.nstr(val, 30)}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"wrote {OUT.relative_to(ROOT)}: {len(lines) - 3} rows")


if __name__ == "__main__":
    main()
