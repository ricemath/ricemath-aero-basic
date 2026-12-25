# Methods: atmosphere

Symbols: h geopotential altitude (m), T temperature (K), p pressure (Pa), rho density (kg/m3),
g0 = 9.80665 m/s2, M0 = 0.0289644 kg/mol, R = 8.31432 J/(mol K), gamma = 1.4. Sea level: T0 = 288.15 K,
P0 = 101325 Pa. Every function checks its inputs and returns `Error::InvalidInput` naming the argument.

## standard_atmosphere

Calculates `[T, p, rho, a]` at geopotential altitude h from -5000 to 84852 m.
Layers: base heights 0, 11000, 20000, 32000, 47000, 51000, 71000 m with temperature gradients
-0.0065, 0, 0.001, 0.0028, 0, -0.0028, -0.002 K/m; the first layer is also used below 0.
Steps: (1) find the layer with the largest base height not above h. (2) Walk from sea level to the
base of that layer, advancing each earlier layer over its full depth. (3) Advance over h - h_base.
One advance with gradient L over depth dh: T1 = T + L dh; if L is 0, p1 = p exp(-g0 M0 dh / (R T)); otherwise
p1 = p (T / T1)^(g0 M0 / (R L)). (4) rho = p M0 / (R T); a = sqrt(gamma R T / M0).
No iteration. Errors: `InvalidInput` for h outside the range; `NotFinite`.
Source: the layer table and constants come from the 1976 standard atmosphere as quoted by the task text;
the register keeps this function in the gap list (no locator).

## geopotential_altitude

**Derivation.** Geopotential altitude H is defined by g0 H = integral of g dz, where the gravity at geometric altitude z
falls with the inverse square of the distance from the centre: g = g0 (r0 / (r0 + z))^2. Then
H = integral from 0 to z of (r0 / (r0 + s))^2 ds = r0^2 (1/r0 - 1/(r0 + z)) = r0 z / (r0 + z).
The code returns `r0 z / (r0 + z)`. Range: r0 > 0, z > -r0.

## geometric_altitude

**Derivation.** Solve H = r0 z / (r0 + z) (see geopotential_altitude) for z: H (r0 + z) = r0 z, so
z = r0 H / (r0 - H). Range: r0 > 0, H < r0.

## pressure_altitude

Calculates the altitude at which the standard atmosphere has the pressure p.
Steps: fail if p is above the pressure at -5000 m or below the pressure at 84852 m. Pick the layer
by checking each layer base pressure from the layer 1 upward; the last layer whose base pressure is at least p is used.
In that layer with base (h_b, L, T_b, p_b): if L is 0, h = h_b - R T_b ln(p / p_b) / (g0 M0); otherwise
n = g0 M0 / (R L), T = T_b (p / p_b)^(-1/n), h = h_b + (T - T_b) / L. No iteration.

## density_altitude

Same as pressure_altitude with the density key rho = p M0 / (R T): the range check uses the density at the two ends;
for L = 0, h = h_b - R T_b ln(rho / rho_b) / (g0 M0); otherwise the exponent is n + 1, T = T_b (rho / rho_b)^(-1/(n+1)),
h = h_b + (T - T_b) / L.

## prandtl_glauert

Calculates value / sqrt(1 - M^2), the Prandtl-Glauert rule for a coefficient of a subsonic flow.
Range: value finite, 0 <= M < 1. Errors: `InvalidInput` naming "value" or "mach". No source text was read for the rule.
