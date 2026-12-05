"""Route O and route S of the fixtures: mpmath at DPS digits.

Route O evaluates the stated formula of each function in mpmath (the discrete equations of a
panel, lifting-line or vortex-lattice method are assembled from the stated closed forms and
solved by mpmath LU). Route S is a second, independent calculation: an integral by
`mpmath.quad` in place of a closed form, the complex-variable form of a panel influence, a
Chebyshev recurrence in place of a sine, a QR solve in place of LU, the complex potential of a
circle in place of its surface speed. The generator stops when the two routes differ by more
than the stated agreement. No route calls the code of the crate.
"""

from __future__ import annotations

import itertools

import mpmath as mp

DPS = 60
mp.mp.dps = DPS

A0, A1, A2, A3 = mp.mpf("0.2969"), mp.mpf("-0.1260"), mp.mpf("-0.3516"), mp.mpf("0.2843")
A4 = {"open": mp.mpf("-0.1015"), "closed": mp.mpf("-0.1036")}


def mpf(v: float) -> mp.mpf:
    """Return the exact value of a float as an mpmath number."""
    return mp.mpf(v)


def bisect(f: object, lo: mp.mpf, hi: mp.mpf, steps: int = 400) -> mp.mpf:
    """Return the root of f in [lo, hi] (f(lo) < 0 < f(hi)) by mpmath bisection."""
    flo, fhi = f(lo), f(hi)
    if not (flo < 0 < fhi):
        msg = f"no bracket: f({lo}) = {flo}, f({hi}) = {fhi}"
        raise ValueError(msg)
    for _ in range(steps):
        m = (lo + hi) / 2
        fm = f(m)
        if fm < 0:
            lo = m
        elif fm > 0:
            hi = m
        else:
            return m
    return (lo + hi) / 2


# ---- NACA 4-digit (seed) -------------------------------------------------------------------


def thickness(t: mp.mpf, x: mp.mpf, te: str) -> mp.mpf:
    """Route O: the NACA 4-digit half thickness."""
    return 5 * t * (A0 * mp.sqrt(x) + A1 * x + A2 * x**2 + A3 * x**3 + A4[te] * x**4)


def thickness_s(t: mp.mpf, x: mp.mpf, te: str) -> mp.mpf:
    """Route S: the integral of the slope in s = sqrt(x) from 0 to sqrt(x)."""
    a4 = A4[te]

    def dyds(s: mp.mpf) -> mp.mpf:
        return 5 * t * (A0 + 2 * s * (A1 + 2 * A2 * s**2 + 3 * A3 * s**4 + 4 * a4 * s**6))
    return mp.quad(dyds, [0, mp.sqrt(x)])


