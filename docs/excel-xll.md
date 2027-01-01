# Excel XLL

## Number types

The C forms ending in `_ratio` and `_i64` are not exposed here: the forms of this language come with its own task. This applies only when the C header also declares the plain function.

## Install

The XLL supports **64-bit Excel for Windows only**. It is not signed and is
not published. It calls the double precision C library locally. The models cover
incompressible potential flow and integral boundary-layer estimates; they do not predict
stall or compressibility.

### Build

Build the C static library with:

```sh
cargo build --offline --locked -j 2 --release --target x86_64-pc-windows-gnu -p ricemath-aero-basic-capi
```

Link `excel-xll/src/xll.c` against that library and the Rust native
system libraries with MinGW GCC, `-shared -static-libgcc`.
The output is `target/xll/ricemath_aerobasic.xll`; the console test is
`target/xll/harness.exe`. There is no signing step or certificate placeholder.

### Install and unblock

The add-in is **never code-signed**. It is not signed now
and signing is not part of a future build step.

1. Copy `ricemath_aerobasic.xll` to a trusted folder that you control on Windows.
2. For a downloaded file, right-click the XLL, choose **Properties**, tick
   **Unblock**, and select **Apply**, then **OK**. If Unblock is absent, Windows
   may already regard the file as local. Do this before adding the XLL to Excel.
3. Open 64-bit Excel. Choose **File > Options > Add-ins**. At **Manage**, select
   **Excel Add-ins**, then **Go > Browse**. Select the XLL and enable its checkbox.
4. Enter `=AEROBASIC.NACA4_THICKNESS(0.12,0.3,0)` to check that Excel loads it.

Windows SmartScreen or Excel may warn about an unsigned add-in. Verify the file's
origin before enabling it. Organization policy can still block unsigned add-ins;
ask the administrator if Unblock does not permit loading.

## Which route

Use the Office.js add-in where it is available on Excel for the web, Mac and
Windows. Use the XLL for Windows desktop Excel when you want local calculations
with no web server. It is intended to be faster on large sheets by avoiding the
JavaScript/WebAssembly boundary; no speed benchmark is claimed here.
Both routes use the same names, `AEROBASIC.<ID>`, so **load only one**.

## Functions

`=AEROBASIC.VERSION()` returns the version text of the linked C library. It takes no arguments.

All 77 plain registered UDFs are listed below. Enter a formula with a leading `=`.
Arguments are in call order. `1` means dimensionless, `rad` means radians,
`rad⁻¹` means per radian, and counts have no physical unit.
Airfoil coordinates use a chord of 1. Joukowski coordinates and offsets use the
map's length scale (`z = zeta + 1/zeta`); its chord is not 1. Free-stream speed is 1.
The C column links to the double precision export described in [the C API](c-api.md).

