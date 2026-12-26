# Methods: naca6

Symbols: a fraction of the chord with uniform loading, in [0, 1), design_cl in (0, 2], x in (0, 1]; oma = 1 - a, ax = a - x, omx = 1 - x.

## naca6_mean_line_g_h

Calculates `[g, h]`: g = -(a^2 (ln(a)/2 - 1/4) + 1/4) / (1 - a) (ln a taken as 0 for a = 0) and
h = (0.5 (1 - a)^2 ln(1 - a) - 0.25 (1 - a)^2) / (1 - a) + g. No iteration. Range: 0 <= a < 1. Source: the 6-series equation with g and h of
NASA TM 4741 (p. 8), read directly.

## naca6_mean_line

Calculates `[yc, slope]` with scale = design_cl / (2 pi (a + 1)):
yc = scale ((0.5 ax^2 ln|ax| - 0.5 omx^2 ln(omx) + 0.25 omx^2 - 0.25 ax^2) / oma - x ln x + g - h x),
slope = scale ((omx ln(omx) - ax ln|ax|) / oma - ln x - 1 - h). The terms t ln t and t^2 ln|t| are set to 0 at t = 0 (their limit), so the
code does not meet ln 0. Range: 0 <= a < 1, 0 < design_cl <= 2, 0 < x <= 1. Source: the 6-series equation of NASA TM 4741 (p. 8), read directly.

## naca6_thickness

**Derivation.** The section is the conformal map of a circle: psi(phi) = r sum A_n cos(n phi), eps(phi) = r sum A_n sin(n phi),
X = 2 cosh(psi) cos(phi - eps), Y = 2 sinh(psi) sin(phi - eps), chord c = X(0) - X(pi), x = (X(0) - X(phi)) / c, y = Y / c.
The list A_n (n = 0..31) of each family is fitted to the printed coordinates (tools/oracle/fit_naca6.py). The number r is found so that 2 max(y) = t.
The slope is (dY/dphi) / -(dX/dphi). Range: t from 0.06 to 0.21, 0 <= x <= 1. The map is described in NASA TM 4741.

## naca6_thickness_max

**Derivation.** The x of the largest y of the map of naca6_thickness, found from dY/dphi = 0. It does not depend on t to the accuracy of the fit.

## naca6_leading_edge_radius

**Derivation.** The radius of curvature of the map of naca6_thickness at phi = 0, as a fraction of the chord, for the r that gives the thickness t.

## naca6_surface

**Derivation.** The thickness of naca6_thickness is put at a right angle to the mean line of naca6_mean_line, as naca4_surface does:
xu = x - yt sin(theta), yu = yc + yt cos(theta), xl = x + yt sin(theta), yl = yc - yt cos(theta), with theta = atan(slope).
