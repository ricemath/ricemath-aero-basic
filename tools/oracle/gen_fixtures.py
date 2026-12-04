"""Write tests/fixtures/cases.tsv, cases_f32.tsv and MANIFEST.

Run from the repository root with the oracle Python (mpmath, numpy, scipy):
    nice -n 10 python -I tools/oracle/gen_fixtures.py --date YYYY-MM-DD
"""

from __future__ import annotations

import argparse
import hashlib
import importlib
import math
import pathlib
import sys
import warnings

import mpmath as mp
import numpy as np
import scipy
from scipy import integrate, optimize

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
fo = importlib.import_module("formulas")
mi = importlib.import_module("mirror")

VERSION = "1.0"
ROOT = pathlib.Path(__file__).resolve().parents[2]
FIX = ROOT / "tests" / "fixtures"
SOURCES = ["tools/oracle/formulas.py", "tools/oracle/mirror.py", "tools/oracle/gen_fixtures.py"]
COLUMNS = ["function", "method", "case", "args", "index", "error", "o", "scale", "k", "x"]
AGREE = 1e-30
TES = ("open", "closed")
XA = {"open": (0.2969, -0.1260, -0.3516, 0.2843, -0.1015),
      "closed": (0.2969, -0.1260, -0.3516, 0.2843, -0.1036)}


def pow2ceil(v: float) -> float:
    """Return the smallest power of two at least v (v > 0)."""
    return 2.0 ** math.ceil(math.log2(v))


def text(v: float) -> str:
    """Return the shortest round-trip text of a float64 value."""
    if math.isnan(v):
        return "nan"
    if math.isinf(v):
        return "inf" if v > 0 else "-inf"
    return repr(float(v))


class Writer:
    """Collects the rows of one file and the measurements of its header."""

    def __init__(self, dtype: type) -> None:
        """Start an empty file for the type."""
        self.dtype = dtype
        self.m = mi.Mirror(dtype)
        self.eps = float(np.finfo(dtype).eps)
        self.big = float(np.finfo(dtype).max)
        self.rows: list[list[str]] = []
        self.worst: dict[str, float] = {}
        self.os_diff = 0.0
        self.os_rows = 0
        self.x_dropped = 0

    def r(self, v: float) -> float:
        """Round an input to the type (exact as float64)."""
        return float(self.dtype(v))

    def note_s(self, o: mp.mpf, s: mp.mpf, scale: float) -> None:
        """Compare route O with route S; stop when they differ by more than AGREE * scale."""
        d = float(abs(o - s)) / scale
        self.os_diff = max(self.os_diff, d)
        self.os_rows += 1
        if not d <= AGREE:
            msg = f"routes O and S differ: {o} {s} (relative {d:.3e})"
            raise ValueError(msg)

    def value(self, key: tuple, args: list[float], routes: tuple,
              bounds: tuple[float, float] = (0.0, 16.0)) -> None:
        """Add one value row (or a NotFinite row when o overflows the type).

        key = (function, method, case, index); routes = (O, mirror, X, S);
        bounds = (floor, minimum k). The scale is max(|o|, floor) (1 for o = 0 and
        no floor; an oracle value below 1e-45 in magnitude is a value 0 of the exact formula).
        A floor is the natural size of a result that can be near 0 by cancellation (a
        coordinate in chord units, a pressure coefficient). Route X is kept when
        |x - o| <= 1e-6 (scale + |o|).
        """
        o, mirror, x, s = routes
        floor, kmin = bounds
        function, method, case, index = key
        if abs(o) < mp.mpf(10) ** -45:
            o = mp.mpf(0)
        of = float(o) if abs(o) < mp.mpf(10) ** 300 else math.inf
        if not abs(of) <= self.big:
            if mirror is not None:
                msg = f"mirror finite but oracle not: {key} {args}"
                raise ValueError(msg)
            self.error_row(key[:3], args, "NotFinite")
            return
        if mirror is None:
            msg = f"mirror not finite: {key} {args} o={of}"
            raise ValueError(msg)
        scale = max(abs(of), floor) if floor > 0 else (abs(of) if of != 0 else 1.0)
        if s is not None:
            self.note_s(o, s, scale)
        err = abs(float(mirror) - of) / (self.eps * scale)
        tag = f"{function} {method.split(':')[0]}"
        self.worst[tag] = max(self.worst.get(tag, 0.0), err)
        k = max(kmin, pow2ceil(4 * err)) if err > 0 else kmin
        xs = "-"
        if x is not None and math.isfinite(x):
            if abs(x - of) <= 1e-6 * (scale + abs(of)):
                xs = text(x)
            else:
                self.x_dropped += 1
        self.rows.append([function, method, case, ",".join(text(a) for a in args), str(index),
                          "-", text(of), text(scale), text(k), xs])

    def values(self, key: tuple, args: list[float], routes: tuple,
               which: list[int] | None = None,
               bounds: tuple[float, float] = (0.0, 16.0)) -> None:
        """Add components with routes (O, mirror, X, S) and bounds (floor, minimum k)."""
        o, mirror, x, s = routes
        for i in which if which is not None else range(len(o)):
            self.value((*key, i), args, (o[i], mirror[i], None if x is None else x[i],
                                        None if s is None else s[i]), bounds)

    def error_row(self, key: tuple, args: list[float], error: str) -> None:
        """Add one error row; key = (function, method, case)."""
        function, method, case = key
        self.rows.append([function, method, case, ",".join(text(a) for a in args), "0", error,
                          "nan", "nan", "nan", "-"])

    def errors(self, function: str, bad: list[tuple], method: str = "-") -> None:
        """Add the error rows of a function: (args, argument name or error)."""
        for i, (args, name) in enumerate(bad):
            err = name if name in ("Singular", "NotFinite") else f"InvalidInput:{name}"
            self.error_row((function, method, f"bad{i}_{name}"), [self.r(a) for a in args], err)


