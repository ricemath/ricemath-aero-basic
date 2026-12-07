"""Fresh oracle points for SVERIF 2: inputs that are not in tests/fixtures/.

Uses the oracle modules of tools/oracle/ (read only). Route O is mpmath at 60 digits; route X
(numpy and scipy, or the code under --upstream-src PATH) goes in the last column, or '-'.
Run: python3 -I tools/sverif/fresh_points.py [--upstream-src PATH]
"""

from __future__ import annotations

import argparse
import datetime as dt
import importlib
import math
import pathlib
import sys
from itertools import chain
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Callable

    from tools.oracle.gen_fixtures import Writer

mp = importlib.import_module("mpmath")
np = importlib.import_module("numpy")

ROOT = pathlib.Path(__file__).resolve().parents[2]
AP = argparse.ArgumentParser()
AP.add_argument("--upstream-src", default=None)
OPT = AP.parse_args()
if OPT.upstream_src:
    sys.path.insert(0, OPT.upstream_src)
sys.path.insert(0, str(ROOT / "tools" / "oracle"))
fo = importlib.import_module("formulas")
gf = importlib.import_module("gen_fixtures")

TES = gf.TES


def seen(name: str) -> set[tuple[str, tuple[float, ...]]]:
    """Return the (function, inputs) pairs of one fixture file."""
    out = set()
    for line in (ROOT / "tests" / "fixtures" / name).read_text().splitlines():
        f = line.split("\t")
        if len(f) > 5 and not line.startswith("#") and f[0] != "function":
            out.add((f[0], tuple(float(v) for v in f[3].split(","))))
    return out


def _thickness(put: Callable, w: Writer, n: int) -> int:
    """Thickness, surface and maximum thickness rows of the four-digit family."""
    r, mpa = w.r, gf.mpa
    for te in TES:
        for t0, x0 in ((0.09, 0.0173), (0.21, 0.62), (0.15, 0.9999), (0.11, 1e-5), (0.17, 0.43)):
            a = [r(t0), r(x0)]
            put(("naca4_thickness", te, f"t{n}"), a, ([fo.thickness(*mpa(a), te)],
                [w.m.thickness(*a, te)], [gf.x_thickness(*a, te)], None), bounds=(a[0], 16.0))
            n += 1
        for m0, p0, t0 in ((0.035, 0.37, 0.14), (0.08, 0.71, 0.2)):
            for x0 in (0.0, 1e-5, 0.3699, 0.3701, 0.9):
                a = [r(m0), r(p0), r(t0), r(x0)]
                o = fo.surface(mpa(a)[:2], *mpa(a)[2:], te)
                yc, sl = gf.x_camber(a[0], a[1], a[3])
                xs = gf.x_surface(gf.x_thickness(a[2], a[3], te), yc, sl, a[3])
                put(("naca4_surface", te, f"s{n}"), a, (o, w.m.surface(*a, te), xs, None),
                    bounds=(1.0, 16.0))
                n += 1
        for t0 in (0.17, 0.05, 0.77):
            a = [r(t0)]
            put(("naca4_thickness_max", te, f"m{n}"), a, (fo.thickness_max(*mpa(a), te),
                w.m.thickness_max(*a, te), None, None))
            n += 1
    return n


def _camber4(put: Callable, w: Writer, n: int) -> int:
    """Camber rows of the four-digit family."""
    r, mpa = w.r, gf.mpa
    for m0, p0 in ((0.035, 0.37), (0.08, 0.71), (0.011, 0.02), (0.45, 0.6)):
        for x0 in (1e-4, 0.0173, 0.3699, 0.3701, 0.71, 0.98):
            a = [r(m0), r(p0), r(x0)]
            put(("naca4_camber", "-", f"c{n}"), a, (list(fo.camber(*mpa(a))),
                w.m.camber(*a), gf.x_camber(*a), None), bounds=(a[0], 16.0))
            n += 1
    return n


def _solve(put: Callable, w: Writer) -> None:
    """Dense linear solves."""
    r, mpa = w.r, gf.mpa
    rng = np.random.default_rng(7)
    mats = [[[0.0, 2.0, 1.0, 3.0], [1.0, 1.0, 0.0, 2.0], [3.0, 0.0, 1.0, 1.0]]]
    for size in (3, 4, 7):
        mat = rng.uniform(-1, 1, (size, size + 1))
        mat[:, :size] += np.eye(size) * size
        mats.append(mat.tolist())
    for i, mat in enumerate(mats):
        size = len(mat)
        a = [r(v) for row in mat for v in row]
        rows = [a[q * (size + 1):(q + 1) * (size + 1)] for q in range(size)]
        o = fo.solve([mpa(q) for q in rows])
        x = np.linalg.solve(np.array([q[:size] for q in rows]), np.array([q[size] for q in rows]))
        mirror = w.m.solve([[w.dtype(v) for v in q] for q in rows])
        put(("solve_dense", "-", f"a{i}"), a, (o, mirror, [float(v) for v in x], None))


