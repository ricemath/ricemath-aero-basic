//! The Joukowski airfoil: the exact potential flow of a circle mapped by `z = zeta + 1/zeta`.
//! The surface points, the lift (circulation from the Kutta condition, chord, lift
//! coefficient) and the pressure coefficient on the surface. These exact values check the
//! panel method.
//!
//! Status: planned. Row `JOUKOWSKI-AIRFOIL` writes this module and its test file
//! `tests/joukowski.rs`, and sets `status: implemented` in `spec/joukowski.yaml`. Nothing
//! else is in this file yet.
//!
//! Items to write (keep each signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn joukowski_point<T: Float>(mux: T, muy: T, theta: T) -> Result<[T; 2], Error>  // [x, y]
//! pub fn joukowski_lift<T: Float>(mux: T, muy: T, alpha: T) -> Result<[T; 3], Error>   // [cl, chord, gamma]
//! pub fn joukowski_cp<T: Float>(mux: T, muy: T, alpha: T, theta: T) -> Result<T, Error>
//! ```
//!
//! The circle has the centre `(-mux, muy)` and passes through `zeta = 1` (the trailing edge,
//! `z = 2`): `R = hypot(1 + mux, muy)`, `beta = atan2(muy, 1 + mux)`. The surface point of
//! the angle `theta` is `zeta = (-mux + R cos theta, muy + R sin theta)`. The free stream has
//! speed 1 at the angle `alpha`. The Kutta condition gives `gamma = 4 pi R sin(alpha + beta)`
//! (clockwise, lift = rho U gamma); the speed on the circle is
//! `q = 2 (sin(theta - alpha) + sin(alpha + beta))`, and on the airfoil
//! `q / |1 - 1/zeta^2|`. The chord is `2 - x_le`, with `x_le` the smallest `x` of the surface
//! (`dx/dtheta = 0` in `[pi/2, 3 pi/2]`); `cl = 2 gamma / chord`. Operation order (the
//! fixtures were measured with it):
//!
//! ```text
//! r = hypot(1 + mux, muy); xi = r * cos(theta) - mux; eta = muy + r * sin(theta)
//! point: d = xi * xi + eta * eta; [xi + xi / d, eta - eta / d]
//! lift:  beta = atan2(muy, 1 + mux); gamma = 4 * pi * r * sin(alpha + beta)
//!        dx(th) = dxi + (dxi * rho - xi * drho) / (rho * rho), with dxi = -r sin(th),
//!        deta = r cos(th), rho = xi^2 + eta^2 (as xi * xi + eta * eta), drho = 2 * (xi * dxi + eta * deta)
//!        th_le = crate::solve::bisect(dx, FRAC_PI_2, 3 * FRAC_PI_2); chord = 2 - x(th_le)
//!        [(gamma + gamma) / chord, chord, gamma]
//! cp:    q = 2 * (sin(theta - alpha) + sin(alpha + beta))
//!        d = hypot((xi * xi - eta * eta) - 1, 2 * xi * eta) / (xi * xi + eta * eta)
//!        v = q / d; 1 - v * v
//! ```
//!
//! At the trailing edge (`theta = -beta`) the pressure formula is 0/0; the fixtures hold no
//! point closer than 0.05 rad to it. Inputs, in this order: `mux` finite in `[0, 0.5]`
//! (`InvalidInput` `"mux"`), `muy` finite in `[0, 0.5]` (`"muy"`), `alpha` finite
//! (`"alpha"`), `theta` finite (`"theta"`).
//!
//! Fixture rows: `joukowski_point` (`args` = `mux,muy,theta`, `index` 0 and 1),
//! `joukowski_lift` (`args` = `mux,muy,alpha`, `index` 0 to 2), `joukowski_cp` (`args` =
//! `mux,muy,alpha,theta`). Coordinates and `cp` rows have the scale floor 1 (fixture header).
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check, and `crate::solve::bisect`
//! for a root search. No slice indexing in `src/` (the lint `indexing_slicing` is an error).