def mpa(args: list[float]) -> list[mp.mpf]:
    """Return the exact mpmath values of the inputs."""
    return [fo.mpf(a) for a in args]


# ---- seed: NACA 4-digit --------------------------------------------------------------------


def x_thickness(t: float, x: float, te: str) -> float:
    """Route X: numpy float64 of the printed polynomial."""
    a = XA[te]
    return float(5 * t * (a[0] * np.sqrt(x) + a[1] * x + a[2] * x**2 + a[3] * x**3
                          + a[4] * x**4))


def x_camber(m: float, p: float, x: float) -> list[float]:
    """Route X: numpy float64 of the printed mean line."""
    if m == 0:
        return [0.0, 0.0]
    if x < p:
        return [m / p**2 * (2 * p * x - x**2), 2 * m / p**2 * (p - x)]
    return [m / (1 - p) ** 2 * ((1 - 2 * p) + 2 * p * x - x**2), 2 * m / (1 - p) ** 2 * (p - x)]


def x_surface(yt: float, yc: float, s: float, x: float) -> list[float]:
    """Route X: the surface points with theta = arctan(slope)."""
    th = np.arctan(s)
    return [float(x - yt * np.sin(th)), float(yc + yt * np.cos(th)),
            float(x + yt * np.sin(th)), float(yc - yt * np.cos(th))]


XS = [0.0, 1e-30, 1e-8, 0.0025, 0.05, 0.1, 0.25, 0.3, 0.39999, 0.4, 0.40001, 0.5, 0.75, 0.9,
      0.99, 0.999999, 1.0]


def gen_naca4(w: Writer) -> None:
    """Rows of naca4_thickness, naca4_camber, naca4_surface, naca4_thickness_max."""
    n = 0
    for te in TES:
        for t0 in [0.12, 0.06, 0.24]:
            for x0 in XS:
                args = [w.r(t0), w.r(x0)]
                m = mpa(args)
                o = fo.thickness(*m, te)
                s = fo.thickness_s(*m, te) if x0 > 0 else None
                w.value(
                    ("naca4_thickness", te, f"t{n}", 0),
                    args,
                    (o, w.m.thickness(*args, te), x_thickness(*args, te), s),
                    bounds=(args[0], 16.0),
                )
                n += 1
        w.errors("naca4_thickness", [([0.0, 0.5], "t"), ([1.5, 0.5], "t"),
                                     ([math.nan, 0.5], "t"), ([0.12, -1e-9], "x"),
                                     ([0.12, 1.0000001], "x"), ([0.12, math.inf], "x")], te)
    n = 0
    for m0, p0 in [(0.02, 0.4), (0.04, 0.4), (0.06, 0.1), (0.09, 0.9), (0.0, 0.0), (0.0, 0.4),
                   (0.03, 0.05)]:
        for x0 in XS:
            args = [w.r(m0), w.r(p0), w.r(x0)]
            m = mpa(args)
            o = fo.camber(*m)
            s = fo.camber_s(*m) if 0 < x0 < 1 and x0 != p0 else None
            w.values(
                ("naca4_camber", "-", f"c{n}"),
                args,
                (list(o), w.m.camber(*args), x_camber(*args), s),
                which=None,
                bounds=(args[0], 16.0),
            )
            n += 1
    w.errors("naca4_camber", [([-0.01, 0.4, 0.5], "m"), ([0.6, 0.4, 0.5], "m"),
                              ([0.02, 0.0, 0.5], "p"), ([0.02, 1.0, 0.5], "p"),
                              ([0.02, math.nan, 0.5], "p"), ([0.0, -0.1, 0.5], "p"),
                              ([0.02, 0.4, 2.0], "x")])
    n = 0
    for te in TES:
        for m0, p0, t0 in [(0.02, 0.4, 0.12), (0.0, 0.0, 0.12), (0.04, 0.4, 0.15),
                           (0.09, 0.2, 0.3)]:
            for x0 in [0.0, 1e-6, 0.01, 0.1, 0.2, 0.4, 0.6, 0.95, 1.0]:
                args = [w.r(m0), w.r(p0), w.r(t0), w.r(x0)]
                m = mpa(args)
                o = fo.surface(m[:2], *m[2:], te)
                s = fo.surface_s(m[:2], *m[2:], te) if 0 < x0 < 1 and x0 != p0 else None
                yt = x_thickness(args[2], args[3], te)
                yc, sl = x_camber(args[0], args[1], args[3])
                w.values(
                    ("naca4_surface", te, f"s{n}"),
                    args,
                    (o, w.m.surface(*args, te), x_surface(yt, yc, sl, args[3]), s),
                    which=None,
                    bounds=(1.0, 16.0),
                )
                n += 1
        w.errors("naca4_surface", [([0.02, 0.0, 0.12, 0.5], "p"), ([0.02, 0.4, 0.0, 0.5], "t"),
                                   ([0.02, 0.4, 0.12, -0.5], "x"),
                                   ([math.inf, 0.4, 0.12, 0.5], "m")], te)
    gen_naca4_thickness_max(w)


