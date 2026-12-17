# X38: boundary layers, Thwaites and integral methods

Checked on 2026-12-17 against `src/thwaites.rs`. Every function below is in the public module
`ricemath_aero_basic::thwaites`. None of them is re-exported at the crate root (`src/lib.rs` has
`pub mod thwaites` and no `pub use` of these names). There is no `spec/thwaites.yaml`. No recorded
decision or licence in this repository forbids the functions: `PLAN.md` defers boundary-layer work
("Later (not 0.1)", adjustment 6) and does not forbid it.

The parent task text was not in this work packet. The large-task list is the public functions of
`src/thwaites.rs`, plus three items the earlier rows and the repository records name and do not
build. RS-1 built the Thwaites functions. RS-2 built the Karman-Pohlhausen, Head and
Ludwieg-Tillmann functions and recorded that a second published fit was not added. `PROVENANCE.md`
records that the Thwaites (1949) table of `l` was not used. `PLAN.md` defers viscous coupling.

This row writes the document only. It adds no function under `go/`, `capi/`, `wasm/`, `python/`,
`ada/`, `perl/`, `matlab/`, `excel/` or `excel-xll/`. Later tasks for those languages read the
built list and the abbreviations below and keep these Rust names.

Each function is generic over `T: Float` (`f32` and `f64`) and returns `Result<T, Error>`. A bad
input is `Error::InvalidInput`. A result that overflows is `Error::NotFinite`. Lengths use one
length unit. Speeds are length per time. `nu` is length squared per time. A result marked `1` is
non-dimensional. "Locator missing, not read" means this session did not read the source text, so
no table or equation number is added here.

## Go port

The ten built functions are in `go/thwaites.go` as `ThwaitesTheta`, `ThwaitesLambda`,
`ThwaitesLCb`, `ThwaitesHCb`, `KpDeltaStarRatio`, `KpThetaRatio`, `KpWallShearParameter`,
`HeadH1Cb`, `HeadEntrainmentFCb` and `LudwiegTillmannCf`. They are generic over `float32` and
`float64`, and a bad input is `ErrInvalidInput`. `go/thwaites_test.go` replays
`tests/fixtures/x38_boundary_layer.tsv` for both types (relative 1e-12 for `float64`, 1e-3 for
`float32`) and repeats the known-point and error tests of the Rust crate.

## Method abbreviations

Later tasks keep these name parts. A short part is an abbreviation of a method or of a standard
symbol in the method, not a separate function.

| Abbreviation | Meaning |
|---|---|
| `thwaites` | Thwaites laminar integral method |
| `kp` | Karman-Pohlhausen quartic velocity profile |
| `head` | Head turbulent entrainment method |
| `ludwieg` | Ludwieg, in the Ludwieg-Tillmann skin-friction law |
| `tillmann` | Tillmann, in the Ludwieg-Tillmann skin-friction law |
| `cb` | curve fit of Cebeci and Bradshaw (1977) |
| `l` | shear correlation `l = theta * tau_w / (mu * U)` |
| `h` | shape factor `H = delta*/theta` |
| `h1` | Head entrainment shape parameter `H1` |
| `f` | Head entrainment function `F(H1)` |
| `cf` | skin-friction coefficient |

## Large-task functions

| Function | Status |
|---|---|
| `thwaites_theta` | built |
| `thwaites_lambda` | built |
| `thwaites_l_cb` | built |
| `thwaites_h_cb` | built |
| `kp_delta_star_ratio` | built |
| `kp_theta_ratio` | built |
| `kp_wall_shear_parameter` | built |
| `head_h1_cb` | built |
| `head_entrainment_f_cb` | built |
| `ludwieg_tillmann_cf` | built |
| `thwaites_tabulated_l` | left out |
| `second_published_fit` | left out |
| `viscous_coupling` | left out |

## Built

### thwaites_theta

- Status: built
- Signature: `pub fn thwaites_theta<T: Float>(x: &[T], u: &[T], nu: T) -> Result<T, Error>`
- Units: `x` length, `u` length/time, `nu` length²/time; result is `theta` at the last station, a length
- Valid range: `x` and `u` the same length, at least 2; first `x` is 0; `x` strictly increasing; each `u` finite and greater than 0; `nu > 0`. The layer starts at the first station with no thickness. The integral of `U^5` uses the trapezoid rule.
- Citation: Thwaites (1949), Aeronautical Quarterly 1, 245-280. Formula `theta^2 = 0.45 nu / U^6 * integral(U^5 dx)`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. The test flat_plate_blasius in `src/thwaites.rs` checks the Blasius flat-plate value theta = 0.664 sqrt(nu x / U) within 2 percent. The doc example uses the same relation.

