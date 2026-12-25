# Methods: joukowski

Symbols: mux, muy offsets of the circle centre (the centre is zeta_c = (-mux, muy)), R = |1 + mux - i muy| the radius
(the circle passes through zeta = 1), theta angle round the circle, alpha angle of attack (rad),
beta = atan2(muy, 1 + mux), z = zeta + 1/zeta the map, Gamma circulation at unit free-stream speed.
Range of every function: mux and muy in [0, 0.5], other angles finite. Errors: `InvalidInput` naming the argument.

## joukowski_point

**Definition.** The Joukowski map sends the circle point zeta = zeta_c + R e^(i theta) to z = zeta + 1/zeta.
In real form, with d = xi^2 + eta^2: x = xi + xi / d, y = eta - eta / d. The code evaluates exactly this
(no series, no iteration). The trailing edge zeta = 1 maps to z = 2.

## joukowski_lift

**Derivation.** Start from: (1) the flow around a circle of radius R in a stream of unit speed at angle alpha with
circulation Gamma has speed along the circle q(theta) = 2 sin(theta - alpha) + Gamma / (2 pi R) (positive clockwise);
(2) the Kutta condition: the speed is zero at the trailing edge zeta = 1; (3) the Kutta-Joukowski lift theorem,
lift per span = rho U Gamma, so cl = 2 Gamma / (U chord) with U = 1.
The trailing edge is at zeta - zeta_c = (1 + mux, -muy) = R e^(-i beta), that is theta = -beta. Putting
q(-beta) = 0 gives Gamma = 4 pi R sin(alpha + beta). The chord is 2 minus the leftmost x of the section; the leftmost point is
the zero of dx/dtheta between pi/2 and 3 pi/2. Steps of the code: Gamma by the formula; the zero by the shared
bisection on [pi/2, 3 pi/2] (error `NotConverged` when it fails); chord = 2 - x; cl = 2 Gamma / chord. Returns [cl, chord, Gamma].

## joukowski_cp

**Derivation.** The speed on the section is the speed on the circle divided by |dz/dzeta| (conformal map), and
cp = 1 - (speed)^2. With q(theta) from joukowski_lift and Gamma = 4 pi R sin(alpha + beta), the circle speed is
q = 2 (sin(theta - alpha) + sin(alpha + beta)). The derivative is dz/dzeta = 1 - 1/zeta^2, of modulus
|zeta^2 - 1| / |zeta|^2. The code evaluates zeta from theta, d = hypot(xi^2 - eta^2 - 1, 2 xi eta) / (xi^2 + eta^2), v = q / d and
returns 1 - v^2. At the trailing edge d is 0 and the result is not finite (`NotFinite`).
