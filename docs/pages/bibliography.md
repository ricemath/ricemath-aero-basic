# Bibliography

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

Each public function lists where its method comes from and how it works inside. A gap stays visible until it is closed.

Public functions: 128. Complete: 24. In the gap list: 104. The method of each function is in `docs/methods/`.

## Summary of airfoil data

- Key: `abbott1945`; kind: report; authors: Abbott, I. H., von Doenhoff, A. E., Stivers, L. S.; year: 1945.
- Checked: docs/sources/naca-report-824.pdf was fetched 2026-12-22; no text of it was read.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca6_mean_line`, `naca6_mean_line_g_h`.

## Theory of Wing Sections

- Key: `abbott1949`; kind: book; authors: Abbott, I. H., von Doenhoff, A. E.; year: 1949.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca4_camber`, `naca4_thickness`, `naca5_camber`, `naca5_constants`.

## Fundamentals of Aerodynamics

- Key: `anderson-aero`; kind: book; authors: Anderson, J. D.; year: unknown.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `elliptic_wing`, `lifting_line`.

## NACA Report 460, the NACA 4-digit sections (full title not read)

- Key: `jacobs1933`; kind: report; authors: Jacobs, E. N., Ward, K. E., Pinkerton, R. M.; year: 1933.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca4_camber`, `naca4_thickness`.

## Tests of related airfoils with the maximum camber far forward (as named in PROVENANCE.md)

- Key: `jacobs1935`; kind: report; authors: Jacobs, E. N., Pinkerton, R. M.; year: 1935.
- Checked: docs/sources/naca-report-537.pdf, 2026-12-22.
- What was read: The author of the code read this work (see the locator of each function).
- Functions that use it: `naca5_camber`, `naca5_constants`, `naca5_reflex_camber`, `naca5_reflex_constants`.

## the conformal map of a circle to an airfoil (exact title not known)

- Key: `joukowski1910`; kind: paper; authors: Joukowski, N. E.; year: 1910.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `joukowski_cp`, `joukowski_lift`, `joukowski_point`.

## Low-Speed Aerodynamics

- Key: `katz-plotkin`; kind: book; authors: Katz, J., Plotkin, A.; year: unknown.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `joukowski_cp`, `joukowski_lift`, `joukowski_point`.

## Computer program to obtain ordinates for NACA airfoils

- Key: `ladson1996`; kind: report; authors: Ladson, C. L., Brooks, C. W., Hill, A. S., Hicks, R. M.; year: 1996.
- Checked: docs/sources/nasa-tm-4741.pdf, 2026-12-22.
- What was read: The author of the code read this work (see the locator of each function).
- Functions that use it: `naca5_reflex_camber`, `naca5_reflex_constants`, `naca6_mean_line`, `naca6_mean_line_g_h`.

## Tragflügeltheorie

- Key: `prandtl1918`; kind: paper; authors: Prandtl, L.; year: 1918.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `elliptic_wing`, `lifting_line`, `lifting_line_general`, `lifting_line_nonlinear`.

## The task text that asked for the airspeed and atmosphere functions (it quoted two Wikipedia articles)

- Key: `task-text-2026-12-24`; kind: web; authors: unknown; year: 2026.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: none.

## U.S. Standard Atmosphere, 1976

- Key: `ussa1976`; kind: report; authors: NOAA, NASA, USAF; year: 1976.
- Checked: no.
- What was read: Not read itself. It was known only through: unknown (2026). No locator was checked.
- Functions that use it: `density_altitude`, `pressure_altitude`, `standard_atmosphere`.

## Impact pressure; Calibrated airspeed

- Key: `wiki-pitot-2026`; kind: web; authors: Wikipedia contributors; year: 2026.
- Checked: no.
- What was read: Not read itself. It was known only through: unknown (2026). No locator was checked.
- Functions that use it: `cas_from_mach`, `cas_from_tas`, `compressibility_ratio`, `eas_from_cas`, `impact_pressure_gamma`, `mach_from_cas`, `mach_from_impact_pressure_gamma`, `tas_from_cas`.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

**Uncertain form:** none. This function takes plain numbers only.

## Airfoil shapes: reflexed NACA 5-digit and NACA 6-series

### naca5_reflex_camber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**More detail:** The reflexed 5-digit lines are the 221, 231, 241 and 251 lines of NACA Report 537. The mean line has two cubic parts that join at `x = m`, with the ratio `K = k2 / k1 = (3 (m - p)^2 - m^3) / (1 - m)^3`. The constants `m` and `k1` for the design lift coefficient 0.3 are the printed constants of the NACA report, and `k1` scales in proportion to `design_cl`. Only the four printed designations 221, 231, 241 and 251 work. Any other number gives an error.

**How it fits:** [naca5_camber](#naca5_camber) is the standard (not reflexed) line. The same module has `naca5_reflex_constants` and `naca5_reflex_surface`. Put the thickness on with [naca4_thickness](#naca4_thickness).

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**It fails when:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

**Uncertain form:** `naca5_reflex_camber_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca5_reflex_camber_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: exact designation 221/231/241/251; design_cl in (0,2], x in [0,1]. Corners and jumps: R: x=m(designation); designation selects an exact table row. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

### naca6_mean_line

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**More detail:** The NACA 6-series mean line has a load that is uniform from the nose up to the chord place `a`. The place `a` is a fraction of the chord. The height `yc` is a formula with logarithms of `a - x`, `1 - x` and `x`, scaled by the design lift coefficient, and `g` and `h` are two constants. It works for `a` from 0 up to but not including 1, because at `a = 1` the formula divides by zero. The 6-series thickness shapes are not in this library, because they need stored data tables.