def gen_naca4_thickness_max(w: Writer) -> None:
    """Rows of naca4_thickness_max, after the other NACA 4-digit rows."""
    n = 0
    for te in TES:
        for t0 in [0.12, 0.01, 0.3, 1.0, 1e-6]:
            args = [w.r(t0)]
            m = mpa(args)
            o = fo.thickness_max(*m, te)
            s = fo.thickness_max_s(*m, te)
            a = XA[te]
            xo = optimize.brentq(lambda x, a=a: (a[0] / (2 * np.sqrt(x)) + a[1] + 2 * a[2] * x
                                                 + 3 * a[3] * x**2 + 4 * a[4] * x**3), 0.1, 0.5,
                                 xtol=1e-300, rtol=4 * np.finfo(float).eps)
            w.values(
                ("naca4_thickness_max", te, f"m{n}"),
                args,
                (o, w.m.thickness_max(*args, te), [xo, x_thickness(args[0], xo, te)], s),
            )
            n += 1
        w.errors("naca4_thickness_max", [([0.0], "t"), ([math.nan], "t")], te)


def gen_solve(w: Writer) -> None:
    """Rows of solve_dense."""
    rng = np.random.default_rng(20261201)
    mats = [[[2.0, 4.0]],
            [[0.0, 1.0, 3.0], [2.0, 1.0, 5.0]],
            [[1.0, 1 / 2, 1 / 3, 1.0], [1 / 2, 1 / 3, 1 / 4, 0.0], [1 / 3, 1 / 4, 1 / 5, 0.0]],
            [[1e-20, 1.0, 1.0], [1.0, 1.0, 2.0]]]
    for size in (5, 8):
        a = rng.uniform(-1, 1, (size, size + 1))
        a[:, :size] += np.eye(size) * size
        mats.append(a.tolist())
    a = rng.uniform(-1, 1, (6, 7))
    mats.append(a.tolist())
    for i, mat in enumerate(mats):
        n = len(mat)
        args = [w.r(v) for row in mat for v in row]
        rows = [args[r * (n + 1):(r + 1) * (n + 1)] for r in range(n)]
        o = fo.solve([mpa(r) for r in rows])
        s = fo.solve_s([mpa(r) for r in rows])
        x = np.linalg.solve(np.array([r[:n] for r in rows]), np.array([r[n] for r in rows]))
        w.values(
            ("solve_dense", "-", f"a{i}"),
            args,
            (o, w.m.solve([[w.dtype(v) for v in r] for r in rows]), [float(v) for v in x], s),
        )
    w.errors("solve_dense", [([1.0, 2.0, 1.0, 2.0, 4.0, 1.0], "Singular"),
                             ([0.0, 0.0, 1.0, 0.0, 0.0, 1.0], "Singular"),
                             ([1.0, math.nan, 1.0, 1.0, 2.0, 3.0], "a"),
                             ([0.0, 1.0], "Singular")])


# ---- thin airfoil --------------------------------------------------------------------------


def x_thin(m: float, p: float, alpha: float) -> list[float]:
    """Route X: scipy.integrate.quad of the defining integrals."""
    def sl(th: float) -> float:
        return x_camber(m, p, (1 - math.cos(th)) / 2)[1]
    tp = math.acos(1 - 2 * p) if m > 0 else 1.0
    ii = [integrate.quad(lambda th, k=k: sl(th) * math.cos(k * th), 0, math.pi, points=[tp],
                         epsabs=1e-15, epsrel=1e-13)[0] for k in range(3)]
    al0 = (ii[0] - ii[1]) / math.pi
    a0 = alpha - ii[0] / math.pi
    a1, a2 = 2 * ii[1] / math.pi, 2 * ii[2] / math.pi
    return [al0, 2 * math.pi * (alpha - al0), -math.pi / 2 * (a0 + a1 - a2 / 2),
            math.pi / 4 * (a2 - a1)]


def gen_thin(w: Writer) -> None:
    """Rows of thin_naca4 and thin_naca4_fourier."""
    n = 0
    for m0, p0 in [(0.02, 0.4), (0.04, 0.4), (0.06, 0.1), (0.09, 0.9), (0.0, 0.0), (0.02, 0.5),
                   (1e-6, 0.3), (0.05, 0.05), (0.05, 0.95)]:
        for a0 in [0.0, 0.05, -0.1]:
            args = [w.r(m0), w.r(p0), w.r(a0)]
            m = mpa(args)
            o = fo.thin(*m)
            s = fo.thin(*m, fo.thin_integrals_s)
            which = [i for i in range(4) if not (a0 == 0 and m0 == 0)]
            kmin = 128.0 if w.dtype is np.float32 else 16.0
            w.values(
                ("thin_naca4", "-", f"t{n}"),
                args,
                (o, w.m.thin(*args), x_thin(*args), s),
                which=which,
                bounds=(0.0, kmin if 7 <= n <= 15 and p0 == 0.05 else 16.0),
            )
            n += 1
    w.errors("thin_naca4", [([0.02, 0.0, 0.1], "p"), ([-0.02, 0.4, 0.1], "m"),
                            ([0.02, 0.4, math.nan], "alpha")])
    n = 0
    for m0, p0 in [(0.02, 0.4), (0.06, 0.1), (0.09, 0.9), (0.04, 0.5)]:
        for k in [1, 2, 3, 5, 10, 37, 200]:
            args = [w.r(m0), w.r(p0)]
            m = mpa(args)
            o = 2 * fo.thin_integrals(*m, k) / mp.pi
            s = 2 * fo.thin_integrals_s(*m, k) / mp.pi if k <= 37 else None
            w.value(
                ("thin_naca4_fourier", f"n:{k}", f"f{n}", 0),
                args,
                (o, w.m.fourier(*args, k), None, s),
            )
            n += 1
    w.errors("thin_naca4_fourier", [([0.02, 0.4], "n")], "n:0")


