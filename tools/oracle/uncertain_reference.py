"""Reference derivatives and standard deviations for the `_u` forms of part 2.

It uses mpmath at 80 digits and the formulas of the documents (the thin-airfoil integrals of
the camber slope, the Thwaites and Head correlations, the NACA 6-series mean line). It does not
read the Rust derivatives. Each derivative is a central difference with a step of 1e-18 at 80
digits (error below 1e-30). Output: tests/data/uncertain_reference.tsv, columns

    function  output  values  std_devs  gradient  std_dev

`values`, `std_devs` and `gradient` are comma lists; `std_dev` is the square root of
sum (g_i u_i)^2 (identity correlation). Run: python3 tools/oracle/uncertain_reference.py
"""

from collections.abc import Callable
from pathlib import Path
from typing import Any

from mpmath import acos, cos, log, mp, mpf, pi, power, quad, sqrt

Num = Any
Fn = Callable[..., Any]
Row = tuple[str, int, list[str], list[str], Fn]

mp.dps = 80
H = mpf(10) ** -(mp.dps // 4 - 2)


def grad(f: Fn, x: list[Num]) -> list[Num]:
    """Central-difference gradient at 80 digits."""
    out = []
    for k in range(len(x)):
        up = [mpf(v) for v in x]
        dn = up.copy()
        up[k] += H
        dn[k] -= H
        out.append((f(*up) - f(*dn)) / (2 * H))
    return out


def lambda_(theta: Num, nu: Num, dudx: Num) -> Num:
    """Thwaites lambda."""
    return theta**2 / nu * dudx


def l_cb(lam: Num) -> Num:
    """Evaluate the reference formula."""
    if lam >= 0:
        return (
            mpf("0.22") + mpf("1.402") * lam + mpf("0.018") * lam / (lam + mpf("0.107"))
        )
    return mpf("0.22") + mpf("1.57") * lam - mpf("1.8") * lam**2


def h_cb(lam: Num) -> Num:
    """Evaluate the reference formula."""
    z = mpf("0.25") - lam
    r = mpf(0)
    for c in ("4576", "-3337", "854", "-83.5", "4.14", "2.0"):
        r = r * z + mpf(c)
    return r


def h1_cb(h: Num) -> Num:
    """Evaluate the reference formula."""
    if h <= mpf("1.6"):
        return mpf("3.3") + mpf("0.8234") * power(h - mpf("1.1"), mpf("-1.287"))
    return mpf("3.3") + mpf("1.5501") * power(h - mpf("0.6778"), mpf("-3.064"))


def f_cb(h1: Num) -> Num:
    """Evaluate the reference formula."""
    return mpf("0.0306") * power(h1 - 3, mpf("-0.6169"))


def lt_cf(h: Num, re: Num) -> Num:
    """Ludwieg-Tillmann friction."""
    return mpf("0.246") * power(10, mpf("-0.678") * h) * power(re, mpf("-0.268"))


def g_of(a: Num) -> Num:
    """Evaluate the reference formula."""
    t = a * a * (log(a) / 2 - mpf(1) / 4) if a != 0 else mpf(0)
    return -(t + mpf(1) / 4) / (1 - a)


def h_of(a: Num) -> Num:
    """Evaluate the reference formula."""
    oma = 1 - a
    return (oma**2 * log(oma) / 2 - oma**2 / 4) / oma + g_of(a)


def yc(a: Num, cl: Num, x: Num) -> Num:
    """NACA 6-series mean line ordinate."""
    oma, omx, ax = 1 - a, 1 - x, a - x
    br = (
        ax**2 * log(abs(ax)) / 2 - omx**2 * log(omx) / 2 + omx**2 / 4 - ax**2 / 4
    ) / oma
    return cl / (2 * pi * (a + 1)) * (br - x * log(x) + g_of(a) - h_of(a) * x)


def slope(a: Num, cl: Num, x: Num) -> Num:
    """NACA 6-series mean line slope."""
    h = mpf(10) ** -20
    return (yc(a, cl, x + h) - yc(a, cl, x - h)) / (2 * h)


def thin_slope(m: Num, p: Num, x: Num) -> Num:
    """Camber slope of a NACA 4-digit line."""
    return 2 * m / p**2 * (p - x) if x <= p else 2 * m / (1 - p) ** 2 * (p - x)


def thin_integral(m: Num, p: Num, n: int) -> Num:
    """Integral over theta in [0, pi] of (dz/dx) cos(n theta), x = (1 - cos theta)/2."""
    tb = acos(1 - 2 * p)

    def f(t: Num) -> Num:
        return thin_slope(m, p, (1 - cos(t)) / 2) * cos(n * t)

    return quad(f, [0, tb]) + quad(f, [tb, pi])


def thin_all(m: Num, p: Num, alpha: Num) -> list[Num]:
    """Thin-airfoil outputs."""
    i0, i1, i2 = (thin_integral(m, p, n) for n in (0, 1, 2))
    al0 = -(i1 - i0) / pi
    cl = 2 * pi * (alpha - al0)
    a0, a1, a2 = alpha - i0 / pi, 2 * i1 / pi, 2 * i2 / pi
    return [al0, cl, -(pi / 2) * (a0 + a1 - a2 / 2), (pi / 4) * (a2 - a1)]


def kp_delta(lam: Num) -> Num:
    """Evaluate the reference formula."""
    return mpf("0.3") - lam / 120


def kp_theta(lam: Num) -> Num:
    """Evaluate the reference formula."""
    return mpf(37) / 315 - lam / 945 - lam * lam / 9072


def kp_wall(lam: Num) -> Num:
    """Evaluate the reference formula."""
    return 2 + lam / 6


def thin_out(o: int) -> Fn:
    """Output o of thin_all."""
    return lambda a, b, c: thin_all(a, b, c)[o]


def thin_fourier(n: int) -> Fn:
    """Fourier coefficient n."""
    return lambda a, b: 2 * thin_integral(a, b, n) / pi


def single(name: str, vals: tuple[str, ...], sd: str, f: Fn) -> list[Row]:
    """One row per value of a one-input function."""
    return [(name, 0, [v], [sd], f) for v in vals]


def rows() -> list[Row]:
    """All reference rows."""
    r: list[Row] = []
    lams = ("-0.05", "0.03", "0.07")
    r += single("thwaites_l_cb", lams, "0.004", l_cb)
    r += single("thwaites_h_cb", lams, "0.004", h_cb)
    ks = ("-8", "0.5", "9")
    r += single("kp_delta_star_ratio", ks, "0.2", kp_delta)
    r += single("kp_theta_ratio", ks, "0.2", kp_theta)
    r += single("kp_wall_shear_parameter", ks, "0.2", kp_wall)
    r += single("head_h1_cb", ("1.3", "1.9", "2.4"), "0.02", h1_cb)
    r += single("head_entrainment_f_cb", ("3.5", "5.0"), "0.05", f_cb)
    r += [
        ("ludwieg_tillmann_cf", 0, [h, re], ["0.02", "50"], lt_cf)
        for h, re in (("1.4", "3000"), ("2.2", "800"))
    ]
    r.append(
        (
            "thwaites_lambda",
            0,
            ["0.001", "0.00001", "2.5"],
            ["0.00005", "0.0000005", "0.1"],
            lambda_,
        )
    )
    for a in ("0.2", "0.8"):
        r.extend(
            (
                ("naca6_mean_line_g_h", 0, [a], ["0.01"], g_of),
                ("naca6_mean_line_g_h", 1, [a], ["0.01"], h_of),
            )
        )
    for a, cl, x in (("0.8", "0.4", "0.3"), ("0.5", "0.6", "0.7")):
        r.extend(
            (
                ("naca6_mean_line", 0, [a, cl, x], ["0.01", "0.02", "0.01"], yc),
                ("naca6_mean_line", 1, [a, cl, x], ["0.01", "0.02", "0.01"], slope),
            )
        )
    for m, p, al in (("0.02", "0.4", "0.05"), ("0.04", "0.7", "0.02")):
        r += [
            ("thin_naca4", o, [m, p, al], ["0.001", "0.02", "0.01"], thin_out(o))
            for o in range(4)
        ]
    r += [
        (
            f"thin_naca4_fourier:{n}",
            0,
            ["0.03", "0.4"],
            ["0.002", "0.02"],
            thin_fourier(n),
        )
        for n in (1, 2, 3, 7)
    ]
    return r


def main() -> None:
    """Write the reference file."""
    lines = []
    for name, out, vals, sds, f in rows():
        x = [mpf(v) for v in vals]
        g = grad(f, x)
        sd = sqrt(sum((gi * mpf(s)) ** 2 for gi, s in zip(g, sds, strict=True)))
        lines.append(
            "\t".join(
                [
                    name,
                    str(out),
                    ",".join(vals),
                    ",".join(sds),
                    ",".join(str(mp.nstr(v, 40)) for v in g),
                    str(mp.nstr(sd, 40)),
                ]
            )
        )
    path = (
        Path(__file__).resolve().parents[2]
        / "tests"
        / "data"
        / "uncertain_reference.tsv"
    )
    path.write_text("\n".join(lines) + "\n")
    print("wrote", len(lines), "rows")


if __name__ == "__main__":
    main()
