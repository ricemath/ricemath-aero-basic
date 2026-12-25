# ricemath_aero_basic for Fortran

A Fortran module (`ricemath_aerobasic`) over the C library of `ricemath-aero-basic`. Build the C
library first (`cargo build --release -p ricemath-aero-basic-capi`), then use `fpm` in this folder
(`fortran/run_tests.sh` builds and tests).

## Plain usage

Every function is a subroutine that returns a status code. `out` holds the results; the optional last
argument `field` gets the name of the bad input.

```fortran
use ricemath_aerobasic
real(c_double) :: out(4)
integer(c_int32_t) :: status
character(len=32) :: field

call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                             AEROBASIC_TE_OPEN, out, status, field)
if (status /= RM_AEROBASIC_OK) print *, trim(aerobasic_error_kind_name(status)), ' ', trim(field)
! out = xu, yu, xl, yl
```

A status of zero is success. `aerobasic_kind(status)` is the error kind and `field` is the input at
fault. Functions: `aerobasic_naca4_thickness`, `_camber`, `_surface`, `_thickness_max`,
`aerobasic_naca5_constants`, `_camber`, `_surface`, `aerobasic_naca5_reflex_camber`, `_surface`,
`aerobasic_naca6_mean_line`, `_g_h`, `aerobasic_thin_naca4`, `_fourier`, `aerobasic_joukowski_point`,
`_lift`, `_cp`, `aerobasic_elliptic_wing`, and the wing and panel solvers.

## Standard atmosphere and Prandtl-Glauert

The plain call comes first. Every call ends with `out`, `status` and an optional `field`.

| Call | Inputs | Result |
|---|---|---|
| `aerobasic_standard_atmosphere(h, out, status)` | geopotential altitude `h` in m, -5000 to 84852 | `out(1:4)`: K, Pa, kg/m^3, m/s |
| `aerobasic_geopotential_altitude(z, r0, out, status)` | geometric altitude and earth radius in m | `out`: altitude in m |
| `aerobasic_geometric_altitude(h, r0, out, status)` | geopotential altitude and earth radius in m | `out`: altitude in m |
| `aerobasic_pressure_altitude(p, out, status)` | standard pressure in Pa | `out`: altitude in m |
| `aerobasic_density_altitude(rho, out, status)` | standard density in kg/m^3 | `out`: altitude in m |
| `aerobasic_prandtl_glauert(value, mach, out, status)` | incompressible value, Mach below 1 | `out`: corrected value |

A value out of range gives the kind `RM_AEROBASIC_INVALID_INPUT` and the name of the input in `field`.
These six functions take plain numbers only. The `_f32` C functions are public as `rm_aerobasic_<name>_f32`.

## Measured inputs: paired calls

This section is optional. Use the module `ricemath_aerobasic_uncertain` (it re-exports
`ricemath_aerobasic`) to give a standard deviation to each real input. The name of the procedure is
the same: a plain call and a measured call differ only in the type of the real inputs.

| | Plain call | Measured call |
|---|---|---|
| inputs | `real(c_double)` | `type(measured)` (`value`, `std_dev`; `std_dev = 0` is exact) |
| exact choices (trailing edge, designation, Fourier order) | plain integers | the same plain integers |
| results | `real(c_double) :: out(:)` | `type(measured_result) :: out(:)`, one per output |
| extra | none | optional `corr(:,:)` as the last argument |

```fortran
use ricemath_aerobasic_uncertain
type(measured_result) :: res(4)

call aerobasic_naca4_surface(measured(0.02_c_double, 0.001_c_double), measured(0.4_c_double, 0.02_c_double), &
                             measured(0.12_c_double, 0.005_c_double), measured(0.5_c_double), &
                             AEROBASIC_TE_OPEN, res, status, field)
print *, res(2)%value, res(2)%std_dev, res(2)%gradient(1:res(2)%n_inputs)
```

`res(i)%value` has the same bits as the plain result. `res(i)%gradient` has one entry per measured
input in the plain order. Without `corr` the inputs are independent (identity matrix); a full
symmetric matrix with a unit diagonal gives the full covariance sum. An input with `std_dev = 0` is
exact; when all are exact every deviation is zero. A negative, infinite or not-a-number `std_dev`
returns a status of kind `AEROBASIC_BAD_STD_DEV` with the field `std_dev`; a wrong `corr` returns
`AEROBASIC_BAD_CORRELATION` (or invalid input for a wrong size, field `corr`).

### Note access