# ---- NACA 5-digit --------------------------------------------------------------------------


def x_naca5(cl: float, p: float) -> list[float]:
    """Route X: scipy brentq for m and scipy.integrate.quad for k1."""
    m = optimize.brentq(lambda mm: mm * (1 - math.sqrt(mm / 3)) - p, p, 4 / 3, xtol=1e-300,
                        rtol=4 * np.finfo(float).eps)

    def sl(th: float) -> float:
        x = (1 - math.cos(th)) / 2
        return (3 * x * x - 6 * m * x + m * m * (3 - m)) / 6 if x < m else -(m**3) / 6
    i1 = integrate.quad(lambda th: sl(th) * math.cos(th), 0, math.pi,
                        points=[math.acos(1 - 2 * m)], epsabs=1e-15, epsrel=1e-13)[0]
    return [m, cl / (2 * i1)]


def gen_naca5(w: Writer) -> None:
    """Rows of naca5_constants, naca5_camber and naca5_surface."""
    sets = [(0.3, 0.05), (0.3, 0.1), (0.3, 0.15), (0.3, 0.2), (0.3, 0.25), (0.15, 0.15),
            (0.45, 0.1), (0.75, 0.2), (1e-3, 0.4), (0.3, 0.4), (2.0, 0.05)]
    for i, (c0, p0) in enumerate(sets):
        args = [w.r(c0), w.r(p0)]
        m = mpa(args)
        o = fo.naca5_constants(*m)
        s = fo.naca5_constants(*m, s=True)
        w.values(
            ("naca5_constants", "-", f"k{i}"),
            args,
            (o, w.m.naca5_constants(*args), x_naca5(*args), s),
        )
    w.errors("naca5_constants", [([0.0, 0.15], "design_cl"), ([0.3, 0.049], "p"),
                                 ([0.3, 0.41], "p"), ([math.nan, 0.15], "design_cl"),
                                 ([2.1, 0.15], "design_cl")])
    n = 0
    for c0, p0 in [(0.3, 0.15), (0.3, 0.05), (0.6, 0.25), (0.15, 0.1)]:
        for x0 in [0.0, 1e-6, 0.03, 0.1, 0.2, 0.3, 0.6, 0.99, 1.0]:
            args = [w.r(c0), w.r(p0), w.r(x0)]
            m = mpa(args)
            o = fo.naca5_camber(*m)
            mm = o and fo.naca5_constants(m[0], m[1])[0]
            s = fo.naca5_camber(*m, s=True) if 0 < x0 < 1 and abs(m[2] - mm) > 1e-6 else None
            w.values(
                ("naca5_camber", "-", f"c{n}"),
                args,
                (o, w.m.naca5_camber(*args), None, s),
                which=None,
                bounds=(args[0] / 10, 16.0),
            )
            n += 1
    w.errors("naca5_camber", [([0.3, 0.15, -0.1], "x"), ([-0.3, 0.15, 0.5], "design_cl")])
    n = 0
    for te in TES:
        for c0, p0, t0 in [(0.3, 0.15, 0.12), (0.3, 0.1, 0.18)]:
            for x0 in [0.0, 0.05, 0.15, 0.5, 1.0]:
                args = [w.r(c0), w.r(p0), w.r(t0), w.r(x0)]
                m = mpa(args)
                yc_sl = fo.naca5_camber(m[0], m[1], m[3])
                o = fo.surface((None, None), m[2], m[3], te, yc_sl)
                s = None
                if 0 < x0 < 1:
                    s = fo.surface_s((None, None), m[2], m[3], te,
                                     fo.naca5_camber(m[0], m[1], m[3], s=True))
                w.values(
                    ("naca5_surface", te, f"s{n}"),
                    args,
                    (o, w.m.naca5_surface(*args, te), None, s),
                    which=None,
                    bounds=(1.0, 16.0),
                )
                n += 1
        w.errors("naca5_surface", [([0.3, 0.15, 0.0, 0.5], "t"), ([0.3, 0.5, 0.12, 0.5], "p")],
                 te)


# ---- Joukowski -----------------------------------------------------------------------------


def x_jk(mux: float, muy: float, alpha: float, th: float) -> tuple[list[float], float]:
    """Route X: numpy complex of the map and of the complex velocity."""
    r = abs(complex(1 + mux, muy))
    beta = math.atan2(muy, 1 + mux)
    z0 = complex(-mux, muy)
    z = z0 + r * np.exp(1j * th)
    zz = z + 1 / z
    g = 4 * math.pi * r * math.sin(alpha + beta)
    wv = (np.exp(-1j * alpha) - r * r * np.exp(1j * alpha) / (z - z0) ** 2
          + 1j * g / (2 * math.pi * (z - z0)))
    return [float(zz.real), float(zz.imag)], float(1 - abs(wv / (1 - 1 / z**2)) ** 2)


