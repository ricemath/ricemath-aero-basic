# Methods: naca4

Symbols: t maximum thickness over chord, m maximum camber over chord, p its position over chord, x position over chord
(0 to 1), yt half thickness, yc mean line height, s = dyc/dx its slope. te is `Open` (a4 = -0.1015) or `Closed` (a4 = -0.1036).

## naca4_thickness

Calculates yt = 5 t (0.2969 sqrt(x) - 0.1260 x - 0.3516 x^2 + 0.2843 x^3 + a4 x^4), evaluated in Horner form in `f64`.
No branch, no iteration. Range: 0 < t <= 1, 0 <= x <= 1. Errors: `InvalidInput` naming "t" or "x". The coefficients are the fitted
coefficients of the section family; no source text was read, so the register keeps this function as a gap.

## naca4_camber

Calculates `[yc, s]`. If m = 0 both are 0. For x < p: yc = m / p^2 (2 p x - x^2), s = 2 m / p^2 (p - x). For x >= p:
yc = m / (1 - p)^2 ((1 - 2 p) + 2 p x - x^2), written in the code as c (1 - x)(q + (x - p)) with q = 1 - p, and s = 2 m / (1 - p)^2 (p - x).
Range: 0 <= m <= 0.5, 0 <= p < 1, p > 0 when m > 0, 0 <= x <= 1. Errors: `InvalidInput` naming "m", "p" or "x"; `NotFinite`.

## naca4_surface

**Derivation.** The section is the mean line with the thickness laid off along the normal of the mean line. With the mean line slope s and
the angle theta of the tangent, tan theta = s, sin theta = s / sqrt(1 + s^2) and cos theta = 1 / sqrt(1 + s^2). The upper point is
(x - yt sin theta, yc + yt cos theta) and the lower point (x + yt sin theta, yc - yt cos theta). The code takes yt from naca4_thickness and
`[yc, s]` from naca4_camber, then forms h = hypot(1, s) and returns `[xu, yu, xl, yl]`. Range: those of its two parts.

## naca4_thickness_max

**Derivation.** The largest thickness is where the slope of yt is zero. Differentiating the polynomial of naca4_thickness gives
dyt/dx = 5 t (0.14845 / sqrt(x) - 0.1260 - 0.7032 x + 0.8529 x^2 + 4 a4 x^3). Multiplying by -sqrt(x) / (5 t) gives the function
g(x) = -(0.14845 + sqrt(x)(-0.1260 + x(-0.7032 + x(0.8529 + x d4)))) with d4 = 4 a4 (-0.406 open, -0.4144 closed). The code finds the root of g in
[0.1, 0.5] with the shared bisection (`NotConverged` if it fails) and returns `[x, yt(x)]`. Range: 0 < t <= 1.