### thwaites_lambda

- Status: built
- Signature: `pub fn thwaites_lambda<T: Float>(theta: T, nu: T, dudx: T) -> Result<T, Error>`
- Units: `theta` length, `nu` length²/time, `dudx` 1/time; result `lambda = theta^2 / nu * dU/dx` is 1
- Valid range: `theta` finite and `>= 0`; `nu > 0`; `dudx` finite. This function does not clamp `lambda` to the correlation interval.
- Citation: Thwaites (1949), Aeronautical Quarterly 1, 245-280. A stagnation point `U = a x` has `lambda = 0.075`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. The test stagnation_lambda in `src/thwaites.rs` checks lambda = 0.075 within 1 percent. The doc example checks the same value from theta^2 = 0.075 nu / a.

### thwaites_l_cb

- Status: built
- Signature: `pub fn thwaites_l_cb<T: Float>(lambda: T) -> Result<T, Error>`
- Units: 1; result `l = theta * tau_w / (mu * U)`
- Valid range: `lambda` in [-0.09, 0.1], closed. Outside that, or not finite, the function returns an error.
- Citation: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers, fit of Thwaites (1949) `l(lambda)`. Locator missing, not read. `l = 0.22 + 1.402 lambda + 0.018 lambda / (lambda + 0.107)` for `lambda >= 0`, and `l = 0.22 + 1.57 lambda - 1.8 lambda^2` for `lambda < 0`.
- Test reference: PROVENANCE.md, section "x38 boundary-layer oracle", row `thwaites_l_cb`: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers. Fixture `tests/fixtures/x38_boundary_layer.tsv` from `tools/oracle/x38_boundary_layer.py` (mpmath, 50 digits; it does not call the crate). The test thwaites_l_matches_oracle_rows in `tests/thwaites_kph.rs` replays every fixture row. thwaites_l_range_errors checks the ends -0.0901, 0.1001 and a non-finite value.

### thwaites_h_cb

- Status: built
- Signature: `pub fn thwaites_h_cb<T: Float>(lambda: T) -> Result<T, Error>`
- Units: 1; result `H = delta*/theta`
- Valid range: `lambda` in [-0.09, 0.1], closed. Outside that, or not finite, the function returns an error.
- Citation: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers. Locator missing, not read. `H = 2 + 4.14 z - 83.5 z^2 + 854 z^3 - 3337 z^4 + 4576 z^5` with `z = 0.25 - lambda`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. The test correlations_known_points in `src/thwaites.rs` checks the flat-plate value H = 2.59 at lambda = 0 within 0.02, and the direction of H at the ends 0.09 and -0.09.

### kp_delta_star_ratio

- Status: built
- Signature: `pub fn kp_delta_star_ratio<T: Float>(lambda: T) -> Result<T, Error>`
- Units: 1; `lambda` here is the Pohlhausen parameter `Lambda = delta^2 / nu * dU/dx`; result `delta*/delta`
- Valid range: `Lambda` in [-12, 12], closed. Outside that, or not finite, the function returns an error.
- Citation: Pohlhausen (1921), ZAMM 1, 252-290. Locator of the formula: missing, not read. `delta*/delta = 3/10 - Lambda/120`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. The test kp_zero_gradient_exact_ratios in `tests/thwaites_kph.rs` checks 3/10 at Lambda = 0. kp_range_errors checks 12.5, -12.5 and a non-finite value.

### kp_theta_ratio

- Status: built
- Signature: `pub fn kp_theta_ratio<T: Float>(lambda: T) -> Result<T, Error>`
- Units: 1; result `theta/delta`
- Valid range: `Lambda` in [-12, 12], closed.
- Citation: Pohlhausen (1921), ZAMM 1, 252-290. Locator of the formula: missing, not read. `theta/delta = 37/315 - Lambda/945 - Lambda^2/9072`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. kp_zero_gradient_exact_ratios checks 37/315 at Lambda = 0. kp_flat_plate_theta checks theta sqrt(U / (nu x)) = sqrt(46620/99225) from delta^2 = (1260/37) nu x / U. The figure 0.686 is that value rounded; the test allows 1e-3 around 0.686 and 1e-12 around the exact root.