| Excel name | Arguments with units | C function |
| --- | --- | --- |
| `AEROBASIC.VERSION` | none; returns version text | `rm_aerobasic_version` |
| `AEROBASIC.SOLVE_DENSE` | `a` augmented range (caller equation units), `n` count | `rm_aerobasic_solve_dense` |
| `AEROBASIC.NACA4_THICKNESS` | `t` (1), `x` (chord), `te` enum | `rm_aerobasic_naca4_thickness` |
| `AEROBASIC.NACA4_CAMBER` | `m` (1), `p`, `x` (chord) | `rm_aerobasic_naca4_camber` |
| `AEROBASIC.NACA4_SURFACE` | `m` (1), `p` (chord), `t` (1), `x` (chord), `te` enum | `rm_aerobasic_naca4_surface` |
| `AEROBASIC.NACA4_THICKNESS_MAX` | `t` (1), `te` enum | `rm_aerobasic_naca4_thickness_max` |
| `AEROBASIC.JOUKOWSKI_POINT` | `mux`, `muy` (map length), `theta` (rad) | `rm_aerobasic_joukowski_point` |
| `AEROBASIC.JOUKOWSKI_LIFT` | `mux`, `muy` (map length), `alpha` (rad) | `rm_aerobasic_joukowski_lift` |
| `AEROBASIC.JOUKOWSKI_CP` | `mux`, `muy` (map length), `alpha`, `theta` (rad) | `rm_aerobasic_joukowski_cp` |
| `AEROBASIC.LIFTING_LINE` | `aspect_ratio`, `taper` (1), `alpha_root`, `washout` (rad), `a0` (rad⁻¹), `n`, `work` counts | `rm_aerobasic_lifting_line` |
| `AEROBASIC.ELLIPTIC_WING` | `aspect_ratio` (1), `a0` (rad⁻¹), `alpha` (rad) | `rm_aerobasic_elliptic_wing` |
| `AEROBASIC.NACA5_CONSTANTS` | `design_cl` (1), `p` (chord) | `rm_aerobasic_naca5_constants` |
| `AEROBASIC.NACA5_CAMBER` | `design_cl` (1), `p`, `x` (chord) | `rm_aerobasic_naca5_camber` |
| `AEROBASIC.NACA5_SURFACE` | `design_cl` (1), `p` (chord), `t` (1), `x` (chord), `te` enum | `rm_aerobasic_naca5_surface` |
| `AEROBASIC.NACA4_NODES` | `m` (1), `p` (chord), `t` (1), `te` enum, `out` point count | `rm_aerobasic_naca4_nodes` |
| `AEROBASIC.HESS_SMITH` | `nodes` numeric range (chord), `alpha` (rad), `work`, `cp` counts | `rm_aerobasic_hess_smith` |
| `AEROBASIC.THIN_NACA4` | `m` (1), `p` (chord), `alpha` (rad) | `rm_aerobasic_thin_naca4` |
| `AEROBASIC.THIN_NACA4_FOURIER` | `m` (1), `p` (chord), `n` Fourier order | `rm_aerobasic_thin_naca4_fourier` |
| `AEROBASIC.VLM` | `aspect_ratio`, `taper` (1), `sweep`, `alpha` (rad), `n`, `work` counts | `rm_aerobasic_vlm` |
| `AEROBASIC.NACA5_REFLEX_CONSTANTS` | `designation` whole number (for example 221) | `rm_aerobasic_naca5_reflex_constants` |
| `AEROBASIC.NACA5_REFLEX_CAMBER` | `designation`, `design_cl` (1), `x` (chord) | `rm_aerobasic_naca5_reflex_camber` |
| `AEROBASIC.NACA5_REFLEX_SURFACE` | `designation`, `design_cl` (1), `t` (1), `x` (chord), `te` enum | `rm_aerobasic_naca5_reflex_surface` |
| `AEROBASIC.NACA6_MEAN_LINE` | `a` (chord), `design_cl` (1), `x` (chord) | `rm_aerobasic_naca6_mean_line` |
| `AEROBASIC.NACA6_MEAN_LINE_G_H` | `a` (chord) | `rm_aerobasic_naca6_mean_line_g_h` |
| `AEROBASIC.NACA6_THICKNESS` | `family` (63, 64, 65 or 66), `t` (1), `x` (chord) | `rm_aerobasic_naca6_thickness` |
| `AEROBASIC.NACA6_THICKNESS_MAX` | `family` (63, 64, 65 or 66) | `rm_aerobasic_naca6_thickness_max` |
| `AEROBASIC.NACA6_LEADING_EDGE_RADIUS` | `family` (63, 64, 65 or 66), `t` (1) | `rm_aerobasic_naca6_leading_edge_radius` |
| `AEROBASIC.NACA6_SURFACE` | `family` (63, 64, 65 or 66), `t` (1), `a` (chord), `design_cl` (1), `x` (chord) | `rm_aerobasic_naca6_surface` |
| `AEROBASIC.LIFTING_LINE_GENERAL` | `aspect_ratio`, `taper` (1), `alpha` range (rad), `a0` (rad⁻¹), `work` count | `rm_aerobasic_lifting_line_general` |
| `AEROBASIC.LIFTING_LINE_NONLINEAR` | `aspect_ratio`, `taper` (1), `alpha` range (rad), `slope` (rad⁻¹), `beta` (rad⁻²), `damping`, `tolerance`, `max_steps`, `work` count | `rm_aerobasic_lifting_line_nonlinear` |
| `AEROBASIC.VLM_GENERAL` | `aspect_ratio`, `taper` (1), `sweep`, `alpha`, `dihedral` (rad), `strips` (even), `rows`, `spacing` enum, `camber_slope` range or empty, `moment_ref` x,z (chord) or empty, `work` count | `rm_aerobasic_vlm_general` |
| `AEROBASIC.THWAITES_THETA` | `x, u, nu` (length, speed, viscosity) | `rm_aerobasic_thwaites_theta` |
| `AEROBASIC.THWAITES_LAMBDA` | `theta, nu, dudx` (boundary-layer units) | `rm_aerobasic_thwaites_lambda` |
| `AEROBASIC.THWAITES_L_CB` | `lambda` (boundary-layer units) | `rm_aerobasic_thwaites_l_cb` |
| `AEROBASIC.THWAITES_H_CB` | `lambda` (boundary-layer units) | `rm_aerobasic_thwaites_h_cb` |
| `AEROBASIC.KP_DELTA_STAR_RATIO` | `lambda` (boundary-layer units) | `rm_aerobasic_kp_delta_star_ratio` |
| `AEROBASIC.KP_THETA_RATIO` | `lambda` (boundary-layer units) | `rm_aerobasic_kp_theta_ratio` |
| `AEROBASIC.KP_WALL_SHEAR_PARAMETER` | `lambda` (boundary-layer units) | `rm_aerobasic_kp_wall_shear_parameter` |
| `AEROBASIC.HEAD_H1_CB` | `h` (boundary-layer units) | `rm_aerobasic_head_h1_cb` |
| `AEROBASIC.HEAD_ENTRAINMENT_F_CB` | `h1` (boundary-layer units) | `rm_aerobasic_head_entrainment_f_cb` |
| `AEROBASIC.LUDWIEG_TILLMANN_CF` | `h, re_theta` (boundary-layer units) | `rm_aerobasic_ludwieg_tillmann_cf` |
| `AEROBASIC.CAS_FROM_MACH` | mach dimensionless, static_pressure in Pa | `rm_aerobasic_cas_from_mach` |
| `AEROBASIC.CAS_FROM_MACH_AT_ALTITUDE` | mach dimensionless, altitude geopotential in m | `rm_aerobasic_cas_from_mach_at_altitude` |
| `AEROBASIC.CAS_FROM_TAS` | tas true air speed in m/s, static_pressure in Pa, temperature in K | `rm_aerobasic_cas_from_tas` |
| `AEROBASIC.CAS_FROM_TAS_AT_ALTITUDE` | tas true air speed in m/s, altitude geopotential in m | `rm_aerobasic_cas_from_tas_at_altitude` |
| `AEROBASIC.COMPRESSIBILITY_RATIO` | mach dimensionless | `rm_aerobasic_compressibility_ratio` |
| `AEROBASIC.DENSITY_ALTITUDE` | rho air density in kg/m^3 | `rm_aerobasic_density_altitude` |
| `AEROBASIC.DYNAMIC_PRESSURE` | mach dimensionless, static_pressure in Pa | `rm_aerobasic_dynamic_pressure` |
| `AEROBASIC.DYNAMIC_PRESSURE_AT_ALTITUDE` | mach dimensionless, altitude geopotential in m | `rm_aerobasic_dynamic_pressure_at_altitude` |
| `AEROBASIC.DYNAMIC_PRESSURE_FROM_TAS` | tas true air speed in m/s, density in kg/m^3 | `rm_aerobasic_dynamic_pressure_from_tas` |
| `AEROBASIC.DYNAMIC_PRESSURE_GAMMA` | mach dimensionless, static_pressure in Pa, gamma dimensionless | `rm_aerobasic_dynamic_pressure_gamma` |
| `AEROBASIC.EAS_FROM_CAS` | cas calibrated air speed in m/s, static_pressure in Pa | `rm_aerobasic_eas_from_cas` |
| `AEROBASIC.EAS_FROM_CAS_AT_ALTITUDE` | cas in m/s, altitude geopotential in m | `rm_aerobasic_eas_from_cas_at_altitude` |
| `AEROBASIC.EAS_FROM_MACH` | mach dimensionless, static_pressure in Pa | `rm_aerobasic_eas_from_mach` |
| `AEROBASIC.EAS_FROM_TAS` | tas true air speed in m/s, density in kg/m^3 | `rm_aerobasic_eas_from_tas` |
| `AEROBASIC.FEET_TO_M` | feet length in ft | `rm_aerobasic_feet_to_m` |
| `AEROBASIC.GEOMETRIC_ALTITUDE` | h geopotential altitude in m, r0 earth radius in m | `rm_aerobasic_geometric_altitude` |
| `AEROBASIC.GEOPOTENTIAL_ALTITUDE` | z geometric altitude in m, r0 earth radius in m | `rm_aerobasic_geopotential_altitude` |
| `AEROBASIC.IMPACT_PRESSURE` | mach dimensionless, static_pressure in Pa | `rm_aerobasic_impact_pressure` |
| `AEROBASIC.IMPACT_PRESSURE_AT_ALTITUDE` | mach dimensionless, altitude geopotential in m | `rm_aerobasic_impact_pressure_at_altitude` |
| `AEROBASIC.IMPACT_PRESSURE_GAMMA` | mach dimensionless, static_pressure in Pa, gamma dimensionless | `rm_aerobasic_impact_pressure_gamma` |
| `AEROBASIC.KINEMATIC_VISCOSITY` | mu dynamic viscosity in Pa s, density in kg/m^3 | `rm_aerobasic_kinematic_viscosity` |
| `AEROBASIC.KNOTS_TO_MS` | knots speed in kn | `rm_aerobasic_knots_to_ms` |
| `AEROBASIC.MACH_FROM_CAS` | cas calibrated air speed in m/s, static_pressure in Pa | `rm_aerobasic_mach_from_cas` |
| `AEROBASIC.MACH_FROM_CAS_AT_ALTITUDE` | cas in m/s, altitude geopotential in m | `rm_aerobasic_mach_from_cas_at_altitude` |
| `AEROBASIC.MACH_FROM_IMPACT_PRESSURE` | qc impact pressure in Pa, static_pressure in Pa | `rm_aerobasic_mach_from_impact_pressure` |
| `AEROBASIC.MACH_FROM_IMPACT_PRESSURE_GAMMA` | qc in Pa, static_pressure in Pa, gamma dimensionless | `rm_aerobasic_mach_from_impact_pressure_gamma` |
| `AEROBASIC.MACH_FROM_TAS` | tas true air speed in m/s, temperature in K | `rm_aerobasic_mach_from_tas` |
| `AEROBASIC.PRANDTL_GLAUERT` | value incompressible coefficient, mach dimensionless, below 1 | `rm_aerobasic_prandtl_glauert` |
| `AEROBASIC.PRESSURE_ALTITUDE` | p pressure in Pa | `rm_aerobasic_pressure_altitude` |
| `AEROBASIC.REYNOLDS_NUMBER` | density in kg/m^3, speed in m/s, length in m, mu dynamic viscosity in Pa s | `rm_aerobasic_reynolds_number` |
| `AEROBASIC.REYNOLDS_PER_LENGTH` | mach dimensionless, static_pressure in Pa, temperature in K, mu dynamic viscosity in Pa s | `rm_aerobasic_reynolds_per_length` |
| `AEROBASIC.STANDARD_ATMOSPHERE` | h geopotential altitude in m | `rm_aerobasic_standard_atmosphere` |
| `AEROBASIC.STATIC_TEMPERATURE` | total_temperature in K, mach dimensionless, recovery_factor dimensionless | `rm_aerobasic_static_temperature` |
| `AEROBASIC.SUTHERLAND_VISCOSITY` | t temperature in K, mu_ref in Pa s at t_ref, t_ref in K, s Sutherland constant in K | `rm_aerobasic_sutherland_viscosity` |
| `AEROBASIC.TAS_FROM_CAS` | cas calibrated air speed in m/s, static_pressure in Pa, temperature in K | `rm_aerobasic_tas_from_cas` |
| `AEROBASIC.TAS_FROM_CAS_AT_ALTITUDE` | cas in m/s, altitude geopotential in m | `rm_aerobasic_tas_from_cas_at_altitude` |
| `AEROBASIC.TAS_FROM_EAS` | eas equivalent air speed in m/s, density in kg/m^3 | `rm_aerobasic_tas_from_eas` |
| `AEROBASIC.TAS_FROM_MACH` | mach dimensionless, temperature in K | `rm_aerobasic_tas_from_mach` |
| `AEROBASIC.TAS_FROM_MACH_AT_ALTITUDE` | mach dimensionless, altitude geopotential in m | `rm_aerobasic_tas_from_mach_at_altitude` |
| `AEROBASIC.TOTAL_TEMPERATURE` | static_temperature in K, mach dimensionless, recovery_factor dimensionless | `rm_aerobasic_total_temperature` |

