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