JK = [(0.0, 0.0), (0.1, 0.0), (0.1, 0.05), (0.05, 0.1), (0.3, 0.2), (1e-6, 1e-6), (0.5, 0.5)]


def gen_joukowski(w: Writer) -> None:
    """Rows of joukowski_point, joukowski_lift and joukowski_cp."""
    n = 0
    for mux, muy in JK:
        for th in [0.0, 0.5, 1.5, 3.0, math.pi, 4.0, -1.0]:
            args = [w.r(mux), w.r(muy), w.r(th)]
            m = mpa(args)
            w.values(
                ("joukowski_point", "-", f"p{n}"),
                args,
                (
                    fo.jk_point(*m),
                    w.m.jk_point(*args),
                    x_jk(args[0], args[1], 0.0, args[2])[0],
                    fo.jk_point_s(*m),
                ),
                which=None,
                bounds=(1.0, 16.0),
            )
            n += 1
    w.errors("joukowski_point", [([-0.1, 0.0, 1.0], "mux"), ([0.1, 0.6, 1.0], "muy"),
                                 ([0.1, 0.1, math.inf], "theta")])
    n = 0
    for mux, muy in JK:
        for al in [0.0, 0.1, -0.05, 0.3]:
            args = [w.r(mux), w.r(muy), w.r(al)]
            m = mpa(args)
            o = fo.jk_lift(*m)
            which = [1] if o[2] == 0 else [0, 1, 2]
            s = fo.jk_lift_s(*m) if mux in (0.1, 0.3) and al in (0.1, -0.05) else None
            w.values(
                ("joukowski_lift", "-", f"l{n}"),
                args,
                (o, w.m.jk_lift(*args), None, s),
                which=which,
            )
            n += 1
    w.errors("joukowski_lift", [([0.1, -0.1, 0.1], "muy"), ([0.1, 0.1, math.nan], "alpha")])
    n = 0
    for mux, muy in JK[1:5]:
        beta = math.atan2(muy, 1 + mux)
        for al in [0.0, 0.1]:
            for dth in [0.05, 0.5, 1.5, 2.5, 3.0, 4.0, 5.5, 6.2]:
                th = dth - beta
                args = [w.r(mux), w.r(muy), w.r(al), w.r(th)]
                m = mpa(args)
                w.value(
                    ("joukowski_cp", "-", f"c{n}", 0),
                    args,
                    (fo.jk_cp(*m), w.m.jk_cp(*args), x_jk(*args)[1], fo.jk_cp_s(*m)),
                    bounds=(1.0, 16.0),
                )
                n += 1
    w.errors("joukowski_cp", [([0.1, 0.1, 0.1, math.nan], "theta"),
                              ([0.7, 0.1, 0.1, 1.0], "mux")])


# ---- Hess-Smith ----------------------------------------------------------------------------


def x_hess_smith(nodes: list[list[float]], alpha: float) -> list[float]:
    """Route X: numpy float64 with complex logarithms and numpy.linalg.solve."""
    z = np.array([complex(x, y) for x, y in nodes])
    a, b = z[:-1], z[1:]
    t = (b - a) / abs(b - a)
    mid = (a + b) / 2
    n = len(a)
    lg = np.log((mid[:, None] - a[None, :]) / (mid[:, None] - b[None, :]))
    np.fill_diagonal(lg, -1j * np.pi)
    vs = np.conj(np.conj(t)[None, :] * lg / (2 * np.pi))
    vv = -1j * vs
    nrm = 1j * t
    an = (vs * np.conj(nrm[:, None])).real
    bv = (vv * np.conj(nrm[:, None])).real.sum(axis=1)
    u = complex(math.cos(alpha), math.sin(alpha))
    mat = np.zeros((n + 1, n + 1))
    rhs = np.zeros(n + 1)
    mat[:n, :n] = an
    mat[:n, n] = bv
    rhs[:n] = -(u * np.conj(nrm)).real
    st = (vs * np.conj(t[:, None])).real
    sv = (vv * np.conj(t[:, None])).real.sum(axis=1)
    mat[n, :n] = st[0] + st[n - 1]
    mat[n, n] = sv[0] + sv[n - 1]
    rhs[n] = -((u * np.conj(t[0])).real + (u * np.conj(t[n - 1])).real)
    sol = np.linalg.solve(mat, rhs)
    vt = (u * np.conj(t)).real + st @ sol[:n] + sv * sol[n]
    cp = 1 - vt**2
    ln = abs(b - a)
    chord = float(max(abs(z - z[0])))
    f = -(cp * ln) * nrm
    fsum = f.sum()
    mz = float((mid.real * f.imag - mid.imag * f.real).sum())
    return [float(2 * sol[n] * ln.sum() / chord), float((fsum * np.conj(1j * u)).real / chord),
            -mz / chord**2, *[float(v) for v in cp]]