The trailing-edge enum is numeric: `te = 0` is open, `te = 1` is closed.
There are no other input enums. Scalar arguments are Excel numbers.
Counts must be whole numbers, at most 2^53 (Fourier order must also fit uint32).
The [C API](c-api.md) gives the domain limits for each calculation.

Scalar results are half thickness, pressure coefficient and Fourier coefficient.
Other results spill horizontally, except `SOLVE_DENSE`, which returns a column.
Keep the spill area empty. Result order is:

- `NACA4_CAMBER`, `NACA5_CAMBER`: height (chord), slope (1).
- `NACA4_SURFACE`, `NACA5_SURFACE`: upper x, upper y, lower x, lower y (chord).
- `NACA4_THICKNESS_MAX`: x, half thickness (chord).
- `JOUKOWSKI_POINT`: x, y (map length).
- `JOUKOWSKI_LIFT`: lift coefficient (1), chord (map length), clockwise circulation (map length × unit speed).
- `LIFTING_LINE`: CL, CDi, span efficiency (all 1).
- `ELLIPTIC_WING`, `VLM`: CL, CDi (all 1).
- `NACA5_CONSTANTS`: m, k1 (all 1; m here is the mean-line breakpoint).
- `NACA4_NODES`: consecutive x, y pairs (chord), from the lower trailing edge
  through the leading edge to the upper trailing edge.
