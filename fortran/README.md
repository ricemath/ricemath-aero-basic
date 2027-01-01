# ricemath_aero_basic for Fortran

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

A Fortran module (`ricemath_aerobasic`) over the C library of `ricemath-aero-basic`. Build the C
library first (`cargo build --release -p ricemath-aero-basic-capi`), then use `fpm` in this folder
(`fortran/run_tests.sh` builds and tests).

## Number types

The C forms ending in `_ratio` and `_i64` are not exposed here: the forms of this language come with its own task. This applies only when the C header also declares the plain function.

## Example

This complete program uses the module, calls two functions and reads one error. The file is
`fortran/example/quickstart.f90`; the test `tests/fortran_readme_example.rs` compiles this copy and
checks that its output is the block below.

```fortran
program quickstart
  use, intrinsic :: iso_c_binding
  use ricemath_aerobasic
  implicit none

  real(c_double) :: out(4), one(1)
  integer(c_int32_t) :: status
  character(len=32) :: field

  ! One point on the top and the bottom surface of a NACA 2412 airfoil, at x = 0.5 of the chord.
  call aerobasic_naca4_surface(0.02_c_double, 0.4_c_double, 0.12_c_double, 0.5_c_double, &
                               AEROBASIC_TE_OPEN, out, status)
  write (*, '(4f10.6)') out

  ! A thickness of 1.5 is too large: read the status and the name of the bad input.
  call aerobasic_naca4_thickness(1.5_c_double, 0.3_c_double, AEROBASIC_TE_OPEN, one, status, field)
  write (*, '(a,i0)') 'status: ', status
  write (*, '(2a)') 'kind: ', aerobasic_error_kind_name(status)
  write (*, '(2a)') 'bad input: ', trim(field)
end program quickstart
```

Output:

```text
  0.500588  0.072381  0.499412 -0.033493
status: 257
kind: invalid_input
bad input: t
```

Build the C library, then compile and run the program from the folder that holds `quickstart.f90`
(the module source is `fortran/src/ricemath_aerobasic.f90`):

```bash
gfortran -std=f2018 -c fortran/src/ricemath_aerobasic.f90 -o ricemath_aerobasic.o
gfortran -std=f2018 quickstart.f90 ricemath_aerobasic.o target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o quickstart
./quickstart
```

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
`aerobasic_naca6_mean_line`, `_g_h`, `aerobasic_naca6_thickness`, `_thickness_max`,
`_leading_edge_radius`, `_surface`, `aerobasic_thin_naca4`, `_fourier`, `aerobasic_joukowski_point`,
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

## Plain calls do not change

The measured form is an addition. A plain call keeps its arguments, types, errors, return values,
bits and speed; every plain procedure is a specific procedure of the same-name generic, and the
library needs no new dependency.

