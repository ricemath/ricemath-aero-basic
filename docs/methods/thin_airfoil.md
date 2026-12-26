# Methods: thin_airfoil

Symbols: m maximum camber and p its position (fractions of the chord, as in `naca4_camber`), alpha angle of attack (rad),
theta the angle with x = (1 - cos theta) / 2 along the chord, s(theta) the slope of the NACA 4-digit mean line,
I_n = integral from 0 to pi of s(theta) cos(n theta) d theta, A_n the Fourier coefficients of the slope, theta_p the angle of
the point of maximum camber, cos theta_p = 1 - 2p. Range: m in [0, 0.5], p in [0, 1) and p > 0 when m > 0 (the check of
`naca4`), alpha finite. Errors: `InvalidInput` naming "m", "p", "alpha" or "n"; `NotFinite` for a result that is not finite.

## thin_naca4

Calculates [alpha_l0, cl, cm_le, cm_c4]: the zero-lift angle (rad), the lift coefficient, and the moment coefficients about
the leading edge and the quarter chord (nose up positive) of the thin airfoil with a NACA 4-digit mean line.
Equations, as the code uses them: alpha_l0 = (I_0 - I_1) / pi; A_0 = alpha - I_0 / pi; A_1 = 2 I_1 / pi; A_2 = 2 I_2 / pi;
cl = 2 pi (alpha - alpha_l0); cm_le = -(pi/2) (A_0 + A_1 - A_2/2); cm_c4 = (pi/4) (A_2 - A_1). The slope is
c1 (p - 1/2 + cos(theta)/2) on theta in [0, theta_p] with c1 = 2m / p^2, and c2 (p - 1/2 + cos(theta)/2) with
c2 = 2m / (1 - p)^2 on [theta_p, pi].
Steps: check m, p and alpha; for m = 0 every I_n is 0 (flat plate); otherwise the integrals I_0, I_1, I_2 come from the closed
forms written in the module doc of `src/thin_airfoil.rs` (they are the integrals of the slope over the two branches, with
sin and cos of theta_p and with theta_p = atan2(2 sqrt(p (1 - p)), 1 - 2p)); alpha_l0 uses a separate closed form of the
difference I_0 - I_1 (a series in theta_p when theta_p < 1) that avoids the cancellation of two close numbers. All
intermediates are in `T`. The closed forms are stated in the doc of the module; they were not re-derived in this section.
Source: thin-airfoil theory as published in the books named in the register; they were not read, so the function is in the
gap list.

## thin_naca4_fourier

Calculates A_n = 2 I_n / pi for one n in 1..=100000 (the Fourier coefficient of the slope of the mean line). For m = 0 the
result is 0. For m > 0, I_n is I_1 for n = 1 and, for n >= 2, with f = n and nt = n theta_p:
I_n = (c1 - c2) (cos(theta_p) sin(nt) / f - sin(theta_p) cos(nt)) / (2 (f^2 - 1)). The code evaluates I_n in `f64`
(also for `f32` input) to keep the phase n theta_p exact, adds it to itself, divides by pi and rounds once to `T`.
Errors: `InvalidInput` "n" for n = 0 or above 100000. Source: as for thin_naca4; not read.