- `HESS_SMITH`: circulation lift, pressure lift, moment about origin, then
  pressure coefficient per panel (all 1).
- `THIN_NACA4`: zero-lift angle (rad), cl, leading-edge moment, quarter-chord moment (all 1).

`SOLVE_DENSE(a,n)` needs an n by n+1 numeric range, with the right-hand side in
its last column, and n from 1 to 128. The solution uses the unknowns' units.
`LIFTING_LINE` and `VLM` need `work >= n*(n+1)` values. `work` is a count;
the XLL provides the actual scratch storage, limited to 16512 values.
`NACA4_NODES` takes an odd point count `out` from 5 to 63 and returns `2*out` cells.
`HESS_SMITH` reads numeric nodes row by row as x,y pairs, at most 128 points;
use clockwise ordering and a closed outline. For P points, supply `work >= P*(P+1)`
and `cp = P-1`. Its result has `3+cp` cells, limited to 128 (so P is at most 126
for a successful result). To use `NACA4_NODES` output, pass its whole spilled row
as the nodes range. Ranges must contain numbers, without blanks, text or error cells.

The airspeed, atmosphere and viscosity functions (`AEROBASIC.CAS_FROM_MACH` to
`AEROBASIC.TOTAL_TEMPERATURE`, 40 names) are plain UDFs. Four of them have a `_U` form (see below); the rest have none, because the
C library has no measured form of them. `AEROBASIC.STANDARD_ATMOSPHERE` gives one row of
temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s).

