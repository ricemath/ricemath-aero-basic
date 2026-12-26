# Python

The Python package `pyrmathaerobasic` gives each function of the crate to Python, for f64 and f32.
Its source is in `python/`. See also [how to install it](python-install.md), [the wheels](python-wheels.md),
[notes for Python users](python-notes.md) and [the release steps](python-release.md).

## Install

```sh
pip install pyrmathaerobasic
```

```python
import pyrmathaerobasic
```

The package needs Python 3.11 or newer. It has no runtime dependency.

### Build from source

[The install guide](python-install.md#build-from-source) gives the steps.

## API

Each function has an f64 form and an `_f32` form with the same arguments.
All arguments are positional or keyword arguments, and none has a default value.
The meaning, the units and the limits are those of the Rust function: see the table in the
[README](../README.md#functions) and the specifications in [spec/](../spec/).
Angles are in radians. `te` is a `TrailingEdge` value or its number.

| Functions | Arguments | Result | Content |
|---|---|---|---|
| `solve_dense`, `solve_dense_f32` | `a, n` | `tuple[float, ...]` | Solution of `n` linear equations; `a` holds `n` rows of `n + 1` values |
| `naca4_thickness`, `naca4_thickness_f32` | `t, x, te` | `float` | Half thickness at `x` |
| `naca4_camber`, `naca4_camber_f32` | `m, p, x` | `Camber` | Mean line at `x`: ordinate and slope |
| `naca4_surface`, `naca4_surface_f32` | `m, p, t, x, te` | `Surface` | Upper and lower surface point at `x` |
| `naca4_thickness_max`, `naca4_thickness_max_f32` | `t, te` | `ThicknessMax` | Position and value of the maximum half thickness |
| `joukowski_point`, `joukowski_point_f32` | `mux, muy, theta` | `Point` | Point of the mapped airfoil at the circle angle `theta` |
| `joukowski_lift`, `joukowski_lift_f32` | `mux, muy, alpha` | `JoukowskiLift` | Lift coefficient, chord and circulation |
| `joukowski_cp`, `joukowski_cp_f32` | `mux, muy, alpha, theta` | `float` | Surface pressure coefficient at the circle angle `theta` |
| `standard_atmosphere`, `standard_atmosphere_f32` | `h` | `Atmosphere` | Temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s) at the geopotential altitude `h` (m), -5000 to 84852 |
| `geopotential_altitude`, `geopotential_altitude_f32` | `z, r0` | `float` | Geopotential altitude (m) of the geometric altitude `z` (m) for the earth radius `r0` (m) |
| `geometric_altitude`, `geometric_altitude_f32` | `h, r0` | `float` | Geometric altitude (m) of the geopotential altitude `h` (m); the inverse of the line above |
| `pressure_altitude`, `pressure_altitude_f32` | `p` | `float` | Geopotential altitude (m) where the standard pressure is `p` (Pa) |
| `density_altitude`, `density_altitude_f32` | `rho` | `float` | Geopotential altitude (m) where the standard density is `rho` (kg/m^3) |
| `prandtl_glauert`, `prandtl_glauert_f32` | `value, mach` | `float` | Prandtl-Glauert corrected value of an incompressible `value`; `mach` must be below 1 |
| `lifting_line`, `lifting_line_f32` | `aspect_ratio, taper, alpha_root, washout, a0, n` | `LiftingLine` | Lift, induced drag and span efficiency of an unswept wing with `n` terms |
| `elliptic_wing`, `elliptic_wing_f32` | `aspect_ratio, a0, alpha` | `WingLift` | Lift and induced drag of an elliptic wing |
| `naca5_constants`, `naca5_constants_f32` | `design_cl, p` | `Naca5Constants` | Constants of the standard mean line |
| `naca5_camber`, `naca5_camber_f32` | `design_cl, p, x` | `Camber` | Mean line at `x`: ordinate and slope |
| `naca5_surface`, `naca5_surface_f32` | `design_cl, p, t, x, te` | `Surface` | Upper and lower surface point at `x` |
| `naca4_nodes`, `naca4_nodes_f32` | `m, p, t, te, n` | `tuple[Point, ...]` | The `n + 1` nodes of `n` cosine-spaced panels |
| `hess_smith`, `hess_smith_f32` | `nodes, alpha` | `Panel` | Lift, moment and pressure from clockwise nodes |
| `thin_naca4`, `thin_naca4_f32` | `m, p, alpha` | `ThinAirfoil` | Zero-lift angle, lift and moments |
| `thin_naca4_fourier`, `thin_naca4_fourier_f32` | `m, p, n` | `float` | Fourier coefficient `n` of the camber slope |
| `vlm`, `vlm_f32` | `aspect_ratio, taper, sweep, alpha, n` | `WingLift` | Lift and induced drag of a swept wing with `n` strips |
| `thwaites_theta`, `thwaites_theta_f32` | `x, u, nu` | `float` | Momentum thickness at the last station (Thwaites) |
| `thwaites_lambda`, `thwaites_lambda_f32` | `theta, nu, dudx` | `float` | Thwaites pressure-gradient parameter |
| `thwaites_l_cb`, `thwaites_l_cb_f32` | `lam` | `float` | Thwaites shear correlation l |
| `thwaites_h_cb`, `thwaites_h_cb_f32` | `lam` | `float` | Thwaites shape factor H |
| `kp_delta_star_ratio`, `kp_delta_star_ratio_f32` | `lam` | `float` | Displacement thickness ratio of the Kármán-Pohlhausen method |
| `kp_theta_ratio`, `kp_theta_ratio_f32` | `lam` | `float` | Momentum thickness ratio of the Kármán-Pohlhausen method |
| `kp_wall_shear_parameter`, `kp_wall_shear_parameter_f32` | `lam` | `float` | Wall shear parameter of the Kármán-Pohlhausen method |
| `head_h1_cb`, `head_h1_cb_f32` | `h` | `float` | Head shape factor H1 from H |
| `head_entrainment_f_cb`, `head_entrainment_f_cb_f32` | `h1` | `float` | Head entrainment function from H1 |
| `ludwieg_tillmann_cf`, `ludwieg_tillmann_cf_f32` | `h, re_theta` | `float` | Ludwieg-Tillmann skin friction coefficient |

| Result type | Fields |
|---|---|
| `Atmosphere` | `temperature`, `pressure`, `density`, `speed_of_sound` |
| `Camber` | `yc`, `slope` |
| `Surface` | `xu`, `yu`, `xl`, `yl` |
| `ThicknessMax` | `x`, `value` |
| `Point` | `x`, `y` |
| `JoukowskiLift` | `cl`, `chord`, `gamma` |
| `LiftingLine` | `cl`, `cdi`, `e` |
| `WingLift` | `cl`, `cdi` |
| `Naca5Constants` | `m`, `k1` |
| `ThinAirfoil` | `alpha_l0`, `cl`, `cm_le`, `cm_c4` |
| `Panel` | `cl_circulation`, `cl_pressure`, `cm_origin`, `cp` (one value per panel) |

| Other class | Content |
|---|---|
| `TrailingEdge` | `OPEN` (0), `CLOSED` (1) |
| `ErrorKind` | The kinds of the C library, from `OK` (0) to `UNKNOWN_ERROR` (7) |
| `AeroBasicError` | The base class of the calculation errors |
| `InvalidInputError`, `NotFiniteError`, `NotConvergedError`, `SingularError` | The errors of the Rust core |
| `NullPointerError`, `PanicError`, `UnknownError` | Internal errors of the C library |
| `NearLimitWarning` | A `UserWarning`: an input is within two standard deviations of a limit (see the section on inputs with a standard deviation below) |
| `LibraryNotFoundError` | The import of the ctypes layer found no C library |
| `WingMoment` | named tuple | `cl`, `cdi`, `moment` |
| `vlm_general`, `vlm_general_f32` | aspect_ratio, taper, sweep, alpha, strips, rows, options | WingMoment |
| `lifting_line_general`, `lifting_line_general_f32` | aspect_ratio, taper, alpha, a0 | WingMoment |
| `lifting_line_nonlinear`, `lifting_line_nonlinear_f32` | aspect_ratio, taper, alpha, section, damping, tolerance, max_steps | WingMoment |

`__version__` is the version of the crate. `BACKEND` is `"pyo3"` or `"ctypes"`.

## Equal bits

The package computes nothing itself. `python/tests/test_replay.py` replays each fixture row in both layers,
in one thread and in eight threads, and compares the bits, the status and the argument name with the Rust
core. The gate makes the expected lines with the Rust example `wasm/examples/fixture_results.rs`.

## Run from a checkout

```sh
cargo build --release -p ricemath-aero-basic-capi
PYTHONPATH=python python3 python/examples/example.py
```

Without the pyo3 module, the package uses the ctypes layer and the library in `target/release/`.
`RICEMATH_AERO_BASIC_PYO3` can name a folder that holds a built `_native_pyo3` module. The gate uses it.

## Example

[`python/examples/example.py`](../python/examples/example.py) makes the calls of
[`capi/examples/example.c`](../capi/examples/example.c) and prints the same text. The gate compares it.

<!-- expected output of python/examples/example.py -->
```text
version 0.1.2
naca4_thickness t=0.12 x=0.3: 0.0600172663939703
naca5_camber cl=0.3 p=0.15 x=0.25: 0.0165687213739599 -0.0220916284986132
joukowski_lift mu=(0.1,0.1) alpha=0.05: 0.964858691990419 4.03360419291089 1.94592903278954
lifting_line AR=8 taper=0.5 n=4: 0.249543773468314 0.00251420667175845 0.985490953036822
thin_naca4_f32 m=0.02 p=0.4 alpha=0.05: -0.0362547 0.541954 -0.188608 -0.0531195
failed call naca4_thickness t=0: code 257 kind 1 invalid_input position 0
detail field "t" reason "must be finite and greater than 0"
```

The [expanded wing examples](../python/README.md#vlm_general) show the plain calls first, followed by options, units, results and errors. Both Python backends provide all three expanded wing functions in both precisions.

## Standard atmosphere and Prandtl-Glauert

The plain call comes first. `standard_atmosphere(h)` takes the geopotential altitude in m and gives
temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s). An altitude outside
-5000 to 84852 m, or a Mach number of 1 or more in `prandtl_glauert`, raises `InvalidInputError`.
The uncertain-number forms of these six functions do not exist: they take plain numbers only.

```python
import pyrmathaerobasic as aero

air = aero.standard_atmosphere(0.0)
print(round(air.pressure))
print(round(aero.prandtl_glauert(-0.6, 0.6), 6))
```

## Reflexed and 6-series mean lines

The plain calls below return named tuples. Add `_f32` to choose single precision.
All numeric inputs must be finite. Invalid inputs raise `InvalidInputError`;
nonfinite results raise `NotFiniteError`.

| `naca5_reflex_constants`, `naca5_reflex_constants_f32` | designation | Naca5ReflexConstants |
| `naca5_reflex_camber`, `naca5_reflex_camber_f32` | designation, design_cl, x | Camber |
| `naca5_reflex_surface`, `naca5_reflex_surface_f32` | designation, design_cl, t, x, te | Surface |
| `naca6_mean_line`, `naca6_mean_line_f32` | a, design_cl, x | Camber |
| `naca6_mean_line_g_h`, `naca6_mean_line_g_h_f32` | a | Naca6MeanLineGH |
| `naca6_thickness`, `naca6_thickness_f32` | family, t, x | Naca6Thickness |
| `naca6_thickness_max`, `naca6_thickness_max_f32` | family | float |
| `naca6_leading_edge_radius`, `naca6_leading_edge_radius_f32` | family, t | float |
| `naca6_surface`, `naca6_surface_f32` | family, t, a, design_cl, x | Surface |
| `Naca5ReflexConstants` | `m`, `k1`, `k2k1` | dimensionless constants |
| `Naca6MeanLineGH` | `g`, `h` | dimensionless constants |
| `Naca6Thickness` | `y`, `slope` | chord units, dimensionless |

Designation is 221, 231, 241 or 251. Design lift is dimensionless and in (0,2].
For reflexed mean lines x is in [0,1]; for the 6-series x is in (0,1].
Thickness t is in (0,1]; te is 0 (open) or 1 (closed). Coordinates and thickness
use chord units; slopes and a have no units. The 6-series a is in [0,1).
The family is 63, 64, 65 or 66. An unknown family raises `InvalidInputError`.

## Numbers with a standard deviation

The plain calls above do not change. A scalar function also accepts an object with numeric `nominal`
and `std_dev` (and, for correlations, a method `covariance(other)`) in place of a plain number. The
argument order is the same. The result carries the propagated standard deviation, and its nominal
value has the same bits as the plain call.

    import pyrmathaerobasic as aero

    plain = aero.naca4_thickness(0.12, 0.3, aero.TrailingEdge.CLOSED)  # plain call
    tracked = aero.naca4_thickness(t, 0.3, aero.TrailingEdge.CLOSED)  # t has nominal 0.12 and a std_dev

Variance is the sum over i and j of g[i] g[j] u[i] u[j] r[i][j], with identity correlation by default.
Deviations are in the unit of the input; for a temperature difference the deviation is a difference.
Near a limit or seam the call warns with `NearLimitWarning`. An output that a jump makes unreliable
is unavailable, with the reason; if no output is available the call raises the binding error.
Plain calls do not change.