The sections below describe the functions that this package has and that the sections above do not cover. The words after "In plain words" are the same as in [docs/pages/functions.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

### `aerobasic_naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `call aerobasic_naca4_thickness(t, x, te, out, status[, field])`

**Inputs:** - `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1. - `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1. - `te`: `TrailingEdge::Open` keeps a small thickness at the back edge. `TrailingEdge::Closed` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**Errors:** `t` or `x` is not a finite number or is out of range.

**Method:** It uses the polynomial that defines the NACA thickness.

### `aerobasic_naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `call aerobasic_naca4_camber(m, p, x, out, status[, field])`

**Inputs:** - `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412. - `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0. - `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

**Method:** It uses two parabolas that join at the place of the largest camber.

### `aerobasic_naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `call aerobasic_naca4_surface(m, p, t, x, te, out, status[, field])`

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5. - `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. - `t`: full thickness, fraction of the chord, above 0 and at most 1. - `x`: place on the mean line, from 0 to 1. - `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** `m`, `p`, `t` or `x` is not a finite number or is out of range.

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `aerobasic_naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `call aerobasic_naca4_thickness_max(t, te, out, status[, field])`

**Inputs:** - `t`: full thickness, fraction of the chord, above 0 and at most 1. - `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**Errors:** `t` is not a finite number or is out of range.

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `aerobasic_naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `call aerobasic_naca5_constants(design_cl, p, out, status[, field])`

**Inputs:** - `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2. - `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `aerobasic_naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `call aerobasic_naca5_camber(design_cl, p, x, out, status[, field])`

**Inputs:** - `design_cl`: design lift coefficient, above 0 and at most 2. - `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4. - `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses the two cubic parts of the standard mean line.

### `aerobasic_naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `call aerobasic_naca5_surface(design_cl, p, t, x, te, out, status[, field])`

**Inputs:** - `design_cl`: design lift coefficient, above 0 and at most 2. - `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4. - `t`: full thickness, fraction of the chord, above 0 and at most 1. - `x`: place on the mean line, from 0 to 1. - `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `aerobasic_thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `call aerobasic_thin_naca4(m, p, alpha, out, status[, field])`

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5. - `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. - `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `aerobasic_thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `call aerobasic_thin_naca4_fourier(m, p, n, out, status[, field])`

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5. - `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. - `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**Errors:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `aerobasic_joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `call aerobasic_joukowski_point(mux, muy, theta, out, status[, field])`

**Inputs:** - `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness. - `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber. - `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `aerobasic_joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `call aerobasic_joukowski_lift(mux, muy, alpha, out, status[, field])`

**Inputs:** - `mux`: sideways offset of the circle, from 0 to 0.5. - `muy`: up offset of the circle, from 0 to 0.5. - `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `aerobasic_joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `call aerobasic_joukowski_cp(mux, muy, alpha, theta, out, status[, field])`

**Inputs:** - `mux`: sideways offset of the circle, from 0 to 0.5. - `muy`: up offset of the circle, from 0 to 0.5. - `alpha`: angle of attack in radians. It must be a finite number. - `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**Errors:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `aerobasic_naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `call aerobasic_naca4_nodes(m, p, t, te, out, status[, field])`

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5. - `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0. - `t`: full thickness, fraction of the chord, above 0 and at most 1. - `te`: open or closed back edge. - `out`: your list of points to fill. It needs one more point than the number of panels. The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000.

**Result:** nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**Errors:** `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `aerobasic_hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `call aerobasic_hess_smith(nodes, alpha, out, status[, field])`

**Inputs:** - `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same. - `alpha`: angle of attack in radians. It must be a finite number. - `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers. - `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**Errors:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `aerobasic_lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `call aerobasic_lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n, out, status[, field])`

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0. - `taper`: tip chord divided by root chord, from 0 to 10. - `alpha_root`: angle of attack at the wing root, in radians. - `washout`: twist that lowers the tip angle, in radians. A positive value lowers the tip. - `a0`: lift slope of the wing section, per radian, above 0. A thin airfoil has about 6.28. - `n`: the number of points along the half span, from 1 to 500. - `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**Errors:** an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `aerobasic_elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `call aerobasic_elliptic_wing(aspect_ratio, a0, alpha, out, status[, field])`

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0. - `a0`: lift slope of the wing section, per radian, above 0. - `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `aerobasic_vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `call aerobasic_vlm(aspect_ratio, taper, sweep, alpha, n, out, status[, field])`

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0. The span is 2. - `taper`: tip chord divided by root chord, from 0 to 10. - `sweep`: the angle of lean, in radians, from -1.4 to 1.4. - `alpha`: angle of attack in radians. It must be a finite number. - `n`: the number of strips along the span, an even number from 2 to 500. - `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**Errors:** an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### `aerobasic_vlm_general`

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `call aerobasic_vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, moment_ref, out, status[, field])`

**Inputs:** - `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`. - `strips`: an even number from 2 to 100. `rows`: from 1 to 8 (`strips * rows` at most 200). - `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2). - `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows`.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**Errors:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

### `aerobasic_lifting_line_general`

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `call aerobasic_lifting_line_general(aspect_ratio, taper, alpha, a0, out, status[, field])`

**Inputs:** Finite aspect ratio greater than zero; tip/root chord ratio from 0 to 10; 1 to 500 finite angles in radians; finite section lift slope greater than zero per radian. For angle index `j`, the span position is `y/b = -cos(pi*(j+1)/(n+1))/2`. Give a work buffer of at least `n*(n+1)` numbers.

**Result:** `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Method:** All sine terms of the unswept lifting-line equation. The section lift changes linearly with effective angle. Angles are relative to each section's zero-lift angle.

### `aerobasic_lifting_line_nonlinear`

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `call aerobasic_lifting_line_nonlinear(aspect_ratio, taper, alpha, section, context, damping, tolerance, max_steps, out, status[, field])`

**Inputs:** The wing and angle inputs follow `lifting_line_general`. The section function takes a point index and effective angle in radians and returns section lift with no units. Give `[damping, tolerance]`: damping greater than zero and at most 1, and a positive tolerance, both finite. The tolerance is the largest allowed difference in circulation divided by `2*b*U`. Give a positive step limit and a work buffer of at least `2*n` numbers.

**Result:** `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Method:** Starts from zero circulation and uses damped updates of the full sine series. It checks the difference before damping. Sweep and section data tables are outside this function.

### `aerobasic_solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `call aerobasic_solve_dense(a, n, out, status[, field])`

**Inputs:** - `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers. - `n`: the number of unknowns, 1 or more.

**Result:** nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**Errors:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

**Method:** It uses Gaussian elimination with row swaps.

### `aerobasic_naca5_reflex_camber`

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `call aerobasic_naca5_reflex_camber(designation, design_cl, x, out, status[, field])`

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**Errors:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_naca6_mean_line`

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `call aerobasic_naca6_mean_line(a, design_cl, x, out, status[, field])`

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`.

**Errors:** an input is out of range or not finite.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_naca6_thickness`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `call aerobasic_naca6_thickness(family, t, x, out, status[, field])`

