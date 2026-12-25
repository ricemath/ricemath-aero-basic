# Methods: naca5_reflexed

Symbols: designation one of 221, 231, 241, 251 (3 digits: the reflexed 5-digit mean lines), p, m, k1 from the table, r = k2/k1 the ratio, x over chord.
The table keeps (p, m, k1) as (0.10, 0.1300, 51.99), (0.15, 0.2170, 15.793), (0.20, 0.318, 6.520), (0.25, 0.4410, 3.191). The table is for the design lift 0.3.

## naca5_reflex_constants

Returns `[m, k1, r]` with r = (3 (m - p)^2 - m^3) / (1 - m)^3, computed from the table row. Any other designation gives `InvalidInput` naming "designation".
Source: the reflexed mean line equations, the ratio k2/k1 and Table I of NACA Report 537 (p. 522) and the table of NASA TM 4741 (p. 8), both read directly.

## naca5_reflex_camber

Calculates `[yc, slope]` for a design lift: the table k1 is scaled by design_cl / 0.3, and with a = x - m, c = r (1 - m)^3 + m^3:
for x < m, yc = k1/6 (a^3 - c x + m^3) and slope = k1/6 (3 a^2 - c); for x >= m the cubic and the square are multiplied by r:
yc = k1/6 (r a^3 - c x + m^3), slope = k1/6 (3 r a^2 - c). Range: 0 < design_cl <= 2, 0 <= x <= 1. Errors: `InvalidInput` ("designation", "design_cl", "x").

## naca5_reflex_surface

**Derivation.** The section is the mean line of naca5_reflex_camber with the thickness of naca4_thickness laid off along the normal, as in naca4_surface:
(x -/+ yt s / h, yc +/- yt / h) with h = hypot(1, s). Returns `[xu, yu, xl, yl]`. Range: those of its parts.
