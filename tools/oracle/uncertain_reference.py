#!/usr/bin/env python3
"""Reference derivatives and standard deviations for the `_u` forms of part 2.

It uses mpmath at 80 digits and the formulas of the documents (the thin-airfoil integrals of
the camber slope, the Thwaites and Head correlations, the NACA 6-series mean line). It does not
read the Rust derivatives. Each derivative is a central difference with a step of 1e-18 at 80
digits (error below 1e-30). Output: tests/data/uncertain_reference.tsv, columns

    function  output  values  std_devs  gradient  std_dev

`values`, `std_devs` and `gradient` are comma lists; `std_dev` is the square root of
sum (g_i u_i)^2 (identity correlation). Run: python3 tools/oracle/uncertain_reference.py
"""
import os
import sys

from mpmath import mp, mpf, sqrt, log, pi, cos, sin, acos, quad, power

mp.dps = 80
H = mpf(10) ** -18


def grad(f, x):
    out = []
    for k in range(len(x)):
        up = [mpf(v) for v in x]
        dn = list(up)
        up[k] += H
        dn[k] -= H
        out.append((f(*up) - f(*dn)) / (2 * H))
    return out


def lambda_(theta, nu, dudx):
    return theta**2 / nu * dudx


def l_cb(lam):
    if lam >= 0:
        return mpf("0.22") + mpf("1.402") * lam + mpf("0.018") * lam / (lam + mpf("0.107"))
    return mpf("0.22") + mpf("1.57") * lam - mpf("1.8") * lam**2


def h_cb(lam):
    z = mpf("0.25") - lam
    r = mpf(0)
    for c in ("4576", "-3337", "854", "-83.5", "4.14", "2.0"):
        r = r * z + mpf(c)
    return r


def h1_cb(h):
    if h <= mpf("1.6"):
        return mpf("3.3") + mpf("0.8234") * power(h - mpf("1.1"), mpf("-1.287"))
    return mpf("3.3") + mpf("1.5501") * power(h - mpf("0.6778"), mpf("-3.064"))


def f_cb(h1):
    return mpf("0.0306") * power(h1 - 3, mpf("-0.6169"))


def lt_cf(h, re):
    return mpf("0.246") * power(10, mpf("-0.678") * h) * power(re, mpf("-0.268"))


def g_of(a):
    t = a * a * (log(a) / 2 - mpf(1) / 4) if a != 0 else mpf(0)
    return -(t + mpf(1) / 4) / (1 - a)


def h_of(a):
    oma = 1 - a
    return (oma**2 * log(oma) / 2 - oma**2 / 4) / oma + g_of(a)


def yc(a, cl, x):
    oma, omx, ax = 1 - a, 1 - x, a - x
    br = (ax**2 * log(abs(ax)) / 2 - omx**2 * log(omx) / 2 + omx**2 / 4 - ax**2 / 4) / oma
    return cl / (2 * pi * (a + 1)) * (br - x * log(x) + g_of(a) - h_of(a) * x)


def slope(a, cl, x):
    h = mpf(10) ** -20
    return (yc(a, cl, x + h) - yc(a, cl, x - h)) / (2 * h)


def thin_slope(m, p, x):
    return 2 * m / p**2 * (p - x) if x <= p else 2 * m / (1 - p) ** 2 * (p - x)


def thin_integral(m, p, n):
    """Integral over theta in [0, pi] of (dz/dx) cos(n theta), x = (1 - cos theta)/2."""
    tb = acos(1 - 2 * p)
    f = lambda t: thin_slope(m, p, (1 - cos(t)) / 2) * cos(n * t)
    return quad(f, [0, tb]) + quad(f, [tb, pi])


def thin_all(m, p, alpha):
    i0, i1, i2 = (thin_integral(m, p, n) for n in (0, 1, 2))
    al0 = -(i1 - i0) / pi
    cl = 2 * pi * (alpha - al0)
    a0, a1, a2 = alpha - i0 / pi, 2 * i1 / pi, 2 * i2 / pi
    return [al0, cl, -(pi / 2) * (a0 + a1 - a2 / 2), (pi / 4) * (a2 - a1)]


def rows():
    r = []
    for lam in ("-0.05", "0.03", "0.07"):
        r.append(("thwaites_l_cb", 0, [lam], ["0.004"], l_cb))
        r.append(("thwaites_h_cb", 0, [lam], ["0.004"], h_cb))
    for lam in ("-8", "0.5", "9"):
        r.append(("kp_delta_star_ratio", 0, [lam], ["0.2"], lambda l: mpf("0.3") - l / 120))
        r.append(("kp_theta_ratio", 0, [lam], ["0.2"], lambda l: mpf(37) / 315 - l / 945 - l * l / 9072))
        r.append(("kp_wall_shear_parameter", 0, [lam], ["0.2"], lambda l: 2 + l / 6))
    for h in ("1.3", "1.9", "2.4"):
        r.append(("head_h1_cb", 0, [h], ["0.02"], h1_cb))
    for h1 in ("3.5", "5.0"):
        r.append(("head_entrainment_f_cb", 0, [h1], ["0.05"], f_cb))
    for h, re in (("1.4", "3000"), ("2.2", "800")):
        r.append(("ludwieg_tillmann_cf", 0, [h, re], ["0.02", "50"], lt_cf))
    r.append(("thwaites_lambda", 0, ["0.001", "0.00001", "2.5"], ["0.00005", "0.0000005", "0.1"], lambda_))
    for a in ("0.2", "0.8"):
        r.append(("naca6_mean_line_g_h", 0, [a], ["0.01"], g_of))
        r.append(("naca6_mean_line_g_h", 1, [a], ["0.01"], h_of))
    for a, cl, x in (("0.8", "0.4", "0.3"), ("0.5", "0.6", "0.7")):
        r.append(("naca6_mean_line", 0, [a, cl, x], ["0.01", "0.02", "0.01"], yc))
        r.append(("naca6_mean_line", 1, [a, cl, x], ["0.01", "0.02", "0.01"], slope))
    for m, p, al in (("0.02", "0.4", "0.05"), ("0.04", "0.7", "0.02")):
        for o in range(4):
            r.append(("thin_naca4", o, [m, p, al], ["0.001", "0.02", "0.01"], lambda a, b, c, o=o: thin_all(a, b, c)[o]))
    for n in (1, 2, 3, 7):
        r.append((f"thin_naca4_fourier:{n}", 0, ["0.03", "0.4"], ["0.002", "0.02"],
                  lambda a, b, n=n: 2 * thin_integral(a, b, n) / pi))
    return r


def main():
    lines = []
    for name, out, vals, sds, f in rows():
        x = [mpf(v) for v in vals]
        g = grad(f, x)
        sd = sqrt(sum((gi * mpf(s)) ** 2 for gi, s in zip(g, sds)))
        lines.append("\t".join([
            name, str(out), ",".join(vals), ",".join(sds),
            ",".join(mp.nstr(v, 40) for v in g), mp.nstr(sd, 40)]))
    here = os.path.dirname(os.path.abspath(__file__))
    path = os.path.join(here, "..", "..", "tests", "data", "uncertain_reference.tsv")
    with open(path, "w") as fh:
        fh.write("\n".join(lines) + "\n")
    print("wrote", len(lines), "rows")


if __name__ == "__main__":
    sys.exit(main())