def _thin(put: Callable, w: Writer, n: int) -> int:
    """Thin-airfoil rows."""
    r, mpa = w.r, gf.mpa
    kmin = 128.0 if w.dtype is np.float32 else 16.0
    for m0, p0 in ((0.035, 0.37), (0.07, 0.8), (0.01, 0.06), (0.05, 0.94)):
        for a0 in (0.03, -0.07):
            a = [r(m0), r(p0), r(a0)]
            put(("thin_naca4", "-", f"h{n}"), a, (fo.thin(*mpa(a)), w.m.thin(*a), gf.x_thin(*a),
                None), bounds=(0.0, kmin))
            n += 1
        for k in (4, 25, 400):
            a = [r(m0), r(p0)]
            put(("thin_naca4_fourier", f"n:{k}", f"f{n}"), a, ([2 * fo.thin_integrals(*mpa(a), k)
                / mp.pi], [w.m.fourier(*a, k)], None, None))
            n += 1
    return n


def _naca5(put: Callable, w: Writer, n: int) -> int:
    """Five-digit constants, camber and surface rows."""
    r, mpa = w.r, gf.mpa
    for c0, p0 in ((0.2, 0.08), (0.55, 0.33), (1.2, 0.22), (1.9, 0.4), (0.05, 0.051)):
        a = [r(c0), r(p0)]
        put(("naca5_constants", "-", f"k{n}"), a, (fo.naca5_constants(*mpa(a)),
            w.m.naca5_constants(*a), gf.x_naca5(*a), None))
        for x0 in (0.01, 0.2, 0.7):
            b = [*a, r(x0)]
            put(("naca5_camber", "-", f"c{n}"), b, (fo.naca5_camber(*mpa(b)), w.m.naca5_camber(*b),
                None, None), bounds=(b[0] / 10, 16.0))
        n += 1
    for te in TES:
        for c0, p0, t0, x0 in ((0.55, 0.33, 0.15, 0.4), (0.2, 0.08, 0.1, 0.01),
                               (1.2, 0.22, 0.2, 0.9)):
            a = [r(c0), r(p0), r(t0), r(x0)]
            m = mpa(a)
            o = fo.surface((None, None), m[2], m[3], te, fo.naca5_camber(m[0], m[1], m[3]))
            put(("naca5_surface", te, f"s{n}"), a, (o, w.m.naca5_surface(*a, te), None, None),
                bounds=(1.0, 16.0))
            n += 1
    return n


def _joukowski(put: Callable, w: Writer, n: int) -> int:
    """Joukowski point, lift and pressure rows."""
    r, mpa = w.r, gf.mpa
    for mux, muy in ((0.03, 0.0), (0.2, 0.12), (0.07, 0.31)):
        beta = math.atan2(muy, 1 + mux)
        for th in (0.3, 2.2, 5.0):
            a = [r(mux), r(muy), r(th)]
            put(("joukowski_point", "-", f"p{n}"), a, (fo.jk_point(*mpa(a)), w.m.jk_point(*a),
                gf.x_jk(a[0], a[1], 0.0, a[2])[0], None), bounds=(1.0, 16.0))
            n += 1
        for al in (0.07, -0.12):
            a = [r(mux), r(muy), r(al)]
            put(("joukowski_lift", "-", f"l{n}"), a, (fo.jk_lift(*mpa(a)), w.m.jk_lift(*a), None,
                None))
            for dth in (0.2, 1.9, 4.4):
                b = [*a, r(dth - beta)]
                put(("joukowski_cp", "-", f"c{n}"), b, ([fo.jk_cp(*mpa(b))], [w.m.jk_cp(*b)],
                    [gf.x_jk(*b)[1]], None), bounds=(1.0, 16.0))
            n += 1
    return n