## Errors

`#NUM!` means an invalid numeric input, a non-finite value, a convergence failure
or a singular system. It also covers fractional or unrepresentable enum/count
arguments, including integer counts above 2^53.
`#VALUE!` means a range cannot be coerced to numbers, its shape is wrong, storage
limits are exceeded, or a C ABI buffer/pointer contract fails.
The XLL maps C errors to these cells; it does not expose the C error detail record.

## The declarations

`excel-xll/src/xll_abi.h` contains our own interoperability declarations from the
public Excel C API reference, as recorded in [PROVENANCE.md](../PROVENANCE.md).
No Microsoft SDK file is in the tree or fetched by the build, and no SDK header,
sample code or documentation text was copied. These declarations are project
text under the repository's MIT OR Apache-2.0 licence, not a redistributed SDK.
No additional source text was read for this document.
Compile-time size checks pin `XLOPER12` to 32 bytes, the type field to offset 24
and the UTF-16 code unit to 2 bytes. The harness independently checks layout
and callback constants and verifies registration through its Excel callback double.

## Uncertainty (optional)

Existing formulas do not change. A function with the suffix `_U` takes the same
inputs in the same order, then one standard deviation for each input in the same
order. The same name cannot work, because a cell holds one number.
The result is a row for each output: value, std_dev, note. The value has the bits
of the plain result. The note cell is empty, or has `near_limit: <input>` as text.
An unavailable output has `#N/A` in the first two cells and the reason in the note
cell. An empty standard deviation cell counts as 0. A refused call shows the error
that the add-in uses for bad input. Enum and count inputs (`te`, `n`,
`designation`) are exact and have no standard deviation.