A call that returns status zero can still carry a note on each output. Read it from the components
`note_kind` (`AEROBASIC_NOTE_NONE`, `AEROBASIC_NOTE_NEAR_LIMIT`, `AEROBASIC_NOTE_UNAVAILABLE`),
`note_input`, `note_input_name` and `note_reason`, or as text with `aerobasic_note_text(res(i))`:
`none`, `near_limit: <input>` (an input is within two deviations of a limit or seam; the value and
deviation are valid) or `unavailable: <reason>` (the output has no deviation; value, `std_dev` and
gradient are NaN; `aerobasic_available(res(i))` is false). At a corner seam the deviation is the
largest propagated deviation plus the output step and the gradient is the winning one; at a jump the
affected output is unavailable. The call fails (`AEROBASIC_UNAVAILABLE`) only when no output remains.

## Airspeed, temperature, unit, viscosity and correlation functions

The module has one subroutine `aerobasic_<name>(args, out, status, field)` for each of these C
functions: `cas_from_mach`, `cas_from_mach_at_altitude`, `cas_from_tas`, `cas_from_tas_at_altitude`,
`compressibility_ratio`, `dynamic_pressure`, `dynamic_pressure_at_altitude`,
`dynamic_pressure_from_tas`, `dynamic_pressure_gamma`, `eas_from_cas`, `eas_from_cas_at_altitude`,
`eas_from_mach`, `eas_from_tas`, `feet_to_m`, `impact_pressure`, `impact_pressure_at_altitude`,
`impact_pressure_gamma`, `kinematic_viscosity`, `knots_to_ms`, `mach_from_cas`,
`mach_from_cas_at_altitude`, `mach_from_impact_pressure`, `mach_from_impact_pressure_gamma`,
`mach_from_tas`, `reynolds_number`, `reynolds_per_length`, `static_temperature`,
`sutherland_viscosity`, `tas_from_cas`, `tas_from_cas_at_altitude`, `tas_from_eas`, `tas_from_mach`,
`tas_from_mach_at_altitude`, `total_temperature`, `thwaites_h_cb`, `thwaites_l_cb`, `head_h1_cb` and
`head_entrainment_f_cb`. The arguments are those of the C header, in SI units, and `out` is one
`real(c_double)`. The four correlation functions `thwaites_h_cb`, `thwaites_l_cb`, `head_h1_cb` and
`head_entrainment_f_cb` have a measured form in the module `ricemath_aerobasic_uncertain`. The raw
forms are `rm_aerobasic_<name>` and `rm_aerobasic_<name>_f32`. A bad input gives status kind invalid
input and names the input in `field`. The test `test/airspeed.f90` replays
`tests/fixtures/airspeed.tsv` and `tests/fixtures/x38_boundary_layer.tsv`. The test
`test/coverage.f90` reads the C header and fails, with the function name, when a function is not in
the module. The only exception is `error_kind`, which the module gives as `aerobasic_kind`.

## Boundary layer functions

`aerobasic_kp_delta_star_ratio(lambda, out, status, field)`, `aerobasic_kp_theta_ratio`,
`aerobasic_kp_wall_shear_parameter`, `aerobasic_ludwieg_tillmann_cf(h, re_theta, out, status, field)`,
`aerobasic_thwaites_lambda(theta, nu, dudx, out, status, field)` and
`aerobasic_thwaites_theta(x, u, nu, out, status, field)`. Here `out` is one `real(c_double)`. All have
the measured form (module `ricemath_aerobasic_uncertain`, `out` is a `measured_result(:)` of size 1)
except `aerobasic_thwaites_theta`, because its input is a list of stations. The `f32` forms of the
raw interfaces are `rm_aerobasic_<name>_f32`. Units, errors and one example for each are in
`docs/pages/functions.md`. A bad input gives status kind invalid input and names the input in `field`.

```fortran
call aerobasic_kp_theta_ratio(0.0_c_double, out, status)   ! out = 1.17460E-01, status = 0
call aerobasic_kp_theta_ratio(12.5_c_double, out, status, field)
! status kind is invalid input, field = 'lambda'
```

`fortran/run_tests.sh` builds and runs all the tests; `tools/gate.sh` runs it and stops when `fpm` or
`gfortran` is missing. `test/boundary.f90` compares the six functions with `tests/data/plain_api.txt`
and `tests/fixtures/x38_boundary_layer.tsv`; `test/uncertain.f90` compares the measured forms with
`tests/data/uncertain_reference.tsv`.

## Plain calls do not change

The measured form is an addition. A plain call keeps its arguments, types, errors, return values,
bits and speed; every plain procedure is a specific procedure of the same-name generic, and the
library needs no new dependency.