def _wings(put: Callable, w: Writer, n: int) -> int:
    """Elliptic wing, lifting line and vortex lattice rows."""
    r, mpa = w.r, gf.mpa
    for ar, a0, al in ((4.0, 5.8, 0.08), (12.0, 2 * math.pi, -0.03), (2.5, 6.1, 0.15)):
        a = [r(ar), r(a0), r(al)]
        cl = a[1] * a[2] / (1 + a[1] / (math.pi * a[0]))
        put(("elliptic_wing", "-", f"e{n}"), a, (fo.elliptic(*mpa(a)), w.m.elliptic(*a),
            [cl, cl * cl / (math.pi * a[0])], None))
        n += 1
    for raw, nt in (((7.0, 0.45, 0.09, 0.02, 5.9), 9), ((3.0, 0.8, 0.12, 0.0, 2 * math.pi), 5),
                    ((15.0, 0.2, 0.06, 0.04, 6.0), 14)):
        a = [r(v) for v in raw]
        put(("lifting_line", f"n:{nt}", f"w{n}"), a, (fo.lifting_line(mpa(a), nt),
            w.m.lifting_line(a, nt), gf.x_lifting_line(a, nt), None))
        n += 1
    for raw, ns in (((5.0, 0.7, 0.2, 0.06), 6), ((9.0, 0.3, -0.4, 0.03), 14),
                    ((2.0, 1.0, 1.0, 0.1), 4)):
        a = [r(v) for v in raw]
        m = mpa(a)
        put(("vlm", f"n:{ns}", f"v{n}"), a, (fo.vlm(m[:3], m[3], ns), w.m.vlm(*a, ns),
            gf.x_vlm(*a, ns), None))
        n += 1
    return n