| Plain | With standard deviations |
| --- | --- |
| `=AEROBASIC.NACA4_THICKNESS(0.12,0.3,0)` | `=AEROBASIC.NACA4_THICKNESS_U(0.12,0.3,0,0.001,0)` |

| Excel name | Arguments | C function |
| --- | --- | --- |
| `AEROBASIC.NACA4_THICKNESS_U` | `t, x, te, sd_t, sd_x` | `rm_aero_basic_naca4_thickness_u` |
| `AEROBASIC.NACA4_CAMBER_U` | `m, p, x, sd_m, sd_p, sd_x` | `rm_aero_basic_naca4_camber_u` |
| `AEROBASIC.NACA4_SURFACE_U` | `m, p, t, x, te, sd_m, sd_p, sd_t, sd_x` | `rm_aero_basic_naca4_surface_u` |
| `AEROBASIC.NACA4_THICKNESS_MAX_U` | `t, te, sd_t` | `rm_aero_basic_naca4_thickness_max_u` |
| `AEROBASIC.JOUKOWSKI_POINT_U` | `mux, muy, theta, sd_mux, sd_muy, sd_theta` | `rm_aero_basic_joukowski_point_u` |
| `AEROBASIC.JOUKOWSKI_LIFT_U` | `mux, muy, alpha, sd_mux, sd_muy, sd_alpha` | `rm_aero_basic_joukowski_lift_u` |
| `AEROBASIC.JOUKOWSKI_CP_U` | `mux, muy, alpha, theta, sd_mux, sd_muy, sd_alpha, sd_theta` | `rm_aero_basic_joukowski_cp_u` |
| `AEROBASIC.ELLIPTIC_WING_U` | `aspect_ratio, a0, alpha, sd_aspect_ratio, sd_a0, sd_alpha` | `rm_aero_basic_elliptic_wing_u` |
| `AEROBASIC.NACA5_CONSTANTS_U` | `design_cl, p, sd_design_cl, sd_p` | `rm_aero_basic_naca5_constants_u` |
| `AEROBASIC.NACA5_CAMBER_U` | `design_cl, p, x, sd_design_cl, sd_p, sd_x` | `rm_aero_basic_naca5_camber_u` |
| `AEROBASIC.NACA5_SURFACE_U` | `design_cl, p, t, x, te, sd_design_cl, sd_p, sd_t, sd_x` | `rm_aero_basic_naca5_surface_u` |
| `AEROBASIC.THIN_NACA4_U` | `m, p, alpha, sd_m, sd_p, sd_alpha` | `rm_aero_basic_thin_naca4_u` |
| `AEROBASIC.THIN_NACA4_FOURIER_U` | `m, p, n, sd_m, sd_p` | `rm_aero_basic_thin_naca4_fourier_u` |
| `AEROBASIC.THWAITES_LAMBDA_U` | `theta, nu, dudx, sd_theta, sd_nu, sd_dudx` | `rm_aero_basic_thwaites_lambda_u` |
| `AEROBASIC.THWAITES_L_CB_U` | `lambda, sd_lambda` | `rm_aero_basic_thwaites_l_cb_u` |
| `AEROBASIC.THWAITES_H_CB_U` | `lambda, sd_lambda` | `rm_aero_basic_thwaites_h_cb_u` |
| `AEROBASIC.KP_DELTA_STAR_RATIO_U` | `lambda, sd_lambda` | `rm_aero_basic_kp_delta_star_ratio_u` |
| `AEROBASIC.KP_THETA_RATIO_U` | `lambda, sd_lambda` | `rm_aero_basic_kp_theta_ratio_u` |
| `AEROBASIC.KP_WALL_SHEAR_PARAMETER_U` | `lambda, sd_lambda` | `rm_aero_basic_kp_wall_shear_parameter_u` |
| `AEROBASIC.HEAD_H1_CB_U` | `h, sd_h` | `rm_aero_basic_head_h1_cb_u` |
| `AEROBASIC.HEAD_ENTRAINMENT_F_CB_U` | `h1, sd_h1` | `rm_aero_basic_head_entrainment_f_cb_u` |
| `AEROBASIC.LUDWIEG_TILLMANN_CF_U` | `h, re_theta, sd_h, sd_re_theta` | `rm_aero_basic_ludwieg_tillmann_cf_u` |
| `AEROBASIC.NACA5_REFLEX_CAMBER_U` | `designation, design_cl, x, sd_design_cl, sd_x` | `rm_aero_basic_naca5_reflex_camber_u` |
| `AEROBASIC.NACA5_REFLEX_SURFACE_U` | `designation, design_cl, t, x, te, sd_design_cl, sd_t, sd_x` | `rm_aero_basic_naca5_reflex_surface_u` |
| `AEROBASIC.NACA6_MEAN_LINE_U` | `a, design_cl, x, sd_a, sd_design_cl, sd_x` | `rm_aero_basic_naca6_mean_line_u` |
| `AEROBASIC.NACA6_MEAN_LINE_G_H_U` | `a, sd_a` | `rm_aero_basic_naca6_mean_line_g_h_u` |
| `AEROBASIC.MACH_FROM_IMPACT_PRESSURE_U` | `qc, static_pressure, sd_qc, sd_static_pressure` | `rm_aero_basic_mach_from_impact_pressure_u` |
| `AEROBASIC.CAS_FROM_MACH_U` | `mach, static_pressure, sd_mach, sd_static_pressure` | `rm_aero_basic_cas_from_mach_u` |
| `AEROBASIC.TAS_FROM_CAS_U` | `cas, static_pressure, temperature, sd_cas, sd_static_pressure, sd_temperature` | `rm_aero_basic_tas_from_cas_u` |
| `AEROBASIC.TOTAL_TEMPERATURE_U` | `static_temperature, mach, recovery_factor, sd_static_temperature, sd_mach, sd_recovery_factor` | `rm_aero_basic_total_temperature_u` |