**Inputs:** `family` (the integer 63, 64, 65 or 66), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord).

**Result:** two numbers in `out`: `y` and `slope`, in chord units. `out` holds at least 2 values.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66. `aerobasic_kind(status)` is then the invalid input kind and `field` names the input.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_naca6_thickness_max`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `call aerobasic_naca6_thickness_max(family, out, status[, field])`

**Inputs:** `family` (63, 64, 65 or 66).

**Result:** one number in `out`: the chord place at `t` = 0.12.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66. `aerobasic_kind(status)` is then the invalid input kind and `field` names the input.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_naca6_leading_edge_radius`

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `call aerobasic_naca6_leading_edge_radius(family, t, out, status[, field])`

**Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21).

**Result:** one number in `out`: the radius in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66. `aerobasic_kind(status)` is then the invalid input kind and `field` names the input.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_naca6_surface`

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `call aerobasic_naca6_surface(family, t, a, design_cl, x, out, status[, field])`

**Inputs:** `family`, `t` (0.06 to 0.21), `a` (0 to 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1).

**Result:** four numbers in `out`: `xu`, `yu`, `xl`, `yl`, in chord units.

**Errors:** an input is out of range or not finite, or the family is not 63, 64, 65 or 66. `aerobasic_kind(status)` is then the invalid input kind and `field` names the input.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `call aerobasic_kp_delta_star_ratio(lambda, out, status[, field])`

**Inputs:** `lambda`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_kp_theta_ratio`

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `call aerobasic_kp_theta_ratio(lambda, out, status[, field])`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_kp_wall_shear_parameter`

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `call aerobasic_kp_wall_shear_parameter(lambda, out, status[, field])`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_ludwieg_tillmann_cf`

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `call aerobasic_ludwieg_tillmann_cf(h, re_theta, out, status[, field])`

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**Errors:** an input is out of range or not finite. The field names the bad input.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_thwaites_lambda`

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `call aerobasic_thwaites_lambda(theta, nu, dudx, out, status[, field])`

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**Errors:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_thwaites_theta`

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `call aerobasic_thwaites_theta(x, u, len, nu, out, status[, field])`

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**Errors:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `aerobasic_standard_atmosphere`

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `call aerobasic_standard_atmosphere(h, out, status[, field])`

**Inputs:** - `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** `h` is not a finite number or is outside -5000 to 84852.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

### `aerobasic_geopotential_altitude`

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `call aerobasic_geopotential_altitude(z, r0, out, status[, field])`

**Inputs:** - `z`: geometric altitude in metres, above `-r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `aerobasic_geometric_altitude`

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `call aerobasic_geometric_altitude(h, r0, out, status[, field])`

**Inputs:** - `h`: geopotential altitude in metres, below `r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `aerobasic_pressure_altitude`

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `call aerobasic_pressure_altitude(p, out, status[, field])`

**Inputs:** - `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `p` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer pressure law.

### `aerobasic_density_altitude`

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `call aerobasic_density_altitude(rho, out, status[, field])`

**Inputs:** - `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `rho` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer density law.

### `aerobasic_prandtl_glauert`

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `call aerobasic_prandtl_glauert(value, mach, out, status[, field])`

**Inputs:** - `value`: a pressure coefficient or a lift slope, no unit. - `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Errors:** `value` is not finite, or `mach` is not in 0 to below 1.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the Prandtl-Glauert rule.

Not in this language: `naca4_thickness_batch`, `naca4_camber_batch`, `elliptic_wing_batch`, `batch_kernel`, `impact_pressure_gamma`, `impact_pressure`, `mach_from_impact_pressure_gamma`, `mach_from_impact_pressure`, `cas_from_mach`, `mach_from_cas`, `tas_from_mach`, `mach_from_tas`, `cas_from_tas`, `tas_from_cas`, `eas_from_mach`, `eas_from_tas`, `tas_from_eas`, `eas_from_cas`, `dynamic_pressure_gamma`, `dynamic_pressure`, `dynamic_pressure_from_tas`, `compressibility_ratio`, `total_temperature`, `static_temperature`, `knots_to_ms`, `feet_to_m`, `impact_pressure_at_altitude`, `cas_from_mach_at_altitude`, `mach_from_cas_at_altitude`, `tas_from_mach_at_altitude`, `tas_from_cas_at_altitude`, `cas_from_tas_at_altitude`, `eas_from_cas_at_altitude`, `dynamic_pressure_at_altitude`, `sutherland_viscosity`, `kinematic_viscosity`, `reynolds_number`, `reynolds_per_length`.

## Technical notes

### Tests

`fortran/run_tests.sh` builds and runs all the tests; `tools/gate.sh` runs it and stops when `fpm` or
`gfortran` is missing. `test/boundary.f90` compares the six functions with `tests/data/plain_api.txt`
and `tests/fixtures/x38_boundary_layer.tsv`; `test/uncertain.f90` compares the measured forms with
`tests/data/uncertain_reference.tsv`.

---

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