### kp_wall_shear_parameter

- Status: built
- Signature: `pub fn kp_wall_shear_parameter<T: Float>(lambda: T) -> Result<T, Error>`
- Units: 1; result `tau_w * delta / (mu * U)`. The wall shear is this value times `mu * U / delta`.
- Valid range: `Lambda` in [-12, 12], closed. The value is 0 at -12 (separation).
- Citation: Pohlhausen (1921), ZAMM 1, 252-290. Locator of the formula: missing, not read. `tau_w * delta / (mu * U) = 2 + Lambda/6`.
- Test reference: PROVENANCE.md has no x38 oracle row for this function. kp_zero_gradient_exact_ratios checks 2 at Lambda = 0. kp_range_errors checks that the value at -12 is 0.

### head_h1_cb

- Status: built
- Signature: `pub fn head_h1_cb<T: Float>(h: T) -> Result<T, Error>`
- Units: 1; result `H1(H)`
- Valid range: finite `H > 1.1`. `H = 1.1` is an error (the fit has a pole there). `H <= 1` is an error. The two pieces of the fit meet at `H = 1.6` (the lower piece is used at 1.6).
- Citation: Head (1958), ARC R&M 3152; fit of Cebeci and Bradshaw (1977). Locators missing, not read. For `H <= 1.6`, `H1 = 3.3 + 0.8234 (H - 1.1)^-1.287`. Above 1.6, `H1 = 3.3 + 1.5501 (H - 0.6778)^-3.064`.
- Test reference: PROVENANCE.md, section "x38 boundary-layer oracle", row `head_h1_cb`: Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers (fit of Head (1958), ARC R&M 3152). Fixture `tests/fixtures/x38_boundary_layer.tsv` from `tools/oracle/x38_boundary_layer.py`. The test head_h1_matches_oracle_rows in `tests/thwaites_kph.rs` replays every fixture row. shape_errors checks H = 1, H = 0.5 and a non-finite value, and that H = 2 is accepted for f32.

### head_entrainment_f_cb

- Status: built
- Signature: `pub fn head_entrainment_f_cb<T: Float>(h1: T) -> Result<T, Error>`
- Units: 1; result `F(H1)`, with `F = (1/U) d(U * theta * H1)/dx`
- Valid range: finite `H1 > 3`. `H1 = 3` is an error.
- Citation: Head (1958), Entrainment in the turbulent boundary layer, ARC R&M 3152. Locator missing, not read. `F = 0.0306 (H1 - 3)^-0.6169`.
- Test reference: PROVENANCE.md, section "x38 boundary-layer oracle", row `head_entrainment_f_cb`: Head (1958), Entrainment in the turbulent boundary layer, ARC R&M 3152. Fixture `tests/fixtures/x38_boundary_layer.tsv` from `tools/oracle/x38_boundary_layer.py`. The test head_entrainment_matches_oracle_rows in `tests/thwaites_kph.rs` replays every fixture row. shape_errors checks that H1 = 3 is an error. The doc example checks F(4) = 0.0306.

### ludwieg_tillmann_cf

- Status: built
- Signature: `pub fn ludwieg_tillmann_cf<T: Float>(h: T, re_theta: T) -> Result<T, Error>`
- Units: 1; `re_theta` is the momentum-thickness Reynolds number (1); result `cf`
- Valid range: finite `H > 1` and `re_theta > 0`. The published fit used `re_theta` from 250 to 10000 and `H` from 1.2 to 2.8. Outside that rectangle the function still returns a value when the two checks pass. It does not warn.
- Citation: Ludwieg and Tillmann (1949), Untersuchungen ueber die Wandschubspannung in turbulenten Reibungsschichten, Ing.-Arch. 17, 288-299 (NACA TM 1285). Locator missing, not read. `cf = 0.246 * 10^(-0.678 H) * Re_theta^-0.268`.
- Test reference: PROVENANCE.md, section "x38 boundary-layer oracle", row `ludwieg_tillmann_cf`: Ludwieg and Tillmann (1949), the title above. Fixture `tests/fixtures/x38_boundary_layer.tsv` from `tools/oracle/x38_boundary_layer.py`. The test ludwieg_tillmann_matches_oracle_rows in `tests/thwaites_kph.rs` replays every fixture row, including the four corners of H in {1.2, 2.8} and re_theta in {250, 10000} and one interior point. shape_errors checks H = 1 and re_theta = 0.