## Example

These are three scalar results from different modules and one invalid-thickness
case. The harness prints numeric values with 12 significant digits (`%.12g`).
Use a leading `=` in Excel; locales that use semicolons need that separator in
place of commas. The block is checked from the repository root.

<!-- expected output of the XLL harness example -->
```text
AEROBASIC.NACA4_THICKNESS(0.12,0.3,0) = 0.060017266394
AEROBASIC.JOUKOWSKI_CP(0.1,0,0,0.05) = 0.173104376021
AEROBASIC.THIN_NACA4_FOURIER(0.02,0.4,1) = 0.0814951416009
AEROBASIC.NACA4_THICKNESS(-0.12,0.3,0) = #NUM!
```

## Technical notes

### Build with the gate

From the repository root on the gate's Linux cross-build host, run:

```sh
nice -n 10 tools/gate.sh
```

The gate requires its full tool set, including mingw-w64
(`x86_64-w64-mingw32-gcc`), the Rust `x86_64-pc-windows-gnu` target, clang-tidy,
cppcheck and Wine. Missing tools or targets fail the gate.

A successful gate exits 0 and ends with `GATE GREEN`.

### Lint and tests

The gate uses GCC `-std=c11 -O2 -Wall -Wextra -Wpedantic -Werror` and
`-Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes
-Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla`.
It runs clang-tidy with `excel-xll/.clang-tidy`, warnings as errors, and cppcheck
with `--enable=warning,style,performance,portability --error-exitcode=1
--inline-suppr --std=c11 --platform=win64`.
Exceptions use `// NOLINT(<check>): <reason>` or
`// cppcheck-suppress <id> ; <reason>`. An include-specific next-line annotation
is counted per included `.c` file in `tools/lint/baseline.txt`.
The replay and document checks share the harness unit so the existing gate
compiles and lints them along with `harness.c`.