def _panel(put: Callable, w: Writer, n: int) -> int:
    """Node and Hess-Smith panel rows."""
    r, mpa = w.r, gf.mpa
    cases = (((0.03, 0.35, 0.1), "open", 10), ((0.06, 0.55, 0.2), "closed", 18),
             ((0.015, 0.63, 0.16), "open", 14))
    for (m0, p0, t0), te, npan in cases:
        a = [r(m0), r(p0), r(t0)]
        nd = fo.nodes4(mpa(a), te, npan)
        o = list(chain.from_iterable(nd))
        put(("naca4_nodes", f"{te}:{npan}", f"n{n}"), a, (o, w.m.nodes4(*a, te, npan), None, None),
            bounds=(1.0, 16.0))
        flat = [r(float(v)) for v in o]
        h = [r(0.05), *flat]
        m = mpa(h)
        nodes = [[m[1 + 2 * i], m[2 + 2 * i]] for i in range(npan + 1)]
        fl = [[flat[2 * i], flat[2 * i + 1]] for i in range(npan + 1)]
        put(("hess_smith", "-", f"h{n}"), h, (fo.hess_smith(nodes, m[0]), w.m.hess_smith(fl, h[0]),
            gf.x_hess_smith(fl, h[0]), None), which=[0, 1, 2, 3, 3 + npan // 2],
            bounds=(1.0, 16.0))
        n += 1
    return n


def _edges(put: Callable, w: Writer, n: int) -> int:
    """Target neighbors, branch ends, high modes and regular near-cusp points.

    Bounds still come solely from the independent target-type mirror, never Rust.
    """
    r, mpa = w.r, gf.mpa
    def neighbors(x: float) -> list[float]:
        value = w.dtype(x)
        return [float(np.nextafter(value, w.dtype(-np.inf))), float(value),
                float(np.nextafter(value, w.dtype(np.inf)))]

    for p0 in (0.023, 0.37, 0.71, 0.977):
        p = r(p0)
        for x in neighbors(p):
            a = [r(0.037), p, x]
            put(("naca4_camber", "-", f"edge{n}"), a,
                (list(fo.camber(*mpa(a))), w.m.camber(*a), gf.x_camber(*a), None),
                bounds=(a[0], 16.0))
            n += 1
    for p0 in (0.05, 0.17, 0.4):
        a = [r(0.37), r(p0)]
        branch = r(float(fo.naca5_constants(*mpa(a))[0]))
        for x in neighbors(branch):
            b = [*a, x]
            put(("naca5_camber", "-", f"edge{n}"), b,
                (fo.naca5_camber(*mpa(b)), w.m.naca5_camber(*b), None, None),
                bounds=(b[0] / 10, 16.0))
            n += 1
    for p0 in (0.0001, 0.9999):
        for order in (1, 100000):
            a = [r(0.017), r(p0)]
            put(("thin_naca4_fourier", f"n:{order}", f"edge{n}"), a,
                ([2 * fo.thin_integrals(*mpa(a), order) / mp.pi],
                 [w.m.fourier(*a, order)], None, None))
            n += 1
    for delta in (-0.01, -0.0001, -0.000001, 0.000001, 0.0001, 0.01):
        a = [r(0.13), r(0.07), r(0.08), r(delta - math.atan2(0.07, 1.13))]
        put(("joukowski_cp", "-", f"edge{n}"), a,
            ([fo.jk_cp(*mpa(a))], [w.m.jk_cp(*a)], [gf.x_jk(*a)[1]], None),
            bounds=(1.0, 16.0))
        n += 1
    # Exact target inputs need more than 309 decimal digits before huge-angle reduction.
    with mp.workdps(400):
        a = [r(0.13), r(0.07), float(np.finfo(w.dtype).max)]
        put(("joukowski_point", "-", f"edge{n}"), a,
            (fo.jk_point(*mpa(a)), w.m.jk_point(*a), None, None), bounds=(1.0, 16.0))
    return n + 1


def _convergence(put: Callable, w: Writer, n: int) -> int:
    """Independent discrete mesh evidence; bounds are fixed before running Rust."""
    r, mpa = w.r, gf.mpa
    for count in (24, 48, 96):
        points = []
        for i in range(count + 1):
            theta = -2 * mp.pi * i / count
            zeta = mp.mpf("1.13") * mp.exp(1j * theta) - mp.mpf("0.13")
            z = zeta + 1 / zeta
            points.extend([r(float(z.real)), r(float(z.imag))])
        a = [r(0.083), *points]
        nodes = [mpa(a)[1 + 2 * i:3 + 2 * i] for i in range(count + 1)]
        fl = [[points[2 * i], points[2 * i + 1]] for i in range(count + 1)]
        put(("hess_smith", "-", f"convergence{count}"), a,
            (fo.hess_smith(nodes, mpa(a)[0]), w.m.hess_smith(fl, a[0]),
             gf.x_hess_smith(fl, a[0]), None), which=[0, 1, 2], bounds=(1.0, 16.0))
    for ar in (8.0, 32.0, 128.0):
        a = [r(ar), r(0.4), r(0.01), r(0), r(6)]
        put(("lifting_line", "n:12", f"efficiency{n}"), a,
            (fo.lifting_line(mpa(a), 12), w.m.lifting_line(a, 12),
             gf.x_lifting_line(a, 12), None))
        n += 1
    return n


def gen(w: Writer, used: set[tuple[str, tuple[float, ...]]]) -> None:
    """Add the fresh rows for the type of w (inputs rounded to the type, fixture inputs skipped)."""

    def put(
        key: tuple[str, str, str], args: list[float], routes: tuple,
        *, which: list[int] | None = None, bounds: tuple[float, float] = (0.0, 16.0),
    ) -> None:
        if (key[0], tuple(args)) not in used:
            w.values(key, args, routes, which=which, bounds=bounds)

    n = _thickness(put, w, 0)
    n = _camber4(put, w, n)
    _solve(put, w)
    for step in (_thin, _naca5, _joukowski, _wings, _panel, _edges, _convergence):
        n = step(put, w, n)


def main() -> None:
    """Write tests/sverif/generated/fresh_points.tsv."""
    date = dt.datetime.now(dt.UTC).date().isoformat()
    up = f"numpy {np.__version__} scipy {gf.scipy.__version__}"
    lines = [
        f"# generator: tools/sverif/fresh_points.py {date} mpmath {mp.__version__} upstream {up}",
        (
            "# columns: type function method case args index o scale k upstream. args: the comma "
            "list of the inputs. o: route O, 60 digits, 17 significant digits. "
            "check |y - o| <= k * eps * scale"
        ),
    ]
    for name, dtype, used in (("f64", np.float64, seen("cases.tsv")),
                              ("f32", np.float32, seen("cases_f32.tsv"))):
        w = gf.Writer(dtype)
        gen(w, used)
        for row in w.rows:
            if row[5] != "-":
                continue
            up_v = f"{float(row[9]):.17g}" if row[9] != "-" else "-"
            lines.append("\t".join([name, row[0], row[1], row[2], row[3], row[4],
                                    f"{float(row[6]):.17g}", row[7], row[8], up_v]))
    out = ROOT / "tests" / "sverif" / "generated" / "fresh_points.tsv"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines) + "\n")
    print(f"{len(lines) - 2} rows")


main()
