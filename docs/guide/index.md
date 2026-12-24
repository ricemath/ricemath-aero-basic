# Aerodynamics how-to guides

Find Rust functions for airfoil coordinates, lift, pitching moment, pressure coefficient and wing induced drag, or solve a dense linear system. Airfoil coordinates use chord units, Joukowski coordinates use map lengths, wing geometry uses span units, angles use radians, and aerodynamic coefficients are dimensionless.

## What you can compute

These task groups follow the [README](../../README.md) in the same order.

- [Compute NACA 4-digit and 5-digit airfoil coordinates](naca-airfoil-coordinates.md): compute thickness, camber, surface points and cosine-spaced panel nodes.
- [Compute lift and moment with thin-airfoil theory](thin-airfoil-lift-and-moment.md): compute zero-lift angle, section lift, pitching moments and camber-slope Fourier coefficients.
- [Compute Joukowski airfoil lift and pressure](joukowski-airfoil-lift-and-pressure.md): map circle points to an airfoil and compute exact potential-flow lift, circulation and pressure.
- [Compute airfoil pressure with Hess-Smith panels](hess-smith-airfoil-pressure.md): compute pressure, circulation lift, pressure lift and moment from caller-supplied nodes.
- [Compute wing lift and induced drag](wing-lift-and-induced-drag.md): choose Prandtl lifting-line theory, an elliptic-wing formula or a Falkner horseshoe vortex lattice.
- [Solve a dense linear system](solve-dense-linear-system.md): solve an augmented matrix with Gaussian elimination and partial pivoting in a caller buffer.

## Which function do I need?

| Question or search term | Public function | Guide |
|---|---|---|
| How do I generate a NACA airfoil shape or upper and lower coordinates? | `naca4_surface`, `naca5_surface` | [NACA coordinates](naca-airfoil-coordinates.md) |
| Where are the maximum thickness and mean line (camber)? | `naca4_thickness`, `naca4_thickness_max`, `naca4_camber`, `naca5_camber`, `naca5_constants` | [Thickness and camber](naca-airfoil-coordinates.md) |
| How do I generate cosine-spaced panel nodes? | `naca4_nodes` | [NACA panel nodes](naca-airfoil-coordinates.md) |
| What are the section lift, zero-lift angle and leading-edge or quarter-chord pitching moment? | `thin_naca4` | [Thin-airfoil theory](thin-airfoil-lift-and-moment.md) |
| How do I get Fourier coefficients of the NACA camber slope? | `thin_naca4_fourier` | [Thin-airfoil Fourier coefficients](thin-airfoil-lift-and-moment.md) |
| How do I map a circle to a Joukowski airfoil and get exact lift or circulation? | `joukowski_point`, `joukowski_lift` | [Joukowski potential flow](joukowski-airfoil-lift-and-pressure.md) |
| What is the exact surface pressure coefficient Cp on a Joukowski airfoil? | `joukowski_cp` | [Joukowski pressure](joukowski-airfoil-lift-and-pressure.md) |
| How do I compute Cp, lift and nose-up moment from airfoil coordinates? | `hess_smith` | [Hess-Smith source panels](hess-smith-airfoil-pressure.md) |
| What are finite-wing CL, induced drag CDi and span efficiency for an unswept tapered wing with washout (twist)? | `lifting_line` | [Prandtl lifting-line theory](wing-lift-and-induced-drag.md) |
| What are lift and induced drag for an elliptic wing? | `elliptic_wing` | [Elliptic-wing formula](wing-lift-and-induced-drag.md) |
| How do I model a flat swept wing with a vortex lattice (VLM) or horseshoe vortices? | `vlm` | [Falkner vortex lattice](wing-lift-and-induced-drag.md) |
| How do I solve simultaneous linear equations, A x = b, with partial pivoting? | `solve_dense` | [Dense linear solve](solve-dense-linear-system.md) |

For measured inputs, see [numbers with an uncertainty](numbers-with-an-uncertainty.md). The plain calls on every other page do not change.

Each task page has a runnable example, input units and ranges, error handling and fixture agreement.
For model restrictions, see [PLAN.md](../../PLAN.md); for function contracts, see the [specifications](../../spec/).
The [validation report](../validation-report.json) measures numerical agreement with the stated models. It does not validate against measured airfoil data.
