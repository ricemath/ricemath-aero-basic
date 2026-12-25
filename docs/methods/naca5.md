# Methods: naca5

Symbols: design_cl design lift coefficient in (0, 2], p position of the maximum camber of the 5-digit family, from 0.05 to 0.4, m and k1
constants of the mean line, x over chord.

## naca5_constants

Calculates `[m, k1]`. Steps: (1) m is the root of m (1 - sqrt(m / 3)) = p between p and 4/3, found with the shared bisection
(`NotConverged` if it fails). (2) I1 is the lift integral of the mean line, evaluated in closed form from m: with s1 = 2 sqrt(m (1 - m)),
cm = 1 - 2 m, tm = atan2(s1, cm), s2 = tm / 2 + s1 cm / 2, s3 = s1 - s1^3 / 3,
I1 = (((3/4 - 3 m) + m^2 (3 - m)) s1 + (3 m - 3/2) s2 + (3/4) s3) / 6 + m^3 s1 / 6. (3) k1 = design_cl / (2 I1).
Range: 0 < design_cl <= 2, 0.05 <= p <= 0.4. The equations are written in the module doc; no source text was read.

## naca5_camber

Calculates `[yc, slope]` with the constants of naca5_constants. For x < m: yc = k1/6 (x^3 - 3 m x^2 + m^2 (3 - m) x),
slope = k1/6 (3 x^2 - 6 m x + m^2 (3 - m)). For x >= m: yc = k1 m^3 / 6 (1 - x), slope = -k1 m^3 / 6. Range: as naca5_constants and 0 <= x <= 1.

## naca5_surface

**Derivation.** Same construction as naca4_surface: the thickness of naca4_thickness is laid off along the normal of the mean line of naca5_camber:
(x -/+ yt s / h, yc +/- yt / h) with h = hypot(1, s), returning `[xu, yu, xl, yl]`. The inputs are checked first (design_cl, p, then t and x
by naca4_thickness). Range: those of its parts.