def camber(m: mp.mpf, p: mp.mpf, x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
    """Route O: the NACA 4-digit mean line and its slope."""
    if m == 0:
        return mp.mpf(0), mp.mpf(0)
    if x < p:
        return m / p**2 * (2 * p * x - x**2), 2 * m / p**2 * (p - x)
    return m / (1 - p) ** 2 * ((1 - 2 * p) + 2 * p * x - x**2), 2 * m / (1 - p) ** 2 * (p - x)


def camber_slope(m: mp.mpf, p: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return the slope of the NACA 4-digit mean line."""
    return camber(m, p, x)[1]


def camber_s(m: mp.mpf, p: mp.mpf, x: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
    """Route S: the mean line as the integral of its slope (split at p), the slope by diff."""
    if m == 0:
        return mp.mpf(0), mp.mpf(0)
    pts = [0, p, x] if x > p else [0, x]
    y = mp.quad(lambda u: camber_slope(m, p, u), pts)
    if x < p:
        s = mp.diff(lambda u: m / p**2 * (2 * p * u - u**2), x)
    else:
        s = mp.diff(lambda u: m / (1 - p) ** 2 * ((1 - 2 * p) + 2 * p * u - u**2), x)
    return y, s


def surface(mean_line: tuple, t: mp.mpf, x: mp.mpf, te: str,
            yc_s: object = None) -> list[mp.mpf]:
    """Route O (algebraic) of the surface points [xu, yu, xl, yl]."""
    m, p = mean_line
    yt = thickness(t, x, te)
    yc, s = camber(m, p, x) if yc_s is None else yc_s
    h = mp.sqrt(1 + s * s)
    return [x - yt * s / h, yc + yt / h, x + yt * s / h, yc - yt / h]


def surface_s(mean_line: tuple, t: mp.mpf, x: mp.mpf, te: str,
              yc_s: object = None) -> list[mp.mpf]:
    """Route S of the surface points: the angle theta = atan(slope) with sin and cos."""
    m, p = mean_line
    yt = thickness_s(t, x, te)
    yc, s = camber_s(m, p, x) if yc_s is None else yc_s
    th = mp.atan(s)
    return [x - yt * mp.sin(th), yc + yt * mp.cos(th), x + yt * mp.sin(th), yc - yt * mp.cos(th)]


def thickness_max(t: mp.mpf, te: str) -> list[mp.mpf]:
    """Route O: the root of the slope of the thickness by mpmath bisection, and the value."""
    a4 = A4[te]

    def g(x: mp.mpf) -> mp.mpf:
        return -(A0 / 2 + mp.sqrt(x) * (A1 + x * (2 * A2 + x * (3 * A3 + x * 4 * a4))))
    xm = bisect(g, mp.mpf("0.1"), mp.mpf("0.5"))
    return [xm, thickness(t, xm, te)]


def thickness_max_s(t: mp.mpf, te: str) -> list[mp.mpf]:
    """Route S: mpmath.findroot of mpmath.diff of the thickness, and the largest value."""
    xm = mp.findroot(lambda x: mp.diff(lambda u: thickness(t, u, te), x), mp.mpf("0.3"))
    return [xm, thickness_s(t, xm, te)]


# ---- dense solve (seed) --------------------------------------------------------------------


def solve(a: list[list[mp.mpf]]) -> list[mp.mpf]:
    """Route O: mpmath LU solve (mpmath.lu_solve) of the augmented matrix."""
    n = len(a)
    m = mp.matrix([row[:n] for row in a])
    b = mp.matrix([row[n] for row in a])
    x = mp.lu_solve(m, b)
    return [x[i] for i in range(n)]


def solve_s(a: list[list[mp.mpf]]) -> list[mp.mpf]:
    """Route S: Gauss-Jordan elimination with full pivoting (not the LU of route O)."""
    n = len(a)
    a = [list(r) for r in a]
    col = list(range(n))
    for k in range(n):
        r, c = max(((i, j) for i in range(k, n) for j in range(k, n)),
                   key=lambda ij: abs(a[ij[0]][ij[1]]))
        if a[r][c] == 0:
            msg = "singular"
            raise ValueError(msg)
        a[k], a[r] = a[r], a[k]
        for row in a:
            row[k], row[c] = row[c], row[k]
        col[k], col[c] = col[c], col[k]
        piv = a[k][k]
        a[k] = [v / piv for v in a[k]]
        for i in range(n):
            if i != k and a[i][k] != 0:
                fr = a[i][k]
                a[i] = [v - fr * u for v, u in zip(a[i], a[k], strict=True)]
    out = [mp.mpf(0)] * n
    for k in range(n):
        out[col[k]] = a[k][n]
    return out


# ---- thin-airfoil theory of the NACA 4-digit mean line -------------------------------------


def thin_integrals(m: mp.mpf, p: mp.mpf, n: int) -> mp.mpf:
    """Route O: I_n = int_0^pi slope(theta) cos(n theta) dtheta in closed form."""
    if m == 0:
        return mp.mpf(0)
    c1, c2 = 2 * m / p**2, 2 * m / (1 - p) ** 2
    q = p - mp.mpf(1) / 2
    tp = mp.acos(1 - 2 * p)
    sk = [mp.sin(k * tp) for k in range(n + 2)]
    if n == 0:
        ja = q * tp + sk[1] / 2
        jb = q * (mp.pi - tp) - sk[1] / 2
    elif n == 1:
        ja = q * sk[1] + (tp / 2 + sk[2] / 4) / 2
        jb = mp.pi / 4 - ja
    else:
        ja = q * sk[n] / n + (sk[n - 1] / (n - 1) + sk[n + 1] / (n + 1)) / 4
        jb = -ja
    return c1 * ja + c2 * jb


def thin_integrals_s(m: mp.mpf, p: mp.mpf, n: int) -> mp.mpf:
    """Route S: I_n by mpmath.quad of the slope in x = (1 - cos theta) / 2, split at p."""
    if m == 0:
        return mp.mpf(0)
    tp = mp.acos(1 - 2 * p)
    return mp.quad(lambda th: camber_slope(m, p, (1 - mp.cos(th)) / 2) * mp.cos(n * th),
                   [0, tp, mp.pi])


def thin(m: mp.mpf, p: mp.mpf, alpha: mp.mpf, ints: object = thin_integrals) -> list[mp.mpf]:
    """Return [alpha_l0, cl, cm_le, cm_c4] from the integrals I_0, I_1, I_2."""
    i0, i1, i2 = (ints(m, p, k) for k in range(3))
    al0 = (i0 - i1) / mp.pi
    a0 = alpha - i0 / mp.pi
    a1, a2 = 2 * i1 / mp.pi, 2 * i2 / mp.pi
    cl = 2 * mp.pi * (alpha - al0)
    return [al0, cl, -(mp.pi / 2) * (a0 + a1 - a2 / 2), mp.pi / 4 * (a2 - a1)]


# ---- NACA 5-digit standard mean line -------------------------------------------------------


def naca5_m(p: mp.mpf) -> mp.mpf:
    """Route O: m of p = m (1 - sqrt(m / 3)) by mpmath bisection on [p, 4/3]."""
    return bisect(lambda mm: mm * (1 - mp.sqrt(mm / 3)) - p, p, mp.mpf(4) / 3)


def naca5_m_s(p: mp.mpf) -> mp.mpf:
    """Route S: the root of the zero-slope condition 3 p^2 - 6 m p + m^2 (3 - m) = 0."""
    return mp.findroot(lambda mm: 3 * p**2 - 6 * mm * p + mm**2 * (3 - mm), p * mp.mpf("1.3"))


def naca5_i1(m: mp.mpf) -> mp.mpf:
    """Route O: int_0^pi slope cos(theta) dtheta of the mean line with k1 = 1, closed form."""
    tm = mp.acos(1 - 2 * m)
    s1 = mp.sin(tm)
    s2 = tm / 2 + mp.sin(2 * tm) / 4
    s3 = s1 - s1**3 / 3
    return ((mp.mpf(3) / 4 - 3 * m + m**2 * (3 - m)) * s1 + (3 * m - mp.mpf(3) / 2) * s2
            + mp.mpf(3) / 4 * s3) / 6 + m**3 * s1 / 6


def naca5_slope1(m: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return the slope of the 5-digit mean line with k1 = 1."""
    if x < m:
        return (3 * x**2 - 6 * m * x + m**2 * (3 - m)) / 6
    return -(m**3) / 6


def naca5_i1_s(m: mp.mpf) -> mp.mpf:
    """Route S: the same integral by mpmath.quad."""
    tm = mp.acos(1 - 2 * m)
    return mp.quad(lambda th: naca5_slope1(m, (1 - mp.cos(th)) / 2) * mp.cos(th), [0, tm, mp.pi])


def naca5_constants(cl: mp.mpf, p: mp.mpf, *, s: bool = False) -> list[mp.mpf]:
    """Return [m, k1]; k1 = cl / (2 I_1) gives the design lift coefficient cl."""
    m = naca5_m_s(p) if s else naca5_m(p)
    i1 = naca5_i1_s(m) if s else naca5_i1(m)
    return [m, cl / (2 * i1)]


def naca5_camber(cl: mp.mpf, p: mp.mpf, x: mp.mpf, *, s: bool = False) -> list[mp.mpf]:
    """Return [yc, slope] of the 5-digit mean line (route S: quad of the slope from 0)."""
    m, k1 = naca5_constants(cl, p, s=s)
    if s:
        pts = [0, m, x] if x > m else [0, x]
        y = mp.quad(lambda u: k1 * naca5_slope1(m, u), pts)
        return [y, k1 * naca5_slope1(m, x)]
    if x < m:
        return [k1 / 6 * (x**3 - 3 * m * x**2 + m**2 * (3 - m) * x),
                k1 / 6 * (3 * x**2 - 6 * m * x + m**2 * (3 - m))]
    return [k1 * m**3 / 6 * (1 - x), -k1 * m**3 / 6]


# ---- Joukowski airfoil ---------------------------------------------------------------------


def jk_geom(mux: mp.mpf, muy: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
    """Return R and beta of the circle through zeta = 1 with centre (-mux, muy)."""
    return mp.sqrt((1 + mux) ** 2 + muy**2), mp.atan2(muy, 1 + mux)


def jk_zeta(mux: mp.mpf, muy: mp.mpf, th: mp.mpf) -> mp.mpc:
    """Return the point of the circle at the angle th."""
    r, _ = jk_geom(mux, muy)
    return mp.mpc(-mux + r * mp.cos(th), muy + r * mp.sin(th))


def jk_point(mux: mp.mpf, muy: mp.mpf, th: mp.mpf) -> list[mp.mpf]:
    """Route O: z = zeta + 1 / zeta."""
    z = jk_zeta(mux, muy, th)
    z = z + 1 / z
    return [z.real, z.imag]


def jk_point_s(mux: mp.mpf, muy: mp.mpf, th: mp.mpf) -> list[mp.mpf]:
    """Route S: z = (zeta^2 + 1) / zeta in real arithmetic."""
    z = jk_zeta(mux, muy, th)
    xi, eta = z.real, z.imag
    d = xi * xi + eta * eta
    return [(xi * (xi * xi + eta * eta + 1)) / d, (eta * (xi * xi + eta * eta - 1)) / d]


def jk_x(mux: mp.mpf, muy: mp.mpf, th: mp.mpf) -> mp.mpf:
    """Return x of the surface point."""
    return jk_point(mux, muy, th)[0]


def jk_lift(mux: mp.mpf, muy: mp.mpf, alpha: mp.mpf) -> list[mp.mpf]:
    """Route O: [cl, chord, gamma]; leading edge by bisection of dx/dtheta on [pi/2, 3 pi/2]."""
    r, beta = jk_geom(mux, muy)
    gamma = 4 * mp.pi * r * mp.sin(alpha + beta)

    def dx(th: mp.mpf) -> mp.mpf:
        xi, eta = -mux + r * mp.cos(th), muy + r * mp.sin(th)
        dxi, deta = -r * mp.sin(th), r * mp.cos(th)
        rho = xi * xi + eta * eta
        drho = 2 * (xi * dxi + eta * deta)
        return dxi + (dxi * rho - xi * drho) / rho**2
    th = bisect(dx, mp.pi / 2, 3 * mp.pi / 2)
    chord = 2 - jk_x(mux, muy, th)
    return [2 * gamma / chord, chord, gamma]


def jk_cp(mux: mp.mpf, muy: mp.mpf, alpha: mp.mpf, th: mp.mpf) -> mp.mpf:
    """Route O: Cp = 1 - (q / |1 - 1/zeta^2|)^2, q = 2 (sin(th - alpha) + sin(alpha + beta))."""
    _, beta = jk_geom(mux, muy)
    z = jk_zeta(mux, muy, th)
    q = 2 * (mp.sin(th - alpha) + mp.sin(alpha + beta))
    d = abs(z * z - 1) / abs(z) ** 2
    return 1 - (q / d) ** 2


def jk_cp_s(mux: mp.mpf, muy: mp.mpf, alpha: mp.mpf, th: mp.mpf) -> mp.mpf:
    """Route S: the complex velocity dF/dzeta of the circle flow divided by dz/dzeta."""
    r, beta = jk_geom(mux, muy)
    z0 = mp.mpc(-mux, muy)
    gamma = 4 * mp.pi * r * mp.sin(alpha + beta)
    z = jk_zeta(mux, muy, th)
    zp = z - z0
    w = mp.expj(-alpha) - r**2 * mp.expj(alpha) / zp**2 + 1j * gamma / (2 * mp.pi * zp)
    return 1 - abs(w / (1 - 1 / z**2)) ** 2


def jk_lift_s(mux: mp.mpf, muy: mp.mpf, alpha: mp.mpf) -> list[mp.mpf]:
    """Route S: lift by mpmath.quad of the pressure around the surface; findroot leading edge."""
    r, beta = jk_geom(mux, muy)
    th_le = mp.findroot(lambda th: mp.diff(lambda u: jk_x(mux, muy, u), th), mp.pi - beta)
    chord = 2 - jk_x(mux, muy, th_le)

    def dz(th: mp.mpf) -> mp.mpc:
        z = jk_zeta(mux, muy, th)
        return (1 - 1 / z**2) * 1j * r * mp.expj(th)

    def fy(th: mp.mpf) -> mp.mpf:
        d = dz(th)
        cp = jk_cp_s(mux, muy, alpha, th)
        fx, fyv = -cp * d.imag, cp * d.real
        return -mp.sin(alpha) * fx + mp.cos(alpha) * fyv
    lift = mp.quad(fy, [-beta, -beta + mp.pi / 2, -beta + mp.pi, -beta + 3 * mp.pi / 2,
                        -beta + 2 * mp.pi])
    return [lift / chord, chord, lift / 2]


# ---- Hess-Smith panel method ---------------------------------------------------------------


def hs_panels(nodes: list[list[mp.mpf]]) -> list[tuple]:
    """Return (start, end, length, tangent, normal, midpoint) of each panel."""
    out = []
    for (x1, y1), (x2, y2) in itertools.pairwise(nodes):
        dx, dy = x2 - x1, y2 - y1
        ln = mp.sqrt(dx * dx + dy * dy)
        t = (dx / ln, dy / ln)
        out.append(((x1, y1), (x2, y2), ln, t, (-t[1], t[0]), ((x1 + x2) / 2, (y1 + y2) / 2)))
    return out


def hs_local(pi: tuple, pj: tuple, *, same: bool) -> tuple[mp.mpf, mp.mpf]:
    """Route O: (ln(r1 / r2), beta) of panel j seen from the midpoint of panel i."""
    if same:
        return mp.mpf(0), mp.pi
    mx, my = pi[5]
    (ax, ay), (bx, by) = pj[0], pj[1]
    r1x, r1y, r2x, r2y = mx - ax, my - ay, mx - bx, my - by
    lr = mp.log(mp.sqrt(r1x**2 + r1y**2) / mp.sqrt(r2x**2 + r2y**2))
    return lr, mp.atan2(r1x * r2y - r1y * r2x, r1x * r2x + r1y * r2y)


def hs_local_s(pi: tuple, pj: tuple, *, same: bool) -> tuple[mp.mpf, mp.mpf]:
    """Route S: the same pair from the complex logarithm of (z - z_j) / (z - z_j+1)."""
    if same:
        return mp.mpf(0), mp.pi
    z = mp.mpc(*pi[5])
    w = mp.log((z - mp.mpc(*pj[0])) / (z - mp.mpc(*pj[1])))
    return w.real, -w.imag


def hs_velocity(pi: tuple, pj: tuple, local: object, *, same: bool) -> tuple:
    """Return the global velocities of a unit source and a unit vortex panel j at i."""
    lr, beta = local(pi, pj, same=same)
    tw = 2 * mp.pi
    us, vs = lr / tw, beta / tw
    uv, vv = beta / tw, -lr / tw
    (tx, ty), (nx, ny) = pj[3], pj[4]
    return ((us * tx + vs * nx, us * ty + vs * ny), (uv * tx + vv * nx, uv * ty + vv * ny))


def hess_smith(nodes: list[list[mp.mpf]], alpha: mp.mpf, *, s: bool = False) -> list[mp.mpf]:
    """Return [cl_circulation, cl_pressure, cm_origin, cp_0, ..., cp_n-1]."""
    local = hs_local_s if s else hs_local
    pan = hs_panels(nodes)
    n = len(pan)
    u = (mp.cos(alpha), mp.sin(alpha))
    vel = [[hs_velocity(pi, pj, local, same=i == j) for j, pj in enumerate(pan)]
           for i, pi in enumerate(pan)]

    def dot(a: tuple, b: tuple) -> mp.mpf:
        return a[0] * b[0] + a[1] * b[1]
    rows = []
    for i, pi in enumerate(pan):
        row = [dot(vel[i][j][0], pi[4]) for j in range(n)]
        row.append(sum(dot(vel[i][j][1], pi[4]) for j in range(n)))
        row.append(-dot(u, pi[4]))
        rows.append(row)
    kut = [dot(vel[0][j][0], pan[0][3]) + dot(vel[n - 1][j][0], pan[n - 1][3]) for j in range(n)]
    kut.append(sum(dot(vel[0][j][1], pan[0][3]) + dot(vel[n - 1][j][1], pan[n - 1][3])
                   for j in range(n)))
    kut.append(-(dot(u, pan[0][3]) + dot(u, pan[n - 1][3])))
    rows.append(kut)
    sol = solve_s(rows) if s else solve(rows)
    q, g = sol[:n], sol[n]
    cps = []
    for i, pi in enumerate(pan):
        vt = dot(u, pi[3]) + sum(q[j] * dot(vel[i][j][0], pi[3]) + g * dot(vel[i][j][1], pi[3])
                                 for j in range(n))
        cps.append(1 - vt * vt)
    x0, y0 = nodes[0]
    chord = max(mp.sqrt((x - x0) ** 2 + (y - y0) ** 2) for x, y in nodes)
    total = sum(pj[2] for pj in pan)
    fx = sum(-cp * pj[4][0] * pj[2] for cp, pj in zip(cps, pan, strict=True))
    fy = sum(-cp * pj[4][1] * pj[2] for cp, pj in zip(cps, pan, strict=True))
    mz = sum(pj[5][0] * (-cp * pj[4][1] * pj[2]) - pj[5][1] * (-cp * pj[4][0] * pj[2])
             for cp, pj in zip(cps, pan, strict=True))
    cl_p = (-u[1] * fx + u[0] * fy) / chord
    return [2 * g * total / chord, cl_p, -mz / chord**2, *cps]


# ---- naca4 panel nodes ---------------------------------------------------------------------


def nodes4(section: tuple, te: str, n: int, *, s: bool = False) -> list:
    """Return the n + 1 cosine-spaced nodes: lower surface from the trailing edge, then upper."""
    m, p, t = section
    half = n // 2
    out = []
    for i in range(n + 1):
        k = half - i if i <= half else i - half
        x = mp.sin(mp.pi * k / n) ** 2 if not s else (1 - mp.cos(2 * mp.pi * k / n)) / 2
        sf = surface_s((m, p), t, x, te) if s else surface((m, p), t, x, te)
        out.append([sf[2], sf[3]] if i <= half else [sf[0], sf[1]])
    return out


# ---- lifting line --------------------------------------------------------------------------


def lifting_line(wing: list[mp.mpf], n: int, *, s: bool = False) -> list[mp.mpf]:
    """Return [cl, cdi, e] of the symmetric monoplane equation, n odd terms, n stations."""
    ar, taper, a_root, wash, a0 = wing
    cr_b = 2 / (ar * (1 + taper))
    rows = []
    for j in range(1, n + 1):
        th = mp.pi * j / (2 * n)
        c = mp.cos(th)
        sn = mp.sin(th)
        mu = a0 / 4 * cr_b * (1 - (1 - taper) * c)
        al = a_root - wash * c
        if s:
            sk = [mp.mpf(0), sn]
            for k in range(2, 2 * n):
                sk.append(2 * c * sk[k - 1] - sk[k - 2])
            row = [sk[2 * k - 1] * (sn + (2 * k - 1) * mu) for k in range(1, n + 1)]
        else:
            row = [mp.sin((2 * k - 1) * th) * (sn + (2 * k - 1) * mu) for k in range(1, n + 1)]
        row.append(mu * al * sn)
        rows.append(row)
    a = solve_s(rows) if s else solve(rows)
    tot = sum((2 * k + 1) * a[k] ** 2 for k in range(n))
    return [mp.pi * ar * a[0], mp.pi * ar * tot, a[0] ** 2 / tot]


def elliptic(ar: mp.mpf, a0: mp.mpf, alpha: mp.mpf) -> list[mp.mpf]:
    """Route O: cl = a0 alpha / (1 + a0 / (pi AR)), cdi = cl^2 / (pi AR)."""
    cl = a0 * alpha / (1 + a0 / (mp.pi * ar))
    return [cl, cl**2 / (mp.pi * ar)]


def elliptic_s(ar: mp.mpf, a0: mp.mpf, alpha: mp.mpf) -> list[mp.mpf]:
    """Route S: the monoplane equation of an elliptic chord at three stations."""
    c0_b = 4 / (mp.pi * ar)
    rows = []
    for j in range(1, 4):
        th = mp.pi * j / 6
        mu = a0 / 4 * c0_b * mp.sin(th)
        rows.append([mp.sin((2 * k - 1) * th) * (mp.sin(th) + (2 * k - 1) * mu)
                     for k in range(1, 4)] + [mu * alpha * mp.sin(th)])
    a = solve_s(rows)
    cl = mp.pi * ar * a[0]
    return [cl, mp.pi * ar * sum((2 * k + 1) * a[k] ** 2 for k in range(3))]


# ---- vortex lattice ------------------------------------------------------------------------


def vlm_geom(ar: mp.mpf, taper: mp.mpf, sweep: mp.mpf, n: int) -> tuple:
    """Return the strip edges (x of the quarter chord, y), control points and S (span 2)."""
    area = 4 / ar
    cr = 2 * area / (2 * (1 + taper))
    tl = mp.tan(sweep)

    def chord(y: mp.mpf) -> mp.mpf:
        return cr * (1 - (1 - taper) * abs(y))
    edges = []
    for k in range(n + 1):
        y = -1 + mp.mpf(2) * k / n
        edges.append((abs(y) * tl + chord(y) / 4, y))
    cps = []
    for k in range(n):
        y = -1 + (2 * mp.mpf(k) + 1) / n
        cps.append((abs(y) * tl + 3 * chord(y) / 4, y))
    return edges, cps, area


def vlm_w(px: mp.mpf, py: mp.mpf, a: tuple, b: tuple, *, s: bool) -> mp.mpf:
    """Return the z velocity at (px, py, 0) of a unit horseshoe.

    The legs run from +inf to a, a to b, b to +inf. Route O: the vector form of each segment;
    route S: the bound segment by mpmath.quad of the Biot-Savart integrand.
    """
    def leg(ax: mp.mpf, ay: mp.mpf) -> mp.mpf:
        r1x, r1y = px - ax, py - ay
        return (r1x / mp.sqrt(r1x**2 + r1y**2) + 1) / (4 * mp.pi * r1y)
    if s:
        def f(tau: mp.mpf) -> mp.mpf:
            sx, sy = a[0] + tau * (b[0] - a[0]), a[1] + tau * (b[1] - a[1])
            rx, ry = px - sx, py - sy
            return ((b[0] - a[0]) * ry - (b[1] - a[1]) * rx) / (rx * rx + ry * ry) ** 1.5
        bound = mp.quad(f, [0, 1]) / (4 * mp.pi)
    else:
        r0 = (b[0] - a[0], b[1] - a[1])
        r1 = (px - a[0], py - a[1])
        r2 = (px - b[0], py - b[1])
        cz = r1[0] * r2[1] - r1[1] * r2[0]
        l1, l2 = mp.sqrt(r1[0] ** 2 + r1[1] ** 2), mp.sqrt(r2[0] ** 2 + r2[1] ** 2)
        dotv = r0[0] * (r1[0] / l1 - r2[0] / l2) + r0[1] * (r1[1] / l1 - r2[1] / l2)
        bound = cz / (cz * cz) * dotv / (4 * mp.pi)
    return -leg(*a) + bound + leg(*b)


def vlm(wing: list[mp.mpf], alpha: mp.mpf, n: int, *, s: bool = False) -> list[mp.mpf]:
    """Return [cl, cdi] of the horseshoe lattice (one chordwise row, n strips, span 2)."""
    ar, taper, sweep = wing
    edges, cps, area = vlm_geom(ar, taper, sweep, n)
    rows = []
    for px, py in cps:
        row = [vlm_w(px, py, edges[k], edges[k + 1], s=s) for k in range(n)]
        row.append(-mp.sin(alpha))
        rows.append(row)
    g = solve_s(rows) if s else solve(rows)
    dy = mp.mpf(2) / n
    cl = 2 * sum(g) * dy / area
    di = mp.mpf(0)
    for i in range(n):
        yi = cps[i][1]
        w = sum(g[k] / (2 * mp.pi) * (1 / (yi - edges[k + 1][1]) - 1 / (yi - edges[k][1]))
                for k in range(n))
        di += g[i] * w * dy
    return [cl, -di / area]