## Already present

None. Release 0.1 has no boundary-layer function. `PLAN.md` adjustment 6 left viscous effects out of that release. The ten functions above were added by this expansion (RS-1 and RS-2), so they are built, not already present.

## Left out

### thwaites_tabulated_l

- Status: left out
- Units: 1; the same shear correlation `l = theta * tau_w / (mu * U)` as `thwaites_l_cb`
- Valid range: not read. The table was not available, so no bounds from it are copied here.
- Citation: Thwaites (1949), Aeronautical Quarterly 1, 245-280. PROVENANCE.md, x38 boundary-layer oracle: "Thwaites (1949) tabulated l(lambda) values are not used: the table was not available."
- Reason: the table was not on this machine. The built shear function is the Cebeci and Bradshaw fit `thwaites_l_cb`, whose reference values come from the oracle, not from the table.

### second_published_fit

- Status: left out
- Units: not defined. No second method was chosen, so there is no quantity to name.
- Valid range: not defined.
- Citation: none read. PROVENANCE.md names one fit per built closure (`cb`, and the Ludwieg-Tillmann law for `cf`) and no second fit. RS-2 recorded the same gap.
- Reason: a second published fit of `H1(H)` or of the Thwaites correlations would need another abbreviation. No second source was read. A formula written from memory would have no independent check. This is not a licence ban. A later row can add it after the source is in PROVENANCE.md with `read` other than a guess.

### viscous_coupling

- Status: left out
- Units: the coupled result would be the inviscid coefficients (1) plus a boundary-layer thickness (length). No function returns that pair.
- Valid range: not defined. No function takes the panel nodes and the layer together.
- Citation: PLAN.md adjustment 6 (2026-12-01) and the section "Later (not 0.1)": no boundary layer in release 0.1; a viscous boundary-layer coupling is later. The decision defers the coupling. It does not forbid it.
- Reason: the built functions take a caller edge-velocity distribution, or a local `H`, `lambda` or `Re_theta`. They do not change an inviscid solution. A coupling row needs a scope that includes the panel module, `src/lib.rs`, a spec and the oracle. This document row does not have that scope.

## Reference sources

The oracle section of PROVENANCE.md is marked "PROPOSED for owner approval; not approved by this entry". The fixture sha256 is the one written in that section. The generator does not import the crate. Tests compare the crate with the fixture; they do not retype the fixture numbers.

| Function | Named source of the test |
|---|---|
| `thwaites_theta` | Blasius flat plate, test in `src/thwaites.rs`. No PROVENANCE.md oracle row. |
| `thwaites_lambda` | Thwaites (1949) stagnation value 0.075, test in `src/thwaites.rs`. No PROVENANCE.md oracle row. |
| `thwaites_l_cb` | PROVENANCE.md x38 row, Cebeci and Bradshaw (1977). Fixture from `tools/oracle/x38_boundary_layer.py`. |
| `thwaites_h_cb` | Flat-plate `H = 2.59`, test in `src/thwaites.rs`. No PROVENANCE.md oracle row. |
| `kp_delta_star_ratio` | Pohlhausen quartic identity 3/10, test in `tests/thwaites_kph.rs`. No PROVENANCE.md oracle row. |
| `kp_theta_ratio` | Pohlhausen quartic identity 37/315 and `sqrt(46620/99225)`, test in `tests/thwaites_kph.rs`. No PROVENANCE.md oracle row. |
| `kp_wall_shear_parameter` | Pohlhausen quartic identity `2 + Lambda/6`, test in `tests/thwaites_kph.rs`. No PROVENANCE.md oracle row. |
| `head_h1_cb` | PROVENANCE.md x38 row, Cebeci and Bradshaw (1977) fit of Head (1958). |
| `head_entrainment_f_cb` | PROVENANCE.md x38 row, Head (1958), ARC R&M 3152. |
| `ludwieg_tillmann_cf` | PROVENANCE.md x38 row, Ludwieg and Tillmann (1949). |