def gen_hess_smith(w: Writer) -> None:
    """Rows of hess_smith (args: alpha, then the nodes x0, y0, x1, y1, ...)."""
    shapes = [((0.0, 0.0, 0.12), "closed", 16, [0.0, 0.0873]),
              ((0.02, 0.4, 0.12), "closed", 24, [0.0698, -0.05]),
              ((0.04, 0.4, 0.15), "open", 20, [-0.0349]),
              ((0.06, 0.3, 0.06), "closed", 12, [0.1])]
    n = 0
    for (m0, p0, t0), te, npan, alphas in shapes:
        nd = fo.nodes4((fo.mpf(m0), fo.mpf(p0), fo.mpf(t0)), te, npan)
        flat = [w.r(float(v)) for pt in nd for v in pt]
        for al in alphas:
            args = [w.r(al), *flat]
            m = mpa(args)
            nodes = [[m[1 + 2 * i], m[2 + 2 * i]] for i in range(npan + 1)]
            o = fo.hess_smith(nodes, m[0])
            s = fo.hess_smith(nodes, m[0], s=True)
            fl = [[flat[2 * i], flat[2 * i + 1]] for i in range(npan + 1)]
            which = [0, 1, 2, 3, 3 + npan // 4, 3 + npan // 2, 2 + npan]
            w.values(
                ("hess_smith", "-", f"h{n}"),
                args,
                (o, w.m.hess_smith(fl, args[0]), x_hess_smith(fl, args[0]), s),
                which=which,
                bounds=(1.0, 16.0),
            )
            n += 1
    poly = [12, *[v for k in range(13) for v in (math.cos(-2 * math.pi * k / 12),
                                                  math.sin(-2 * math.pi * k / 12))]]
    for al in [0.0, 0.2]:
        args = [w.r(al), *[w.r(v) for v in poly[1:]]]
        m = mpa(args)
        nodes = [[m[1 + 2 * i], m[2 + 2 * i]] for i in range(13)]
        fl = [[args[1 + 2 * i], args[2 + 2 * i]] for i in range(13)]
        w.values(
            ("hess_smith", "-", f"h{n}"),
            args,
            (
                fo.hess_smith(nodes, m[0]),
                w.m.hess_smith(fl, args[0]),
                x_hess_smith(fl, args[0]),
                fo.hess_smith(nodes, m[0], s=True),
            ),
            which=[0, 1, 3, 6, 9],
            bounds=(1.0, 16.0),
        )
        n += 1
    sq = [1.0, 0.0, 0.0, -0.1, -1.0, 0.0, 0.0, 0.1, 1.0, 0.0]
    w.errors("hess_smith", [([0.1, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0], "nodes"),
                            ([0.1, 1.0, 0.0, 0.0, -0.1, 0.0, -0.1, 0.0, 0.1, 1.0, 0.0], "nodes"),
                            ([math.nan, *sq], "alpha"),
                            ([0.1, 1.0, 0.0, 0.0, math.inf, -1.0, 0.0, 0.0, 0.1, 1.0, 0.0],
                             "nodes")])


# ---- panel nodes ---------------------------------------------------------------------------


def gen_nodes(w: Writer) -> None:
    """Rows of naca4_nodes (method <te>:<n>, args m, p, t)."""
    shapes = [((0.02, 0.4, 0.12), "closed", 24), ((0.0, 0.0, 0.12), "open", 16),
              ((0.04, 0.4, 0.15), "open", 40), ((0.09, 0.1, 0.3), "closed", 4)]
    for n, ((m0, p0, t0), te, npan) in enumerate(shapes):
        args = [w.r(m0), w.r(p0), w.r(t0)]
        m = mpa(args)
        o = [v for pt in fo.nodes4(m, te, npan) for v in pt]
        s = [v for pt in fo.nodes4(m, te, npan, s=True) for v in pt]
        xs = []
        for i in range(npan + 1):
            half = npan // 2
            k = half - i if i <= half else i - half
            x = math.sin(math.pi * k / npan) ** 2
            yt = x_thickness(args[2], x, te)
            yc, sl = x_camber(args[0], args[1], x)
            sf = x_surface(yt, yc, sl, x)
            xs += sf[2:] if i <= half else sf[:2]
        which = sorted({0, 1, 2, 3, npan - 1, npan, npan + 1, npan + 2, 2 * npan - 2,
                        2 * npan - 1, 2 * npan, 2 * npan + 1, npan // 2 + 1})
        w.values(
            ("naca4_nodes", f"{te}:{npan}", f"n{n}"),
            args,
            (o, w.m.nodes4(*args, te, npan), xs, s),
            which=which,
            bounds=(1.0, 16.0),
        )
    w.errors("naca4_nodes", [([0.02, 0.4, 0.12], "out")], "open:7")
    w.errors("naca4_nodes", [([0.02, 0.4, 0.12], "out")], "open:2")
    w.errors("naca4_nodes", [([0.02, 0.4, -0.12], "t")], "closed:8")


# ---- lifting line and elliptic wing --------------------------------------------------------


def x_lifting_line(wing: list[float], n: int) -> list[float]:
    """Route X: numpy float64 of the monoplane equation and numpy.linalg.solve."""
    ar, taper, a_r, wash, a0 = wing
    th = np.pi * np.arange(1, n + 1) / (2 * n)
    k = 2 * np.arange(1, n + 1) - 1
    mu = a0 / 4 * 2 / (ar * (1 + taper)) * (1 - (1 - taper) * np.cos(th))
    mat = np.sin(np.outer(th, k)) * (np.sin(th)[:, None] + mu[:, None] * k[None, :])
    a = np.linalg.solve(mat, mu * (a_r - wash * np.cos(th)) * np.sin(th))
    tot = float((k * a * a).sum())
    return [float(np.pi * ar * a[0]), float(np.pi * ar * tot), float(a[0] ** 2 / tot)]


def gen_lifting_line(w: Writer) -> None:
    """Rows of lifting_line (method n:<terms>) and elliptic_wing."""
    cases = [((6.0, 1.0, 0.1, 0.0, 2 * math.pi), 8), ((8.0, 0.4, 0.08, 0.035, 2 * math.pi), 12),
             ((6.0, 0.5, 0.0873, 0.0, 5.7), 4), ((20.0, 0.3, 0.05, 0.02, 6.0), 16),
             ((2.0, 1.0, 0.2, 0.0, 2 * math.pi), 10), ((6.0, 0.0, 0.1, 0.0, 2 * math.pi), 8),
             ((7.0, 0.6, 0.0, -0.05, 2 * math.pi), 6), ((5.0, 1.0, 0.1, 0.0, 2 * math.pi), 1)]
    for i, (raw, nt) in enumerate(cases):
        args = [w.r(a) for a in raw]
        m = mpa(args)
        o = fo.lifting_line(m, nt)
        s = fo.lifting_line(m, nt, s=True)
        w.values(
            ("lifting_line", f"n:{nt}", f"w{i}"),
            args,
            (o, w.m.lifting_line(args, nt), x_lifting_line(args, nt), s),
        )
    w.errors("lifting_line", [([0.0, 1.0, 0.1, 0.0, 6.0], "aspect_ratio"),
                              ([6.0, -0.1, 0.1, 0.0, 6.0], "taper"),
                              ([6.0, 1.0, math.nan, 0.0, 6.0], "alpha_root"),
                              ([6.0, 1.0, 0.1, math.inf, 6.0], "washout"),
                              ([6.0, 1.0, 0.1, 0.0, 0.0], "a0")], "n:8")
    w.errors("lifting_line", [([6.0, 1.0, 0.1, 0.0, 6.0], "n")], "n:0")
    w.errors("lifting_line", [([6.0, 1.0, 0.0, 0.0, 6.0], "NotFinite")], "n:4")
    for i, raw in enumerate([(6.0, 2 * math.pi, 0.1), (1.0, 2 * math.pi, 0.2),
                             (30.0, 5.9, -0.05), (8.0, 2 * math.pi, 0.0), (1e30, 6.0, 0.1)]):
        args = [w.r(a) for a in raw]
        m = mpa(args)
        o = fo.elliptic(*m)
        s = fo.elliptic_s(*m) if raw[0] < 1e3 else None
        ar, a0, al = args
        cl = a0 * al / (1 + a0 / (math.pi * ar))
        w.values(
            ("elliptic_wing", "-", f"e{i}"),
            args,
            (o, w.m.elliptic(*args), [cl, cl * cl / (math.pi * ar)], s),
            which=[0] if raw[2] == 0 else [0, 1],
        )
    w.errors("elliptic_wing", [([0.0, 6.0, 0.1], "aspect_ratio"), ([6.0, -1.0, 0.1], "a0"),
                               ([6.0, 6.0, math.nan], "alpha")])


# ---- vortex lattice ------------------------------------------------------------------------


def x_vlm(ar: float, taper: float, sweep: float, alpha: float, n: int) -> list[float]:
    """Route X: numpy float64 of the horseshoe lattice (angle form) and numpy.linalg.solve."""
    area = 4 / ar
    cr = area / (1 + taper)
    ye = -1 + 2 * np.arange(n + 1) / n
    xe = abs(ye) * math.tan(sweep) + cr * (1 - (1 - taper) * abs(ye)) / 4
    yc = -1 + (2 * np.arange(n) + 1) / n
    xc = abs(yc) * math.tan(sweep) + 3 * cr * (1 - (1 - taper) * abs(yc)) / 4

    def leg(px: np.ndarray, py: np.ndarray, ax: np.ndarray, ay: np.ndarray) -> np.ndarray:
        dx, dy = px - ax, py - ay
        return (dx / np.hypot(dx, dy) + 1) / (4 * np.pi * dy)
    px, py = xc[:, None], yc[:, None]
    ax, ay, bx, by = xe[None, :-1], ye[None, :-1], xe[None, 1:], ye[None, 1:]
    ab = np.hypot(bx - ax, by - ay)
    h = ((bx - ax) * (py - ay) - (by - ay) * (px - ax)) / ab
    c1 = ((px - ax) * (bx - ax) + (py - ay) * (by - ay)) / (ab * np.hypot(px - ax, py - ay))
    c2 = ((px - bx) * (bx - ax) + (py - by) * (by - ay)) / (ab * np.hypot(px - bx, py - by))
    mat = (c1 - c2) / (4 * np.pi * h) - leg(px, py, ax, ay) + leg(px, py, bx, by)
    g = np.linalg.solve(mat, -math.sin(alpha) * np.ones(n))
    dy = 2 / n
    wt = (g[None, :] / (2 * np.pi) * (1 / (yc[:, None] - ye[None, 1:])
                                      - 1 / (yc[:, None] - ye[None, :-1]))).sum(axis=1)
    return [float(2 * g.sum() * dy / area), float(-(g * wt).sum() * dy / area)]


def gen_vlm(w: Writer) -> None:
    """Rows of vlm (method n:<strips>)."""
    cases = [((6.0, 1.0, 0.0, 0.1), 10), ((8.0, 0.5, 0.5236, 0.05), 12),
             ((3.0, 0.0, 0.7854, 0.1), 8), ((10.0, 0.4, 0.1, 0.0873), 16),
             ((6.0, 0.6, -0.35, -0.05), 10), ((4.0, 1.0, 0.0, 0.1), 2)]
    for i, (raw, ns) in enumerate(cases):
        args = [w.r(a) for a in raw]
        m = mpa(args)
        o = fo.vlm(m[:3], m[3], ns)
        s = fo.vlm(m[:3], m[3], ns, s=True)
        w.values(("vlm", f"n:{ns}", f"v{i}"), args, (o, w.m.vlm(*args, ns), x_vlm(*args, ns), s))
    w.errors("vlm", [([0.0, 1.0, 0.0, 0.1], "aspect_ratio"), ([6.0, -1.0, 0.0, 0.1], "taper"),
                     ([6.0, 1.0, 1.5, 0.1], "sweep"), ([6.0, 1.0, 0.0, math.inf], "alpha")],
             "n:10")
    w.errors("vlm", [([6.0, 1.0, 0.0, 0.1], "n")], "n:7")


# ---- files ---------------------------------------------------------------------------------


def write_file(w: Writer, path: pathlib.Path, date: str) -> None:
    """Write one fixture file with its header."""
    name = "f64" if w.dtype is np.float64 else "f32"
    worst = ", ".join(f"{k} {v:.2f}" for k, v in sorted(w.worst.items()))
    head = [
        (f"# generator: tools/oracle/gen_fixtures.py {VERSION}; python {sys.version.split()[0]}; "
         f"mpmath {mp.__version__}; numpy {np.__version__}; scipy {scipy.__version__}; "
         f"date {date}"),
        (f"# file: {name} values of every function of the plan; {len(w.rows)} rows; inputs "
         f"rounded to {name}"),
        ("# columns: function method case args index error o scale k x. args: the comma list "
         "of the inputs of the row, in the order of the signature (hess_smith: alpha, then the "
         "nodes x0, y0, x1, y1, ...; solve_dense: the augmented matrix row by row). method: "
         "'-', the trailing-edge form (open, closed), 'n:<count>' or '<te>:<count>'. index: "
         "the component of the result (0 for a scalar result)."),
        (f"# error: '-' or the Error variant (InvalidInput:<name>, NotFinite, Singular). o: "
         f"route O, mpmath {mp.__version__} at {fo.DPS} digits, as the nearest float64. scale: "
         "|o| (1 for 0)."),
        ("# check: |y - o| <= k * eps * scale (eps of the type). k: the smallest power of two "
         ">= 4 * (error of the float mirror tools/oracle/mirror.py in units of eps * scale), at "
         "least 16. thin_naca4 index 3 in f32: k at least 128 (cancellation in cm_c4)."),
        ("# x (route X): numpy float64, scipy.integrate.quad, scipy.optimize.brentq or "
         "numpy.linalg.solve; check |y - x| <= k * eps * scale + |x - o|; '-': none or dropped "
         "(|x - o| > 1e-6 of scale + |o|)"),
        (f"# largest difference of routes O and S (units of scale): {w.os_diff:.2e} over "
         f"{w.os_rows} values"),
        f"# largest error of the float mirror per function and method (eps * scale): {worst}",
        f"# x values dropped: {w.x_dropped}",
    ]
    lines = [*head, "\t".join(COLUMNS), *("\t".join(r) for r in w.rows)]
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    """Run the generator."""
    parser = argparse.ArgumentParser()
    parser.add_argument("--date", required=True)
    args = parser.parse_args()
    warnings.simplefilter("ignore", RuntimeWarning)
    warnings.simplefilter("ignore", integrate.IntegrationWarning)
    FIX.mkdir(parents=True, exist_ok=True)
    files = []
    for dtype, fname in [(np.float64, "cases.tsv"), (np.float32, "cases_f32.tsv")]:
        w = Writer(dtype)
        for part in (gen_naca4, gen_solve, gen_thin, gen_naca5, gen_joukowski, gen_hess_smith,
                     gen_nodes, gen_lifting_line, gen_vlm):
            part(w)
        path = FIX / fname
        write_file(w, path, args.date)
        files.append((path, len(w.rows)))
        print(f"{fname}: {len(w.rows)} rows; O-S {w.os_diff:.2e}; x dropped {w.x_dropped}")
        print("  worst:", ", ".join(f"{k} {v:.1f}" for k, v in sorted(w.worst.items())))
    manifest = [("# sha256 of each fixture file and of the generator sources; rows = data rows "
                 "(0 for a source file). Written by tools/oracle/gen_fixtures.py; checked by "
                 "tools/check_fixtures.py.")]
    for path, rows in files:
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        manifest.append(f"{digest}  {rows}  {path.relative_to(ROOT)}")
    for rel in SOURCES:
        digest = hashlib.sha256((ROOT / rel).read_bytes()).hexdigest()
        manifest.append(f"{digest}  0  {rel}")
    (FIX / "MANIFEST").write_text("\n".join(manifest) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