The Wine harness checks all 18 registrations, bit equality with C exports,
input errors, coercion and fixture replay. It skips f32 rows (Excel uses double)
and exactly those fixture rows whose integer count exceeds 2^53, with a separate
boundary/error test for that rule. It reads generated reference results, not logs.
`excel-xll/tests/docs.c` calls exported UDFs for the example, compares the text
block in the Example section exactly, checks every registered Excel id has a table row, and prints
the first differing example line. A negative test supplies a changed line in a
memory and verifies rejection.

The gate uses the Wine prefix `target/xll/wine`, `WINEDEBUG=-all`, and
`WINEDLLOVERRIDES="mscoree,mshtml="`. It sets `TMPDIR` and `XDG_RUNTIME_DIR` to
`target/xll/tmp`. After building, its harness command from the repository root is:

```sh
TMPDIR="$PWD/target/xll/tmp" XDG_RUNTIME_DIR="$PWD/target/xll/tmp" \
  WINEPREFIX="$PWD/target/xll/wine" WINEDEBUG=-all \
  WINEDLLOVERRIDES="mscoree,mshtml=" \
  wine target/xll/harness.exe target/xll/ricemath_aerobasic.xll target/xll/fixture_results.tsv tests/fixtures
```

A coverage test of the harness reads the C header and fails when a function is not in the XLL.
