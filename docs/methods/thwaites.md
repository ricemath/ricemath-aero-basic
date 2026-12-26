# Methods: thwaites

Units: lengths in one length unit, velocities in length per time, nu in length squared per time, so lambda has no unit.
Symbols: x distance along the wall, U(x) edge velocity, theta momentum thickness, lambda = theta^2 U' / nu the
pressure-gradient parameter of Thwaites, Lambda = delta^2 U' / nu the parameter of the Karman-Pohlhausen (KP)
quartic profile (the code takes it as the argument `lambda`), H shape factor, H1 entrainment shape factor, Re_theta
Reynolds number on theta. The relations are for a smooth wall, incompressible flow (laminar for the Thwaites and KP
functions, turbulent for the Head and Ludwieg-Tillmann functions). Errors: `InvalidInput` naming the argument when an
input is outside its range; `NotFinite` when the result is not finite.

## thwaites_theta

Calculates the momentum thickness theta at the last station from the edge velocity at the stations.
Equation: theta^2 = 0.45 nu U_end^-6 integral from 0 to x_end of U^5 dx. Steps: check nu > 0; check that x and u have the
same length, at least 2; for each station check x finite and u > 0; the first x must be 0 and x must increase strictly;
the integral of f = U^5 is the trapezoid sum of (x_i - x_(i-1)) (f_i + f_(i-1)) / 2; the result is the square root of
0.45 nu integral / U_end^6. The factor 0.45 and the exponent 5 are the Thwaites relation as the code states it; the source
(Thwaites 1949) was not read, so this function is in the gap list. Range: nu > 0, U > 0 at every station, at least 2
stations (the check that u > 0 also refuses a stagnation point at x = 0).

## thwaites_lambda

**Definition.** lambda = theta^2 U' / nu, with theta the momentum thickness, nu the kinematic viscosity and U' = dU/dx.
The code checks theta finite and not negative, nu > 0 and U' finite, and returns theta * theta / nu * U'.

## thwaites_l_cb

Calculates the shear correlation l(lambda) of Thwaites with the fit of Cebeci and Bradshaw (1977).
For lambda >= 0: l = 0.22 + 1.402 lambda + 0.018 lambda / (lambda + 0.107).
For lambda < 0: l = 0.22 + 1.57 lambda - 1.8 lambda^2.
Range: lambda in [-0.09, 0.1], otherwise `InvalidInput`. The coefficients are those of the fit as the code states them; they
are fitted values and cannot be derived here; the sources were not read.

## thwaites_h_cb

Calculates the shape factor H(lambda) with the fit of Cebeci and Bradshaw (1977).
Equation: with z = 0.25 - lambda, H = 4576 z^5 - 3337 z^4 + 854 z^3 - 83.5 z^2 + 4.14 z + 2.0, evaluated by Horner's
rule. Range: lambda in [-0.09, 0.1]. The coefficients are fitted values; the sources were not read.

## kp_delta_star_ratio

**Derivation.** Start from: (1) the KP quartic profile of the laminar layer, f(eta) = u/U = a eta + b eta^2 + c eta^3 +
d eta^4 with eta = y / delta; (2) the conditions f(0) = 0, f(1) = 1, f'(1) = 0, f''(1) = 0 and f''(0) = -Lambda (the
momentum equation at the wall, nu u'' = -U U'); (3) the displacement thickness delta* = delta integral from 0 to 1 of
(1 - f) d eta. The four conditions give a = 2 + Lambda/6, b = -Lambda/2, c = -2 + Lambda/2, d = 1 - Lambda/6, that is
f = (2 eta - 2 eta^3 + eta^4) + (Lambda/6) eta (1 - eta)^3. The integral of the first bracket is 1 - 1/2 + 1/5 = 7/10;
the integral of eta (1 - eta)^3 is 1/20. So the integral of f is 7/10 + Lambda/120 and delta*/delta = 3/10 - Lambda/120.
The code returns 0.3 - lambda / 120. Range of the code: lambda in [-12, 12], otherwise `InvalidInput`.

## kp_theta_ratio

**Derivation.** With the profile f of kp_delta_star_ratio and theta = delta integral from 0 to 1 of f (1 - f) d eta, write
f = f0 + (Lambda/6) f1 with f0 = 2 eta - 2 eta^3 + eta^4 and f1 = eta (1 - eta)^3. Then the integral of f (1 - f) is
I(f0) - I(f0^2) + (Lambda/6) (I(f1) - 2 I(f0 f1)) - (Lambda/6)^2 I(f1^2), where I is the integral from 0 to 1. The
integrals of these polynomials, done term by term, give theta/delta = 37/315 - Lambda/945 - Lambda^2/9072. The code
returns 37/315 - lambda / 945 - lambda^2 / 9072. Range: lambda in [-12, 12]. (The polynomial integrals were also
checked with exact fractions when this section was written.)

## kp_wall_shear_parameter

**Derivation.** The wall shear is tau_w = mu u'(0) = mu U f'(0) / delta, so tau_w delta / (mu U) = f'(0) = a, the linear
coefficient of the profile of kp_delta_star_ratio: 2 + Lambda/6. The code returns 2 + lambda / 6. Range: lambda in
[-12, 12].

## head_h1_cb

Calculates the entrainment shape factor H1 from the shape factor H of a turbulent layer with a curve fit.
Equation: for 1.1 < H <= 1.6, H1 = 3.3 + 0.8234 (H - 1.1)^(-1.287); for H > 1.6, H1 = 3.3 + 1.5501 (H - 0.6778)^(-3.064).
The powers use `libm::pow` in `f64`. Range: H finite and above 1.1, otherwise `InvalidInput`. The coefficients are
fitted values; the sources (Head 1958 and the fit of Cebeci and Bradshaw 1977) were not read.

## head_entrainment_f_cb

Calculates the entrainment function F(H1) = 0.0306 (H1 - 3)^(-0.6169) of Head's method. Range: H1 finite and above 3,
otherwise `InvalidInput`. The coefficients are fitted values; the sources were not read.

## ludwieg_tillmann_cf

Calculates the skin-friction coefficient of a turbulent layer: cf = 0.246 10^(-0.678 H) Re_theta^(-0.268). The code
computes 10^(-0.678 H) with `libm::pow`, then multiplies by Re_theta^(-0.268). Range: H finite and above 1, Re_theta above
0 and finite, otherwise `InvalidInput`. The coefficients are fitted values; the source (Ludwieg and Tillmann 1949) was
not read.
