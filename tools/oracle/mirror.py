"""Float mirror of the stated methods in numpy float64 or float32.

The generator runs each method of the seed code and of the stub docs in the float type and
measures its error against route O. The tolerance factor k of a fixture row is the smallest
power of two at least 4 times that error (in units of eps * scale), and at least 16. The mirror
uses the C library of the host (through numpy) for sqrt, hypot, sin, cos, tan, atan2 and log;
the crate uses libm; the factor 4 covers the difference. The mirror is not route X and not
route O. A method that gives an error in the crate gives None here.
"""

from __future__ import annotations

import itertools
import math

import numpy as np

MAX_STEPS = 2200
A = {"open": (0.2969, -0.1260, -0.3516, 0.2843, -0.1015),
     "closed": (0.2969, -0.1260, -0.3516, 0.2843, -0.1036)}
D = {"open": (0.14845, -0.1260, -0.7032, 0.8529, -0.406),
     "closed": (0.14845, -0.1260, -0.7032, 0.8529, -0.4144)}


class Mirror:
    """The methods in one float type."""

    def __init__(self, dtype: type) -> None:
        """Bind the float type (np.float64 or np.float32)."""
        self.f = dtype
        self.pi = dtype(math.pi)
        self.half_pi = dtype(math.pi / 2)
        self.quarter_pi = dtype(math.pi / 4)

    def fin(self, v: np.floating) -> np.floating | None:
        """Return v when it is finite, else None (the crate gives NotFinite)."""
        return v if np.isfinite(v) else None

    def bisect(self, fn: object, lo: np.floating, hi: np.floating) -> np.floating:
        """Return the root by the method of src/solve.rs."""
        a, b = lo, hi
        fa, fb = fn(a), fn(b)
        if fa == 0:
            return a
        if fb == 0:
            return b
        if not (fa < 0 < fb):
            msg = f"mirror: no bracket {a} {fa} {b} {fb}"
            raise ValueError(msg)
        half = self.f(0.5)
        for _ in range(MAX_STEPS):
            m = a + (b - a) * half
            if m <= a or m >= b:
                return a if abs(fa) <= abs(fb) else b
            fm = fn(m)
            if fm < 0:
                a, fa = m, fm
            elif fm > 0:
                b, fb = m, fm
            elif fm == 0:
                return m
            else:
                msg = "mirror: NaN"
                raise ValueError(msg)
        msg = "mirror: no convergence"
        raise ValueError(msg)

    def solve(self, a: list[list[np.floating]]) -> list[np.floating]:
        """Return the solution by the method of src/linalg.rs (in place on a copy)."""
        n = len(a)
        a = [list(r) for r in a]
        for k in range(n):
            piv, best = k, abs(a[k][k])
            for r in range(k + 1, n):
                if abs(a[r][k]) > best:
                    piv, best = r, abs(a[r][k])
            if not best > 0:
                msg = "mirror: singular"
                raise ValueError(msg)
            a[k], a[piv] = a[piv], a[k]
            pk = a[k][k]
            for r in range(k + 1, n):
                fr = a[r][k] / pk
                for j in range(k, n + 1):
                    a[r][j] = a[r][j] - fr * a[k][j]
        for k in range(n - 1, -1, -1):
            s = a[k][n]
            for j in range(k + 1, n):
                s = s - a[k][j] * a[j][n]
            a[k][n] = s / a[k][k]
        return [a[k][n] for k in range(n)]

    # ---- seed: NACA 4-digit ----------------------------------------------------------------

    def thickness(self, t: float, x: float, te: str) -> np.floating:
        """Return the half thickness by the method of src/naca4.rs."""
        f = self.f
        a0, a1, a2, a3, a4 = (f(c) for c in A[te])
        x = f(x)
        poly = a1 + x * (a2 + x * (a3 + x * a4))
        y = a0 * np.sqrt(x) + x * poly
        return f(5.0) * f(t) * y

    def camber(self, m: float, p: float, x: float) -> list[np.floating]:
        """Return [yc, slope] by the method of src/naca4.rs."""
        f = self.f
        m, p, x = f(m), f(p), f(x)
        if m == 0:
            return [f(0), f(0)]
        if x < p:
            c = m / (p * p)
            return [c * (x * ((p + p) - x)), (c + c) * (p - x)]
        q = f(1) - p
        c = m / (q * q)
        return [c * ((f(1) - x) * (q + (x - p))), (c + c) * (p - x)]

    def surface_from(self, yt: np.floating, yc: np.floating, s: np.floating,
                     x: float) -> list[np.floating]:
        """Return [xu, yu, xl, yl] from the thickness, the mean line and its slope."""
        f = self.f
        x = f(x)
        h = np.hypot(f(1), s)
        a = yt * s / h
        b = yt / h
        return [x - a, yc + b, x + a, yc - b]

    def surface(self, m: float, p: float, t: float, x: float, te: str) -> list[np.floating]:
        """Return the surface points by the method of src/naca4.rs."""
        yc, s = self.camber(m, p, x)
        return self.surface_from(self.thickness(t, x, te), yc, s, x)

    def thickness_max(self, t: float, te: str) -> list[np.floating]:
        """Return [x_max, yt_max] by the method of src/naca4.rs."""
        f = self.f
        c0, c1, c2, c3, c4 = (f(c) for c in D[te])

        def g(x: np.floating) -> np.floating:
            return -(c0 + np.sqrt(x) * (c1 + x * (c2 + x * (c3 + x * c4))))
        xm = self.bisect(g, f(0.1), f(0.5))
        return [xm, self.thickness(t, xm, te)]

    # ---- thin-airfoil theory ---------------------------------------------------------------

    def thin_ints(self, m: float, p: float, n: int) -> np.floating:
        """Return I_n by the method of src/thin_airfoil.rs."""
        f = self.f
        m, p = f(m), f(p)
        if m == 0:
            return f(0)
        one = f(1)
        c1 = (m + m) / (p * p)
        c2 = (m + m) / ((one - p) * (one - p))
        sp = f(2) * np.sqrt(p * (one - p))
        cp = one - (p + p)
        tp = np.arctan2(sp, cp)
        if n == 0:
            ja = (sp - cp * tp) * f(0.5)
            jb = -((cp * (self.pi - tp) + sp) * f(0.5))
            return c1 * ja + c2 * jb
        if n == 1:
            ja = (tp - sp * cp) * f(0.25)
            return (c1 - c2) * ja + c2 * self.quarter_pi
        fn = f(n)
        nt = fn * tp
        ja = (cp * np.sin(nt) / fn - sp * np.cos(nt)) / (f(2) * (fn * fn - one))
        return (c1 - c2) * ja

    def thin(self, m: float, p: float, alpha: float) -> list[np.floating]:
        """Return [alpha_l0, cl, cm_le, cm_c4]."""
        f = self.f
        al = f(alpha)
        i0, i1, i2 = (self.thin_ints(m, p, k) for k in range(3))
        al0 = (i0 - i1) / self.pi
        a0 = al - i0 / self.pi
        a1 = (i1 + i1) / self.pi
        a2 = (i2 + i2) / self.pi
        cl = (self.pi + self.pi) * (al - al0)
        return [al0, cl, -(self.half_pi * ((a0 + a1) - a2 * f(0.5))), self.quarter_pi * (a2 - a1)]

    def fourier(self, m: float, p: float, n: int) -> np.floating:
        """Return A_n = 2 I_n / pi."""
        i = self.thin_ints(m, p, n)
        return (i + i) / self.pi

    # ---- NACA 5-digit ----------------------------------------------------------------------

    def naca5_constants(self, cl: float, p: float) -> list[np.floating]:
        """Return [m, k1] by the method of src/naca5.rs."""
        f = self.f
        p = f(p)
        three = f(3)
        m = self.bisect(lambda mm: mm * (f(1) - np.sqrt(mm / three)) - p, p, f(4) / three)
        s1 = f(2) * np.sqrt(m * (f(1) - m))
        cm = f(1) - (m + m)
        tm = np.arctan2(s1, cm)
        s2 = tm * f(0.5) + s1 * cm * f(0.5)
        s3 = s1 - s1 * s1 * s1 / three
        i1 = (((f(0.75) - three * m) + m * m * (three - m)) * s1 + (three * m - f(1.5)) * s2
              + f(0.75) * s3) / f(6) + m * m * m * s1 / f(6)
        return [m, f(cl) / (i1 + i1)]

    def naca5_camber(self, cl: float, p: float, x: float) -> list[np.floating]:
        """Return [yc, slope]."""
        f = self.f
        m, k1 = self.naca5_constants(cl, p)
        x = f(x)
        three = f(3)
        if x < m:
            c = k1 / f(6)
            d = m * m * (three - m)
            return [c * (x * (x * (x - three * m) + d)), c * ((three * x) * (x - (m + m)) + d)]
        e = k1 * m * m * m / f(6)
        return [e * (f(1) - x), -e]

    def naca5_surface(self, cl: float, p: float, t: float, x: float,
                      te: str) -> list[np.floating]:
        """Return the surface points of a 5-digit airfoil."""
        yc, s = self.naca5_camber(cl, p, x)
        return self.surface_from(self.thickness(t, x, te), yc, s, x)

    # ---- Joukowski -------------------------------------------------------------------------

    def jk_circle(self, mux: float, muy: float, th: np.floating) -> tuple:
        """Return r, xi, eta of the circle point."""
        f = self.f
        mux, muy = f(mux), f(muy)
        r = np.hypot(f(1) + mux, muy)
        return r, r * np.cos(th) - mux, muy + r * np.sin(th)

    def jk_point(self, mux: float, muy: float, th: float) -> list[np.floating]:
        """Return [x, y] by the method of src/joukowski.rs."""
        _, xi, eta = self.jk_circle(mux, muy, self.f(th))
        d = xi * xi + eta * eta
        return [xi + xi / d, eta - eta / d]

    def jk_lift(self, mux: float, muy: float, alpha: float) -> list[np.floating]:
        """Return [cl, chord, gamma]."""
        f = self.f
        r = np.hypot(f(1) + f(mux), f(muy))
        beta = np.arctan2(f(muy), f(1) + f(mux))
        gamma = f(4) * self.pi * r * np.sin(f(alpha) + beta)

        def dx(th: np.floating) -> np.floating:
            r_, xi, eta = self.jk_circle(mux, muy, th)
            dxi = -r_ * np.sin(th)
            deta = r_ * np.cos(th)
            rho = xi * xi + eta * eta
            drho = f(2) * (xi * dxi + eta * deta)
            return dxi + (dxi * rho - xi * drho) / (rho * rho)
        th = self.bisect(dx, self.half_pi, f(3) * self.half_pi)
        chord = f(2) - self.jk_point(mux, muy, th)[0]
        return [(gamma + gamma) / chord, chord, gamma]

    def jk_cp(self, mux: float, muy: float, alpha: float, th: float) -> np.floating:
        """Return the pressure coefficient on the surface."""
        f = self.f
        al, th = f(alpha), f(th)
        _, xi, eta = self.jk_circle(mux, muy, th)
        beta = np.arctan2(f(muy), f(1) + f(mux))
        q = f(2) * (np.sin(th - al) + np.sin(al + beta))
        num = np.hypot((xi * xi - eta * eta) - f(1), f(2) * xi * eta)
        d = num / (xi * xi + eta * eta)
        v = q / d
        return f(1) - v * v

    # ---- Hess-Smith ------------------------------------------------------------------------

    def hess_smith_panels(self, nd: list[tuple]) -> list[tuple]:
        """Return panel lengths, tangents, normals and midpoints in node order."""
        f = self.f
        pan = []
        for (x1, y1), (x2, y2) in itertools.pairwise(nd):
            dx, dy = x2 - x1, y2 - y1
            ln = np.hypot(dx, dy)
            tx, ty = dx / ln, dy / ln
            pan.append(((x1, y1), (x2, y2), ln, (tx, ty), (-ty, tx),
                        ((x1 + x2) * f(0.5), (y1 + y2) * f(0.5))))
        return pan

    def hess_smith_influence(self, pan: list[tuple], tw: np.floating) -> object:
        """Return the source and vortex influence at each panel midpoint."""
        f = self.f

        def infl(i: int, j: int) -> tuple:
            if i == j:
                lr, beta = f(0), self.pi
            else:
                mx, my = pan[i][5]
                (ax, ay), (bx, by) = pan[j][0], pan[j][1]
                r1x, r1y, r2x, r2y = mx - ax, my - ay, mx - bx, my - by
                lr = np.log(np.hypot(r1x, r1y) / np.hypot(r2x, r2y))
                beta = np.arctan2(r1x * r2y - r1y * r2x, r1x * r2x + r1y * r2y)
            us, vs = lr / tw, beta / tw
            (tx, ty), (nx, ny) = pan[j][3], pan[j][4]
            return ((us * tx + vs * nx, us * ty + vs * ny), (vs * tx - us * nx, vs * ty - us * ny))

        return infl

    def hess_smith(self, nodes: list[list[float]], alpha: float) -> list[np.floating]:
        """Return [cl_circulation, cl_pressure, cm_origin, cp...] by the method of src/panel.rs."""
        f = self.f
        nd = [(f(x), f(y)) for x, y in nodes]
        pan = self.hess_smith_panels(nd)
        n = len(pan)
        tw = self.pi + self.pi
        al = f(alpha)
        ca, sa = np.cos(al), np.sin(al)
        infl = self.hess_smith_influence(pan, tw)

        def dot(a: tuple, b: tuple) -> np.floating:
            return a[0] * b[0] + a[1] * b[1]
        vel = [[infl(i, j) for j in range(n)] for i in range(n)]
        rows = []
        for i in range(n):
            ni = pan[i][4]
            row = [dot(vel[i][j][0], ni) for j in range(n)]
            g = f(0)
            for j in range(n):
                g = g + dot(vel[i][j][1], ni)
            row += [g, -(ca * ni[0] + sa * ni[1])]
            rows.append(row)
        t0, tn = pan[0][3], pan[n - 1][3]
        row = [dot(vel[0][j][0], t0) + dot(vel[n - 1][j][0], tn) for j in range(n)]
        g = f(0)
        for j in range(n):
            g = g + (dot(vel[0][j][1], t0) + dot(vel[n - 1][j][1], tn))
        row += [g, -((ca * t0[0] + sa * t0[1]) + (ca * tn[0] + sa * tn[1]))]
        rows.append(row)
        sol = self.solve(rows)
        q, gam = sol[:n], sol[n]
        cps = []
        for i in range(n):
            ti = pan[i][3]
            vt = ca * ti[0] + sa * ti[1]
            for j in range(n):
                vt = vt + (q[j] * dot(vel[i][j][0], ti) + gam * dot(vel[i][j][1], ti))
            cps.append(f(1) - vt * vt)
        x0, y0 = nd[0]
        chord = f(0)
        total = f(0)
        for x, y in nd:
            chord = max(chord, np.hypot(x - x0, y - y0))
        fx = fy = mz = f(0)
        for cp, pj in zip(cps, pan, strict=True):
            total = total + pj[2]
            px = -cp * pj[4][0] * pj[2]
            py = -cp * pj[4][1] * pj[2]
            fx, fy = fx + px, fy + py
            mz = mz + (pj[5][0] * py - pj[5][1] * px)
        out = [(gam + gam) * total / chord, (ca * fy - sa * fx) / chord, -mz / (chord * chord)]
        return [self.fin(v) for v in out + cps]

    # ---- panel nodes -----------------------------------------------------------------------

    def nodes4(self, m: float, p: float, t: float, te: str, n: int) -> list[np.floating]:
        """Return the flat list x0, y0, x1, y1, ... by the method of src/nodes.rs."""
        f = self.f
        half = n // 2
        out = []
        for i in range(n + 1):
            k = half - i if i <= half else i - half
            s = np.sin(self.pi * f(k) / f(n))
            x = s * s
            sf = self.surface(m, p, t, x, te)
            out += [sf[2], sf[3]] if i <= half else [sf[0], sf[1]]
        return out

    # ---- lifting line ----------------------------------------------------------------------

    def lifting_line(self, wing: list[float], n: int) -> list[np.floating]:
        """Return [cl, cdi, e] by the method of src/lifting_line.rs."""
        f = self.f
        ar, taper, a_root, wash, a0 = wing
        ar, taper, a_root, wash, a0 = f(ar), f(taper), f(a_root), f(wash), f(a0)
        one = f(1)
        cr_b = f(2) / (ar * (one + taper))
        rows = []
        for j in range(1, n + 1):
            th = self.pi * f(j) / f(2 * n)
            c, sn = np.cos(th), np.sin(th)
            mu = a0 * f(0.25) * cr_b * (one - (one - taper) * c)
            al = a_root - wash * c
            row = []
            for k in range(1, n + 1):
                fk = f(2 * k - 1)
                row.append(np.sin(fk * th) * (sn + fk * mu))
            row.append(mu * al * sn)
            rows.append(row)
        a = self.solve(rows)
        tot = f(0)
        for k in range(n):
            tot = tot + f(2 * k + 1) * a[k] * a[k]
        pa = self.pi * ar
        return [self.fin(pa * a[0]), self.fin(pa * tot), self.fin(a[0] * a[0] / tot)]

    def elliptic(self, ar: float, a0: float, alpha: float) -> list[np.floating]:
        """Return [cl, cdi] of the elliptic wing."""
        f = self.f
        ar, a0, al = f(ar), f(a0), f(alpha)
        pa = self.pi * ar
        cl = a0 * al / (f(1) + a0 / pa)
        return [self.fin(cl), self.fin(cl * cl / pa)]

    # ---- vortex lattice --------------------------------------------------------------------

    def vlm(self, ar: float, taper: float, sweep: float, alpha: float,
            n: int) -> list[np.floating]:
        """Return [cl, cdi] by the method of src/vlm.rs."""
        f = self.f
        ar, taper, sweep, al = f(ar), f(taper), f(sweep), f(alpha)
        one = f(1)
        area = f(4) / ar
        cr = area / (one + taper)
        tl = np.tan(sweep)
        fp = f(4) * self.pi

        def chord(y: np.floating) -> np.floating:
            return cr * (one - (one - taper) * abs(y))

        def edge(k: int) -> tuple:
            y = -one + f(2) * f(k) / f(n)
            return abs(y) * tl + chord(y) * f(0.25), y

        def ctrl(k: int) -> tuple:
            y = -one + f(2 * k + 1) / f(n)
            return abs(y) * tl + chord(y) * f(0.75), y

        def leg(px: np.floating, py: np.floating, a: tuple) -> np.floating:
            r1x, r1y = px - a[0], py - a[1]
            return (r1x / np.hypot(r1x, r1y) + one) / (fp * r1y)

        def w(px: np.floating, py: np.floating, a: tuple, b: tuple) -> np.floating:
            r0x, r0y = b[0] - a[0], b[1] - a[1]
            r1x, r1y = px - a[0], py - a[1]
            r2x, r2y = px - b[0], py - b[1]
            cz = r1x * r2y - r1y * r2x
            l1, l2 = np.hypot(r1x, r1y), np.hypot(r2x, r2y)
            d = r0x * (r1x / l1 - r2x / l2) + r0y * (r1y / l1 - r2y / l2)
            return d / (fp * cz) - leg(px, py, a) + leg(px, py, b)
        rows = []
        sa = np.sin(al)
        for i in range(n):
            px, py = ctrl(i)
            rows.append([w(px, py, edge(k), edge(k + 1)) for k in range(n)] + [-sa])
        g = self.solve(rows)
        dy = f(2) / f(n)
        tot = f(0)
        for v in g:
            tot = tot + v
        cl = f(2) * tot * dy / area
        di = f(0)
        tw = self.pi + self.pi
        for i in range(n):
            yi = ctrl(i)[1]
            wi = f(0)
            for k in range(n):
                wi = wi + g[k] * (one / (yi - edge(k + 1)[1]) - one / (yi - edge(k)[1])) / tw
            di = di + g[i] * wi * dy
        return [self.fin(cl), self.fin(-di / area)]