**How it fits:** `naca6_mean_line_g_h` gives the two constants `g` and `h`. For the NACA 4-digit and 5-digit lines see [naca4_camber](#naca4_camber) and [naca5_camber](#naca5_camber).

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are not available.

**It fails when:** an input is out of range or not finite.

**Uncertain form:** `naca6_mean_line_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca6_mean_line_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: a in [0,1), design_cl in (0,2], x in (0,1]. Corners and jumps: N6: x=a; E6: a=0 and x=1 logarithm limits; x=0 excluded. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

## Boundary layer functions: Fortran and COBOL forms

Six boundary layer functions are now in the Fortran module (`aerobasic_<name>`, plain and measured form) and are called in COBOL with `CALL STATIC "rm_aerobasic_<name>"`. In COBOL the five one-step functions have the same call as the C library and are named on the COBOL page; `thwaites_theta` has a test call. Only `thwaites_theta` has no measured form, because its input is a list of stations.

### kp_delta_star_ratio

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Inputs:** `lambda`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**It fails when:** `lambda` is outside [-12, 12] or not finite. Fortran gives status kind invalid input and the field `lambda`.

**Example:** Fortran `call aerobasic_kp_delta_star_ratio(0.0_c_double, out, status)` gives `out = 3.00000E-01` and `status = 0`.

### kp_theta_ratio

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**It fails when:** `lambda` is outside [-12, 12] or not finite.

**Example:** Fortran `call aerobasic_kp_theta_ratio(0.0_c_double, out, status)` gives `out = 1.17460E-01` and `status = 0`. With `lambda = 12.5` the status is invalid input and the field is `lambda`.

### kp_wall_shear_parameter

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**It fails when:** `lambda` is outside [-12, 12] or not finite.

**Example:** Fortran `call aerobasic_kp_wall_shear_parameter(0.0_c_double, out, status)` gives `out = 2.00000E+00` and `status = 0`.

### ludwieg_tillmann_cf

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**It fails when:** an input is out of range or not finite. The field names the bad input.

**Example:** Fortran `call aerobasic_ludwieg_tillmann_cf(1.4_c_double, 1000.0_c_double, out, status)` gives `out = 4.34245E-03` and `status = 0`.

### thwaites_lambda

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**It fails when:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** Fortran `call aerobasic_thwaites_lambda(sqrt(0.075_c_double * 1.0e-5_c_double / 2.0_c_double), 1.0e-5_c_double, 2.0_c_double, out, status)` gives `out = 7.50000E-02` and `status = 0`.

### thwaites_theta

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**It fails when:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite. Fortran gives status kind invalid input.

**Example:** Fortran with `x = [0, 0.5, 1]`, `u = [10, 10, 10]` and `nu = 1.5e-5`: `call aerobasic_thwaites_theta(x, u, 1.5e-5_c_double, out, status)` gives `out = 8.21584E-04` and `status = 0`. COBOL gives the same value through `rm_aerobasic_thwaites_theta`.

## Uncertain forms of functions without a section above

These functions have an uncertain form. Their plain calls do not change. The words are the same as above.

- `naca5_reflex_surface`: `naca5_reflex_surface_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca5_reflex_surface_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: reflex camber limits; t in (0,1], te exact. Corners and jumps: RS: x=m(designation); E: x=0; exact designation and te. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `naca6_mean_line_g_h`: `naca6_mean_line_g_h_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca6_mean_line_g_h_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: a in [0,1). Corners and jumps: E6: a=0 uses logarithm limit; a=1 excluded. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `head_entrainment_f_cb`: `head_entrainment_f_cb_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `head_entrainment_f_cb_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: h1>3. Corners and jumps: No interior seam; singular boundary h1=3. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `head_h1_cb`: `head_h1_cb_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `head_h1_cb_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: h>1.1. Corners and jumps: H: h=1.6. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `kp_delta_star_ratio`: `kp_delta_star_ratio_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `kp_delta_star_ratio_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: lambda in [-12,12]. Corners and jumps: No interior seam. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `kp_theta_ratio`: `kp_theta_ratio_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `kp_theta_ratio_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: lambda in [-12,12]. Corners and jumps: No interior seam. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `kp_wall_shear_parameter`: `kp_wall_shear_parameter_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `kp_wall_shear_parameter_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: lambda in [-12,12]. Corners and jumps: No interior seam; zero at -12 is an endpoint, no clamp. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `ludwieg_tillmann_cf`: `ludwieg_tillmann_cf_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `ludwieg_tillmann_cf_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: h>1, re_theta>0; fit intended for h=1.2..2.8, re_theta=250..10000. Corners and jumps: No interior seam; power evaluated through f64. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `thwaites_h_cb`: `thwaites_h_cb_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `thwaites_h_cb_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: lambda in [-0.09,0.1]. Corners and jumps: No interior seam; one polynomial. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `thwaites_l_cb`: `thwaites_l_cb_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `thwaites_l_cb_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: lambda in [-0.09,0.1]. Corners and jumps: L: lambda=0. At a jump that output is unavailable, with the reason, and the other outputs are normal.
- `thwaites_lambda`: `thwaites_lambda_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `thwaites_lambda_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: theta>=0, nu>0, dudx finite. Corners and jumps: No interior seam. At a jump that output is unavailable, with the reason, and the other outputs are normal.

For the method, see [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md). These functions take plain numbers in the plain call.

## Expanded wing methods

### lifting_line_general

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

**Uncertain form:** none. This function takes plain numbers only.

### lifting_line_nonlinear

**In plain words:** Finds lift, induced drag and roll using a section lift curve supplied by the caller.

**Uncertain form:** none. This function takes plain numbers only.

### vlm_general

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

**Uncertain form:** none. This function takes plain numbers only.


## Standard atmosphere

**Languages:** these six functions are in Rust, C, C#, Java, Python, Perl, MATLAB and Octave, R and Fortran. They are in the Excel XLL (see [docs/excel-xll.md](../excel-xll.md)). They are not in COBOL yet; see docs/expansion/standard-atmosphere.md for the reason.

### standard_atmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**More detail:** It uses the 1976 standard atmosphere in 7 layers from -5000 m to 84852 m. In each layer the temperature changes in a straight line with the altitude, and the pressure follows from the [hydrostatic](https://en.wikipedia.org/wiki/Hydrostatic_equilibrium) balance. The gas constant is 8.31432 J/(mol K), the value of the 1976 standard and not the present CODATA value. The altitude is the geopotential altitude in metres.

**How it fits:** Use [geopotential_altitude](#geopotential_altitude) first when you know the height above the sea. Use [pressure_altitude](#pressure_altitude) and [density_altitude](#density_altitude) to go back from pressure or density to an altitude.

**Inputs:**
- `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::standard_atmosphere;
let [t, p, rho, a] = standard_atmosphere(0.0_f64).unwrap();
assert!((t - 288.15).abs() < 1e-12 && (p - 101325.0).abs() < 1e-9);
assert!((rho - 1.225).abs() < 1e-3 && (a - 340.29).abs() < 0.01);
```

**It fails when:** `h` is not a finite number or is outside -5000 to 84852.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out in this task; see docs/expansion/standard-atmosphere.md.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

**Sources:** Not complete: the source was not read with a locator (read: via). NOAA and others (1976), missing; read: via. Method: [docs/methods/atmosphere.md#standard_atmosphere](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).

### geopotential_altitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**More detail:** `H = r0 z / (r0 + z)`. The radius `r0` is an argument; the standard uses 6356766 m.

**How it fits:** Give the result to [standard_atmosphere](#standard_atmosphere). [geometric_altitude](#geometric_altitude) is the inverse.

**Inputs:**
- `z`: geometric altitude in metres, above `-r0`.
- `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::geopotential_altitude;
let h = geopotential_altitude(10_000.0_f64, 6_356_766.0).unwrap();
assert!((h - 9_984.3).abs() < 0.1);
```

**It fails when:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It uses the closed formula.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/atmosphere.md#geopotential_altitude](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).

### geometric_altitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**More detail:** `z = r0 H / (r0 - H)`, the inverse of [geopotential_altitude](#geopotential_altitude).

**How it fits:** Use it on the result of [pressure_altitude](#pressure_altitude) or [density_altitude](#density_altitude).

**Inputs:**
- `h`: geopotential altitude in metres, below `r0`.
- `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::{geometric_altitude, geopotential_altitude};
let h = geopotential_altitude(10_000.0_f64, 6_356_766.0).unwrap();
let z = geometric_altitude(h, 6_356_766.0).unwrap();
assert!((z - 10_000.0).abs() < 1e-6);
```

**It fails when:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It uses the closed formula.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/atmosphere.md#geometric_altitude](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).

### pressure_altitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**More detail:** In each layer the pressure law can be solved for the altitude in closed form, so there is no search over the altitude.

**How it fits:** It is the inverse of the pressure of [standard_atmosphere](#standard_atmosphere). [density_altitude](#density_altitude) does the same for the density.

**Inputs:**
- `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::{pressure_altitude, standard_atmosphere};
let [_, p, _, _] = standard_atmosphere(5000.0_f64).unwrap();
assert!((pressure_altitude(p).unwrap() - 5000.0).abs() < 1e-6);
```

**It fails when:** `p` is not finite or is outside the range.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out in this task; see docs/expansion/standard-atmosphere.md.

**Method:** It uses the inverse of the layer pressure law.

**Sources:** Not complete: depends on standard_atmosphere, which is not complete. NOAA and others (1976), missing; read: via. Method: [docs/methods/atmosphere.md#pressure_altitude](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).

### density_altitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**More detail:** In each layer the density law can be solved for the altitude in closed form.

**How it fits:** It is the inverse of the density of [standard_atmosphere](#standard_atmosphere). [pressure_altitude](#pressure_altitude) does the same for the pressure.

**Inputs:**
- `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::{density_altitude, standard_atmosphere};
let [_, _, rho, _] = standard_atmosphere(30_000.0_f64).unwrap();
assert!((density_altitude(rho).unwrap() - 30_000.0).abs() < 1e-5);
```

**It fails when:** `rho` is not finite or is outside the range.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out in this task; see docs/expansion/standard-atmosphere.md.

**Method:** It uses the inverse of the layer density law.

**Sources:** Not complete: depends on standard_atmosphere, which is not complete. NOAA and others (1976), missing; read: via. Method: [docs/methods/atmosphere.md#density_altitude](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).

### prandtl_glauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**More detail:** `value / sqrt(1 - M^2)`. It is a linear theory for thin bodies below the critical Mach number. It does not hold near `M = 1`.

**How it fits:** Apply it to a result of the incompressible methods of this crate. The Mach number is the flight speed divided by the speed of sound from [standard_atmosphere](#standard_atmosphere).

**Inputs:**
- `value`: a pressure coefficient or a lift slope, no unit.
- `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Example:**
```rust
use ricemath_aero_basic::atmosphere::prandtl_glauert;
let v = prandtl_glauert(-0.6_f64, 0.6).unwrap();
assert!((v + 0.75).abs() < 1e-12);
```

**It fails when:** `value` is not finite, or `mach` is not in 0 to below 1.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out in this task; see docs/expansion/standard-atmosphere.md.

**Method:** It uses the Prandtl-Glauert rule.

**Sources:** Not complete: no source was read and no full derivation is written. Method: [docs/methods/atmosphere.md#prandtl_glauert](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/atmosphere.md).


## Airspeed and viscosity

These functions are in Rust, C, C#, Go, Ada, R, Perl, Java, Fortran, JavaScript (WebAssembly) and MATLAB and Octave now. The JavaScript calls are in [wasm/js/README.md](../../wasm/js/README.md) and the Excel add-in calls, with an optional unit text for speeds, are in [docs/excel.md](../excel.md); each has a checked example. JavaScript and the Excel add-in have every function of the note except the `_u` forms with measured inputs, which are Rust only. The Go calls are in [docs/go.md](../go.md) and the Ada calls are in [docs/ada.md](../ada.md), with a checked example for each. Go and Ada have the `_at_altitude` forms too (Ada reads the standard atmosphere from its `Atmosphere` package), but not the `_u` forms with measured inputs. R, Perl and Java have every function of the note (the Perl calls are in [docs/perl.md](../perl.md); the Java calls are in [java/README.md](../../java/README.md)). The Fortran module has every function of the note, plain as `aerobasic_<name>` (for example `call aerobasic_cas_from_mach(0.8_c_double, 26436.0_c_double, out, status, field)`) and the raw form `rm_aerobasic_<name>`; the Fortran calls are in [fortran/README.md](../../fortran/README.md). The Excel XLL (`excel-xll/`) has every function of the note, plain as `AEROBASIC.<NAME>`; it has no `_U` form for them, because the C library has no measured form of these functions. The XLL calls are in [docs/excel-xll.md](../excel-xll.md). They are not yet in Python and COBOL.

### impact_pressure_gamma

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**More detail:** Units: `mach` without unit, `static_pressure` in Pa, `gamma` without unit; the result is in Pa. Valid range: `mach >= 0`, `static_pressure > 0`, `gamma > 1`, all finite. Both branches (subsonic isentropic, supersonic Rayleigh pitot) are used. Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).

**How it fits:** Use for a gas other than air, or for a test of the air case. [impact_pressure](#impact_pressure) — the air case.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::impact_pressure_gamma;
let qc = impact_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap();
assert!((qc - 13861.452492692433).abs() < 1e-8);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument; [`Error::NotFinite`] for an overflow.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#impact_pressure_gamma](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### impact_pressure

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**More detail:** Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range: `mach >= 0`, `static_pressure > 0`. Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).

**How it fits:** Use to find the pressure that a pitot probe reads above the static pressure. [mach_from_impact_pressure](#mach_from_impact_pressure) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::impact_pressure;
let qc = impact_pressure(0.8_f64, 26436.0).unwrap();
assert!((qc - 13861.452492692433).abs() < 1e-8);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as impact_pressure_gamma. Not complete: same method as impact_pressure_gamma; the plain function is not complete.

### mach_from_impact_pressure_gamma

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**More detail:** Closed form for `qc/P` up to `((g+1)/2)^(g/(g-1)) - 1`, else a bisection on `[1, 10]`. Units: `qc` and `static_pressure` in Pa; the result has no unit. Valid range: `qc >= 0`, `static_pressure > 0`, `gamma > 1`, and a result of at most Mach 10. Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).

**How it fits:** Use for a gas other than air. [mach_from_impact_pressure](#mach_from_impact_pressure) — the air case.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::mach_from_impact_pressure_gamma;
let m = mach_from_impact_pressure_gamma(13861.452492692433_f64, 26436.0, 1.4).unwrap();
assert!((m - 0.8).abs() < 1e-12);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#mach_from_impact_pressure_gamma](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### mach_from_impact_pressure

**In plain words:** Gives the Mach number from the impact pressure of air.

**More detail:** Units: `qc` and `static_pressure` in Pa; the result has no unit. Valid range: `qc >= 0`, `static_pressure > 0`, and a result of at most Mach 10. Citation: Wikipedia "Impact pressure" (read 2026-12-24, via the task text).

**How it fits:** Use with the two pressures of an air-data computer. [impact_pressure](#impact_pressure) — the forward map.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::mach_from_impact_pressure;
let m = mach_from_impact_pressure(13861.452492692433_f64, 26436.0).unwrap();
assert!((m - 0.8).abs() < 1e-12);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Uncertain form:** [mach_from_impact_pressure_u](#mach_from_impact_pressure_u) takes one measured number for each input and gives the standard deviation of the result.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as mach_from_impact_pressure_gamma. Not complete: same method as mach_from_impact_pressure_gamma; the plain function is not complete.

### cas_from_mach

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**More detail:** `CAS = a0 M'`, where `M'` gives the same impact pressure at the pressure `P0`. Units: `mach` without unit, `static_pressure` in Pa; the result is in m/s. Valid range: `mach >= 0`, `static_pressure > 0`, and a calibrated speed of at most `10 a0`. Citation: Wikipedia "Calibrated airspeed" (read 2026-12-24, via the task text).

**How it fits:** Use to find what the airspeed indicator shows. [mach_from_cas](#mach_from_cas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::cas_from_mach;
let cas = cas_from_mach(0.8_f64, 26436.0).unwrap();
assert!((cas - 146.984325607764).abs() < 1e-3);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Uncertain form:** [cas_from_mach_u](#cas_from_mach_u) takes one measured number for each input and gives the standard deviation of the result.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#cas_from_mach](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### mach_from_cas

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**More detail:** Units: `cas` in m/s, `static_pressure` in Pa; the result has no unit. Valid range: `cas >= 0`, `static_pressure > 0`, and a Mach number of at most 10. Citation: Wikipedia "Calibrated airspeed" (read 2026-12-24, via the task text).

**How it fits:** Use to turn an airspeed indicator reading and a static pressure into a Mach number. [cas_from_mach](#cas_from_mach) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::{cas_from_mach, mach_from_cas};
let cas = cas_from_mach(0.8_f64, 26436.0).unwrap();
assert!((mach_from_cas(cas, 26436.0).unwrap() - 0.8).abs() < 1e-12);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#mach_from_cas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### tas_from_mach

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**More detail:** Units: `mach` without unit, `temperature` in K; the result is in m/s. Valid range: `mach >= 0`, `temperature > 0`. Citation: speed of sound of an ideal gas (formula of the task text, derived).

**How it fits:** Use with the static temperature (see [static_temperature](#static_temperature)). [mach_from_tas](#mach_from_tas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::tas_from_mach;
let v = tas_from_mach(1.0_f64, 288.15).unwrap();
assert!((v - 340.294).abs() < 1e-3);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#tas_from_mach](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### mach_from_tas

**In plain words:** Gives the Mach number from the true airspeed.

**More detail:** Units: `tas` in m/s, `temperature` in K; the result has no unit. Valid range: `tas >= 0`, `temperature > 0`. Citation: speed of sound of an ideal gas (derived).

**How it fits:** Use when the speed over the air is known. [tas_from_mach](#tas_from_mach) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::{mach_from_tas, tas_from_mach};
let v = tas_from_mach(0.5_f64, 250.0).unwrap();
assert!((mach_from_tas(v, 250.0).unwrap() - 0.5).abs() < 1e-14);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#mach_from_tas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### cas_from_tas

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**More detail:** Units: `tas` in m/s, `static_pressure` in Pa, `temperature` in K; the result is in m/s. Valid range: `tas >= 0`, `static_pressure > 0`, `temperature > 0`. Citation: [`mach_from_tas`] and [`cas_from_mach`].

**How it fits:** Use to find the indicated speed for a known true speed. [tas_from_cas](#tas_from_cas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::cas_from_tas;
let cas = cas_from_tas(0.0_f64, 26436.0, 223.15).unwrap();
assert_eq!(cas, 0.0);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#cas_from_tas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### tas_from_cas

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**More detail:** Units: `cas` in m/s, `static_pressure` in Pa, `temperature` in K; the result is in m/s. Valid range: `cas >= 0`, `static_pressure > 0`, `temperature > 0`, and a Mach number of at most 10. Citation: [`mach_from_cas`] and [`tas_from_mach`].

**How it fits:** Use to turn the indicated speed into the speed over the air. [cas_from_tas](#cas_from_tas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::{cas_from_tas, tas_from_cas};
let tas = tas_from_cas(150.0_f64, 26436.0, 223.15).unwrap();
assert!((cas_from_tas(tas, 26436.0, 223.15).unwrap() - 150.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Uncertain form:** [tas_from_cas_u](#tas_from_cas_u) takes one measured number for each input and gives the standard deviation of the result.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#tas_from_cas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### eas_from_mach

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**More detail:** Units: `mach` without unit, `static_pressure` in Pa; the result is in m/s. Valid range: `mach >= 0`, `static_pressure > 0`. Citation: derived (equivalent airspeed keeps the dynamic pressure), task text.

**How it fits:** Use for loads, which follow the dynamic pressure. [eas_from_tas](#eas_from_tas) — from the density.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::eas_from_mach;
let eas = eas_from_mach(0.8_f64, 26436.0).unwrap();
assert!((eas / 340.294 - 0.4086293458196425).abs() < 1e-6);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#eas_from_mach](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### eas_from_tas

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**More detail:** Units: `tas` in m/s, `density` in kg/m^3; the result is in m/s. `rho0` is the sea-level density of the atmosphere constants. Valid range: `tas >= 0`, `density > 0`. Citation: derived, task text.

**How it fits:** Use when the density is known more directly than the pressure. [tas_from_eas](#tas_from_eas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::eas_from_tas;
assert!((eas_from_tas(100.0_f64, 1.225 / 4.0).unwrap() - 50.0).abs() < 0.01);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#eas_from_tas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### tas_from_eas

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**More detail:** Units: `eas` in m/s, `density` in kg/m^3; the result is in m/s. Valid range: `eas >= 0`, `density > 0`. Citation: derived, task text.

**How it fits:** Use to go back from [eas_from_tas](#eas_from_tas). [eas_from_tas](#eas_from_tas) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::{eas_from_tas, tas_from_eas};
let e = eas_from_tas(120.0_f64, 0.5).unwrap();
assert!((tas_from_eas(e, 0.5).unwrap() - 120.0).abs() < 1e-12);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#tas_from_eas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### eas_from_cas

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**More detail:** Units: `cas` in m/s, `static_pressure` in Pa; the result is in m/s. Valid range: `cas >= 0`, `static_pressure > 0`, and a Mach number of at most 10. Citation: [`mach_from_cas`] and [`eas_from_mach`].

**How it fits:** Use to compare an indicated speed with a load limit. [eas_from_mach](#eas_from_mach) — from the Mach number.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::eas_from_cas;
let eas = eas_from_cas(100.0_f64, 101325.0).unwrap();
assert!((eas - 100.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#eas_from_cas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### dynamic_pressure_gamma

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**More detail:** Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range: `mach >= 0`, `static_pressure > 0`, `gamma > 1`. Citation: task text (`q = rho V^2/2` with `rho V^2 = g P M^2`, derived).

**How it fits:** Use for a gas other than air. [dynamic_pressure](#dynamic_pressure) — the air case.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::dynamic_pressure_gamma;
let q = dynamic_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap();
assert!((q - 11843.328).abs() < 1e-6);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#dynamic_pressure_gamma](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### dynamic_pressure

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**More detail:** Units: `mach` without unit, `static_pressure` in Pa; the result is in Pa. Valid range: `mach >= 0`, `static_pressure > 0`. Citation: task text (derived).

**How it fits:** Use for aerodynamic loads from a Mach number and a static pressure. [dynamic_pressure_from_tas](#dynamic_pressure_from_tas) — from speed and density.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::dynamic_pressure;
let q = dynamic_pressure(0.8_f64, 26436.0).unwrap();
assert!((q - 11843.328).abs() < 1e-6);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as dynamic_pressure_gamma.

### dynamic_pressure_from_tas

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**More detail:** Units: `tas` in m/s, `density` in kg/m^3; the result is in Pa. Valid range: `tas >= 0`, `density > 0`. Citation: the definition of the dynamic pressure.

**How it fits:** Use when you have a speed and a density. [dynamic_pressure](#dynamic_pressure) — from the Mach number.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::dynamic_pressure_from_tas;
assert_eq!(dynamic_pressure_from_tas(10.0_f64, 1.2).unwrap(), 60.0);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the definition. Method: [docs/methods/airspeed.md#dynamic_pressure_from_tas](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### compressibility_ratio

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**More detail:** Units: `mach` without unit; the result has no unit. Valid range: `mach >= 0`. Citation: task text (derived).

**How it fits:** Use to see how far the impact pressure is above the dynamic pressure. [impact_pressure](#impact_pressure) and [dynamic_pressure](#dynamic_pressure).

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::compressibility_ratio;
let r = compressibility_ratio(0.8_f64).unwrap();
assert!((r - 1.1704018070505549).abs() < 1e-12);
```

**It fails when:** [`Error::InvalidInput`] for a bad `mach`.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Not complete: the source was not read with a locator (read: via). Wikipedia contributors (2026), missing; read: via. Method: [docs/methods/airspeed.md#compressibility_ratio](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### total_temperature

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**More detail:** Units: `static_temperature` in K, `mach` without unit, `recovery_factor` without unit (1 for an ideal probe); the result is in K. Valid range: `static_temperature > 0`, `mach >= 0`, `0 <= recovery_factor <= 1`. Citation: task text (formula of the task, not read in a source).

**How it fits:** Use to find what a total-temperature probe reads. [static_temperature](#static_temperature) — the inverse.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::total_temperature;
let t = total_temperature(223.15_f64, 0.8, 1.0).unwrap();
assert!((t - 251.7132).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** [total_temperature_u](#total_temperature_u) takes one measured number for each input and gives the standard deviation of the result.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#total_temperature](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### static_temperature

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**More detail:** Units: `total_temperature` in K, `mach` without unit, `recovery_factor` without unit; the result is in K. Valid range: `total_temperature > 0`, `mach >= 0`, `0 <= recovery_factor <= 1`. Citation: task text (inverse of [`total_temperature`]).

**How it fits:** Use to get the air temperature from a probe reading. [total_temperature](#total_temperature) — the forward map.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::static_temperature;
let t = static_temperature(251.7132_f64, 0.8, 1.0).unwrap();
assert!((t - 223.15).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the derivation from stated equations. Method: [docs/methods/airspeed.md#static_temperature](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### knots_to_ms

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**More detail:** Units: `knots` in kt; the result is in m/s. Valid range: finite. Citation: the international nautical mile, 1852 m (definition).

**How it fits:** Use before the functions of this module. [feet_to_m](#feet_to_m) — the length helper.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::knots_to_ms;
assert!((knots_to_ms(3600.0_f64).unwrap() - 1852.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] when `knots` is not finite.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the definition. Method: [docs/methods/airspeed.md#knots_to_ms](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### feet_to_m

**In plain words:** Gives metres from feet (0.3048, exact).

**More detail:** Units: `feet` in ft; the result is in m. Valid range: finite. Citation: the international foot, 0.3048 m (definition).

**How it fits:** Use to turn a flight level into an altitude for [standard_atmosphere](#standard_atmosphere). [knots_to_ms](#knots_to_ms) — the speed helper.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::feet_to_m;
assert!((feet_to_m(1000.0_f64).unwrap() - 304.8).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] when `feet` is not finite.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Complete: the method page gives the definition. Method: [docs/methods/airspeed.md#feet_to_m](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/methods/airspeed.md).

### impact_pressure_at_altitude

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**More detail:** Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in Pa. Citation: as [`impact_pressure`] and [`standard_atmosphere`].

**How it fits:** Use when the pressure is not measured. [impact_pressure](#impact_pressure) — with a measured pressure.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::impact_pressure_at_altitude;
assert_eq!(impact_pressure_at_altitude(0.0_f64, 0.0).unwrap(), 0.0);
```

**It fails when:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as impact_pressure. Not complete: same method as impact_pressure and it uses standard_atmosphere; the plain function is not complete.

### cas_from_mach_at_altitude

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**More detail:** Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s. Citation: as [`cas_from_mach`] and [`standard_atmosphere`].

**How it fits:** Use for a flight plan at a pressure altitude. [cas_from_mach](#cas_from_mach) — with a measured pressure.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::cas_from_mach_at_altitude;
let v = cas_from_mach_at_altitude(0.0_f64, 5000.0).unwrap();
assert_eq!(v, 0.0);
```

**It fails when:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range, or a result above `10 a0`.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as cas_from_mach. Not complete: same method as cas_from_mach and it uses standard_atmosphere; the plain function is not complete.

### mach_from_cas_at_altitude

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**More detail:** Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result has no unit. Citation: as [`mach_from_cas`] and [`standard_atmosphere`].

**How it fits:** Use for a flight plan at a pressure altitude. [mach_from_cas](#mach_from_cas) — with a measured pressure.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::mach_from_cas_at_altitude;
let m = mach_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
assert!((m - 0.2938).abs() < 1e-3);
```

**It fails when:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as mach_from_cas. Not complete: same method as mach_from_cas and it uses standard_atmosphere; the plain function is not complete.

### tas_from_mach_at_altitude

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**More detail:** Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s. Citation: as [`tas_from_mach`] and [`standard_atmosphere`].

**How it fits:** Use for a flight plan at a pressure altitude. [tas_from_mach](#tas_from_mach) — with a measured temperature.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::tas_from_mach_at_altitude;
let v = tas_from_mach_at_altitude(1.0_f64, 0.0).unwrap();
assert!((v - 340.294).abs() < 1e-3);
```

**It fails when:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as tas_from_mach. Not complete: same method as tas_from_mach and it uses standard_atmosphere.

### tas_from_cas_at_altitude

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**More detail:** Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s. Citation: as [`tas_from_cas`] and [`standard_atmosphere`].

**How it fits:** Use for a flight plan at a pressure altitude. [tas_from_cas](#tas_from_cas) — with measured values.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::tas_from_cas_at_altitude;
let v = tas_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
assert!((v - 100.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as tas_from_cas. Not complete: same method as tas_from_cas and it uses standard_atmosphere; the plain function is not complete.

### cas_from_tas_at_altitude

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**More detail:** Units: `tas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s. Citation: as [`cas_from_tas`] and [`standard_atmosphere`].

**How it fits:** Use for a flight plan at a pressure altitude. [cas_from_tas](#cas_from_tas) — with measured values.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::cas_from_tas_at_altitude;
let v = cas_from_tas_at_altitude(100.0_f64, 0.0).unwrap();
assert!((v - 100.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad `tas`, an altitude out of range or a result above `10 a0`.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as cas_from_tas. Not complete: same method as cas_from_tas and it uses standard_atmosphere; the plain function is not complete.

### eas_from_cas_at_altitude

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**More detail:** Units: `cas` in m/s, `altitude` in m (geopotential, -5000 to 84852); the result is in m/s. Citation: as [`eas_from_cas`] and [`standard_atmosphere`].

**How it fits:** Use for a load check at a pressure altitude. [eas_from_cas](#eas_from_cas) — with a measured pressure.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::eas_from_cas_at_altitude;
let v = eas_from_cas_at_altitude(100.0_f64, 0.0).unwrap();
assert!((v - 100.0).abs() < 1e-9);
```

**It fails when:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as eas_from_cas. Not complete: same method as eas_from_cas and it uses standard_atmosphere; the plain function is not complete.

### dynamic_pressure_at_altitude

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**More detail:** Units: `mach` without unit, `altitude` in m (geopotential, -5000 to 84852); the result is in Pa. Citation: as [`dynamic_pressure`] and [`standard_atmosphere`].

**How it fits:** Use when the static pressure is not measured. [dynamic_pressure](#dynamic_pressure) — with a measured pressure.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::dynamic_pressure_at_altitude;
let q = dynamic_pressure_at_altitude(1.0_f64, 0.0).unwrap();
assert!((q - 70927.5).abs() < 1e-6);
```

**It fails when:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as dynamic_pressure. Not complete: same method as dynamic_pressure and it uses standard_atmosphere.

### mach_from_impact_pressure_u

**In plain words:** Gives the Mach number from measured `qc` and static pressure, with its standard deviation.

**More detail:** First-order rule: `dM/dqc = 1 / (P f'(M))` and `dM/dP = -(qc/P) / (P f'(M))`, with `f = qc/P` as a function of `M`; the slope is continuous at `M = 1`. The value is the plain result, bit for bit. At `M = 0` the slope is not finite and the call gives `Unavailable` when an input has an uncertainty. Units: Pa for both inputs; the result has no unit.

**How it fits:** One [Measured](#Measured) for each input, in the order of [mach_from_impact_pressure](#mach_from_impact_pressure). [mach_from_impact_pressure](#mach_from_impact_pressure) — the plain call.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::mach_from_impact_pressure_u;
use ricemath_aero_basic::uncertain::Measured;
let m = |v, s| Measured::new(v, s).unwrap();
let r = mach_from_impact_pressure_u(m(13861.45_f64, 50.0), m(26436.0, 50.0)).unwrap();
assert!((r.value - 0.8).abs() < 1e-6 && r.std_dev > 0.0);
```

**It fails when:** `Plain` with the error of the plain call; `Unavailable` at Mach 0.

**Uncertain form:** this function is the uncertain form. Available in C (`rm_aero_basic_mach_from_impact_pressure_u` and `_propagate`, double and float), C#, Java, Python (in `_uncertain` over C; plain Python airspeed wrappers are added separately), Perl, MATLAB and Octave, R, Fortran, COBOL, and Excel XLL (`AEROBASIC.MACH_FROM_IMPACT_PRESSURE_U`).

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as mach_from_impact_pressure. Not complete: same method as mach_from_impact_pressure; the plain function is not complete.

### cas_from_mach_u

**In plain words:** Gives the calibrated airspeed from measured Mach number and static pressure, with its standard deviation.

**More detail:** First-order rule: `CAS = a0 M'(x)` with `x = (P/P0) f(M)`; so `dCAS/dM = a0 (P/P0) f'(M) / f'(M')` and `dCAS/dP = a0 (f(M)/P0) / f'(M')`. The value is the plain result, bit for bit. Units: Mach without unit, pressure in Pa; the result is in m/s.

**How it fits:** One [Measured](#Measured) for each input, in the order of [cas_from_mach](#cas_from_mach). [cas_from_mach](#cas_from_mach) — the plain call.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::cas_from_mach_u;
use ricemath_aero_basic::uncertain::Measured;
let m = |v, s| Measured::new(v, s).unwrap();
let r = cas_from_mach_u(m(0.8_f64, 0.01), m(26436.0, 100.0)).unwrap();
assert!((r.value - 146.984325607764).abs() < 1e-3 && r.std_dev > 0.0);
```

**It fails when:** `Plain` with the error of the plain call; `Unavailable` at Mach 0.

**Uncertain form:** this function is the uncertain form. Available in C (`rm_aero_basic_cas_from_mach_u` and `_propagate`, double and float), C#, Java, Python (in `_uncertain` over C; plain Python airspeed wrappers are added separately), Perl, MATLAB and Octave, R, Fortran, COBOL, and Excel XLL (`AEROBASIC.CAS_FROM_MACH_U`).

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as cas_from_mach. Not complete: same method as cas_from_mach; the plain function is not complete.

### tas_from_cas_u

**In plain words:** Gives the true airspeed from measured calibrated airspeed, static pressure and temperature, with its standard deviation.

**More detail:** First-order rule: `M` from `x = (P0/P) f(CAS/a0)`; `dM/dCAS = (P0/P) f'(CAS/a0) / (a0 f'(M))`, `dM/dP = -(x/P) / f'(M)`, and `TAS = M sqrt(g R T)`. The value is the plain result, bit for bit. Units: m/s, Pa and K; the result is in m/s.

**How it fits:** One [Measured](#Measured) for each input, in the order of [tas_from_cas](#tas_from_cas). [tas_from_cas](#tas_from_cas) — the plain call.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::tas_from_cas_u;
use ricemath_aero_basic::uncertain::Measured;
let m = |v, s| Measured::new(v, s).unwrap();
let r = tas_from_cas_u(m(150.0_f64, 1.0), m(26436.0, 100.0), m(223.15, 1.0)).unwrap();
assert!(r.value > 150.0 && r.std_dev > 0.0);
```

**It fails when:** `Plain` with the error of the plain call; `Unavailable` at Mach 0.

**Uncertain form:** this function is the uncertain form. Available in C (`rm_aero_basic_tas_from_cas_u` and `_propagate`, double and float), C#, Java, Python (in `_uncertain` over C; plain Python airspeed wrappers are added separately), Perl, MATLAB and Octave, R, Fortran, COBOL, and Excel XLL (`AEROBASIC.TAS_FROM_CAS_U`).

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as tas_from_cas. Not complete: same method as tas_from_cas; the plain function is not complete.

### total_temperature_u

**In plain words:** Gives the total temperature from measured static temperature, Mach number and recovery factor, with its standard deviation.

**More detail:** First-order rule: `dTt/dT = 1 + r (g-1)/2 M^2`, `dTt/dM = T r (g-1) M`, `dTt/dr = T (g-1)/2 M^2`. The value is the plain result, bit for bit. Units: K, Mach without unit, factor without unit; the result is in K.

**How it fits:** One [Measured](#Measured) for each input, in the order of [total_temperature](#total_temperature). [total_temperature](#total_temperature) — the plain call.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::airspeed::total_temperature_u;
use ricemath_aero_basic::uncertain::Measured;
let m = |v, s| Measured::new(v, s).unwrap();
let r = total_temperature_u(m(223.15_f64, 0.5), m(0.8, 0.01), m(1.0, 0.0)).unwrap();
assert!((r.value - 251.7132).abs() < 1e-9 && r.std_dev > 0.0);
```

**It fails when:** `Plain` with the error of the plain call.

**Uncertain form:** this function is the uncertain form. Available in C (`rm_aero_basic_total_temperature_u` and `_propagate`, double and float), C#, Java, Python (in `_uncertain` over C; plain Python airspeed wrappers are added separately), Perl, MATLAB and Octave, R, Fortran, COBOL, and Excel XLL (`AEROBASIC.TOTAL_TEMPERATURE_U`).

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Sources:** Same method as total_temperature.

### sutherland_viscosity

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**More detail:** Units: `t` and `t_ref` in K, `mu_ref` in Pa s, `s` (Sutherland temperature) in K; the result is in Pa s. Valid range: `t`, `mu_ref`, `t_ref` greater than 0, `s >= 0`, all finite. Citation: Wikipedia "Temperature dependence of viscosity" (read 2026-12-24, via the task text).

**How it fits:** Give the constants of your gas from a source you trust. [kinematic_viscosity](#kinematic_viscosity) — divide by the density.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::viscosity::sutherland_viscosity;
let mu = sutherland_viscosity(300.0_f64, 1.716e-5, 273.15, 110.4).unwrap();
assert!((mu - 1.8459162511975804e-5).abs() < 1e-17);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### kinematic_viscosity

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**More detail:** Units: `mu` in Pa s, `density` in kg/m^3; the result is in m^2/s. Valid range: both greater than 0. Citation: the definition of the kinematic viscosity.

**How it fits:** Use with [sutherland_viscosity](#sutherland_viscosity). [reynolds_number](#reynolds_number) — uses `mu` and the density.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::viscosity::kinematic_viscosity;
assert_eq!(kinematic_viscosity(2.0e-5_f64, 2.0).unwrap(), 1.0e-5);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### reynolds_number

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**More detail:** Units: `density` in kg/m^3, `speed` in m/s, `length` in m, `mu` in Pa s; the result has no unit. Valid range: `speed >= 0`, the others greater than 0. Citation: the definition of the Reynolds number.

**How it fits:** Use the chord as the length for an airfoil. [reynolds_per_length](#reynolds_per_length) — from the Mach number.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::viscosity::reynolds_number;
let re = reynolds_number(1.225_f64, 50.0, 1.0, 1.8e-5).unwrap();
assert!((re - 3.402777777777778e6).abs() < 1e-3);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### reynolds_per_length

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**More detail:** `rho = P / (R T)`, `V = M sqrt(g R T)`. Units: `mach` without unit, `static_pressure` in Pa, `temperature` in K, `mu` in Pa s; the result is in 1/m. Valid range: `mach >= 0`, the others greater than 0. Citation: the definition of the Reynolds number; the ideal gas law.

**How it fits:** Multiply by the chord length. [reynolds_number](#reynolds_number) — from the speed.

**Result:** see the units above.

**Example:**
```rust
use ricemath_aero_basic::viscosity::reynolds_per_length;
let r = reynolds_per_length(0.0_f64, 101325.0, 288.15, 1.8e-5).unwrap();
assert_eq!(r, 0.0);
```

**It fails when:** [`Error::InvalidInput`] for a bad argument.

**Uncertain form:** none. This function takes plain numbers only. A first-order form was left out; see docs/expansion/airspeed-conversions-and-viscosity-rs.md.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.
