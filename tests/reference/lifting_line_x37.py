"""Write lifting_line_x37.tsv to stdout (mpmath, 40 digits; shares no code with the crate).

Each row is the case name, the inputs, then the reference results. Run with `python3 -I`.
"""

import sys

import mpmath as mp

mp.mp.dps = 40
# The section curve of the "nonlinear" rows; the test file holds the same one.
CURVE = [["-0.5", "0.15", "0.25", "0.9"], ["-3", "0.9", "1.2", "1.2"]]
# asymmetric: ar, taper, root, washout, a0, aileron, eta_inner, eta_outer, roll_rate, n
# nonlinear: ar, taper, root, washout, n; sweep: ar, half-chord sweep, a0
ROWS = """asymmetric 8 0.5 0.08 0.02 6.2 0.1 0.55 0.95 0 19
asymmetric 6 1 0.05 0 5.7 0 0 1 0.05 12
asymmetric 10 0.3 -0.02 -0.01 6.0 -0.07 0.4 1 -0.03 30
nonlinear 8 0.5 0.22 0.02 15
nonlinear 6 1 0.35 0 11
sweep 6 0.5 6.283185307179586
sweep 2 -0.9 5.9
sweep 12 0 6.0"""

sys.stdout.write(f"# mpmath {mp.__version__}, 40 digits, lifting_line_x37.py\n")
for name, *cells in (line.split() for line in ROWS.splitlines()):
    v = [mp.mpf(cell) for cell in cells]
    if name == "sweep":
        out = [mp.pi * v[0] / (1 + mp.sqrt(1 + (mp.pi * v[0] / (v[2] * mp.cos(v[1]))) ** 2))]
    else:
        ar, taper, root, washout, n = *v[:4], int(cells[-1])
        a0, delta, inner, outer, rate = v[4:9] if name == "asymmetric" else (0, 0, 0, 1, 0)
        knots, values = ([mp.mpf(c) for c in part] for part in CURVE)
        if name == "asymmetric":
            knots, values = [-10, 10], [-10 * a0, 10 * a0]
        theta = [mp.pi * j / (n + 1) for j in range(1, n + 1)]
        eta = [-mp.cos(t) for t in theta]
        alphas = [
            root - washout * abs(e) + rate * e
            - (mp.sign(e) * delta if 2 * j + 1 != n and inner <= abs(e) <= outer else 0)
            for j, e in enumerate(eta)
        ]
        segment, new, a = [], [0] * n, []
        while segment != new:
            segment, matrix, rhs = new, mp.matrix(n, n), mp.matrix(n, 1)
            for j, (t, s) in enumerate(zip(theta, segment, strict=True)):
                mu = (1 - (1 - taper) * abs(eta[j])) / (2 * ar * (1 + taper))
                slope = (values[s + 1] - values[s]) / (knots[s + 1] - knots[s])
                for k in range(1, n + 1):
                    matrix[j, k - 1] = mp.sin(k * t) * (mp.sin(t) + k * mu * slope)
                rhs[j] = mu * mp.sin(t) * (values[s] + slope * (alphas[j] - knots[s]))
            a = list(mp.lu_solve(matrix, rhs))
            new = []
            for alpha, t in zip(alphas, theta, strict=True):
                at = alpha - sum(k * x * mp.sin(k * t) for k, x in enumerate(a, 1)) / mp.sin(t)
                new.append(max([0] + [i for i in range(len(knots) - 1) if knots[i] <= at]))
        cdi = mp.pi * ar * sum(k * x * x for k, x in enumerate(a, 1))
        out = [mp.pi * ar * a[0], cdi, mp.pi * ar * a[1] / 4][: 3 if name == "asymmetric" else 2]
    row = [str(mp.nstr(x, 20)) for x in [*v, *out]]
    sys.stdout.write("\t".join([name, *row]) + "\n")
