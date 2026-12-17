# X38: boundary layers, Thwaites and integral methods

Checked on 2026-12-17 against the head of this branch. All functions are in `src/thwaites.rs`, in the
public module `ricemath_aero_basic::thwaites`. They are not re-exported at the crate root and have no
file in `spec/`. No recorded decision or licence found in the repository forbids them: `PLAN.md`
("Later (not 0.1)") defers boundary-layer work and does not forbid it.

The text of the large task was not in the work packet of this document. The lists below come from the
source and from the records of the two earlier rows (RS-1: Thwaites; RS-2: Karman-Pohlhausen, Head,
Ludwieg-Tillmann).

## Method abbreviations in function names

Later tasks for other languages use these names unchanged.

| Part of the name | Method |
|---|---|
| `thwaites_` | Thwaites laminar integral method |
| `kp_` | Karman-Pohlhausen quartic velocity profile |
| `head_` | Head entrainment method (turbulent) |
| `ludwieg_tillmann_` | Ludwieg-Tillmann skin-friction law |
| `_cb` | curve fit of Cebeci and Bradshaw (1977) |

## Built

Every function is generic over `T: Float` (`f32` and `f64`) and returns `Result<T, Error>`. A
non-finite or out-of-range input gives `Error::InvalidInput`. A result that overflows gives
`Error::NotFinite`. "Locator missing" means that the source was not read.

| Signature | Units | Valid range | Citation |
|---|---|---|---|
| `pub fn thwaites_theta<T: Float>(x: &[T], u: &[T], nu: T) -> Result<T, Error>` | `x` length, `u` length/time, `nu` length²/time; result `theta` at the last station, length | equal lengths, at least 2; `x[0] == 0`, `x` strictly increasing; `u > 0`; `nu > 0` | Thwaites (1949), Aeronautical Quarterly 1, 245-280 |
| `pub fn thwaites_lambda<T: Float>(theta: T, nu: T, dudx: T) -> Result<T, Error>` | `theta` length, `nu` length²/time, `dudx` 1/time; result 1 | `theta >= 0`; `nu > 0`; `dudx` finite | Thwaites (1949), Aeronautical Quarterly 1, 245-280 |
| `pub fn thwaites_l_cb<T: Float>(lambda: T) -> Result<T, Error>` | 1; result `l = theta tau_w / (mu U)` | `lambda` in [-0.09, 0.1] | Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers (locator missing) |
| `pub fn thwaites_h_cb<T: Float>(lambda: T) -> Result<T, Error>` | 1; result `H = delta*/theta` | `lambda` in [-0.09, 0.1] | Cebeci and Bradshaw (1977) (locator missing) |
| `pub fn kp_delta_star_ratio<T: Float>(lambda: T) -> Result<T, Error>` | 1; `lambda = delta²/nu dU/dx`; result `delta*/delta` | `lambda` in [-12, 12] | Pohlhausen (1921), ZAMM 1, 252-290 (locator missing) |
| `pub fn kp_theta_ratio<T: Float>(lambda: T) -> Result<T, Error>` | 1; result `theta/delta` | `lambda` in [-12, 12] | Pohlhausen (1921), ZAMM 1, 252-290 (locator missing) |
| `pub fn kp_wall_shear_parameter<T: Float>(lambda: T) -> Result<T, Error>` | 1; result `tau_w delta / (mu U)` | `lambda` in [-12, 12] | Pohlhausen (1921), ZAMM 1, 252-290 (locator missing) |
| `pub fn head_h1_cb<T: Float>(h: T) -> Result<T, Error>` | 1; result `H1` | `h > 1.1` | Head (1958), ARC R&M 3152; fit: Cebeci and Bradshaw (1977) (locators missing) |
| `pub fn head_entrainment_f_cb<T: Float>(h1: T) -> Result<T, Error>` | 1; result `F = (1/U) d(U theta H1)/dx` as the entrainment coefficient (the definition uses `x` in the unit of `theta`) | `h1 > 3` | Head (1958), ARC R&M 3152 (locator missing) |
| `pub fn ludwieg_tillmann_cf<T: Float>(h: T, re_theta: T) -> Result<T, Error>` | 1; result `cf` | `h > 1`, `re_theta > 0`; fitted for `re_theta` 250 to 10000 and `h` 1.2 to 2.8 (outside this, no error) | Ludwieg and Tillmann (1949), Ing.-Arch. 17, 288-299 (locator missing) |

## Already present

None. The crate had no boundary-layer function before RS-1.

## Left out, with the reason

| Function | Reason |
|---|---|
| A second published fit of `H1(H)` or of the Thwaites correlations, under another abbreviation | No second source was read. A formula written from memory has no check. |

The records of the two earlier rows name no other function.

## Reference checks and their limits

| Function | Check in the tests | Independent of the code |
|---|---|---|
| `thwaites_theta` | Blasius flat plate, `theta = 0.664 sqrt(nu x / U)`, within 2 % | yes |
| `thwaites_lambda` | stagnation value 0.075 (Thwaites 1949), within 1 % | yes |
| `thwaites_h_cb` | Blasius `H = 2.59` at `lambda = 0`, within 0.02 | yes |
| `thwaites_l_cb` | `l(0) = 0.22`, continuity and trend | no: 0.22 is the constant of the fit |
| `kp_*` | exact ratios of the quartic profile (3/10, 37/315, 2, zero shear at -12) | derivable from the profile, not from the code |
| `head_h1_cb`, `head_entrainment_f_cb`, `ludwieg_tillmann_cf` | the printed formula evaluated again in the test | **no** |

For the last row and for `thwaites_l_cb`, no independent reference value with a named source exists in
this repository. It needs a source that a person has read, or a fixture from `tools/oracle` of a
second route. A function row may not edit `tools/oracle` (`AGENTS.md`).

The Kármán-Pohlhausen flat plate gives `theta sqrt(U / (nu x)) = sqrt(46620/99225)`, about 0.68545.
The figure 0.686 is a rounded value of it.
