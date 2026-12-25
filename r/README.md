# ricemathaerobasic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up.

`ricemathaerobasic` is the R package of this library. It is for people who write R. You do not need to know Rust or C.
The package gives you airfoil shapes (NACA 4-digit and 5-digit, Joukowski), thin-airfoil theory, a panel method, and the lift and induced drag of finite wings (lifting line and vortex lattice).
The methods assume smooth, steady, incompressible air with no friction: no boundary layer and no stall.
The calculations run in a compiled C library, so the results are the same as in the other languages.

## Install
You need R and a C compiler. Build the C library once, then install the package from the `r` folder. Set `RICEMATH_AERO_BASIC_LIB_DIR` to the folder that holds the built C library.

```sh
cargo build --release -p ricemath-aero-basic-capi
RICEMATH_AERO_BASIC_LIB_DIR="$PWD/target/release" R CMD INSTALL r
```

## Quick start
```r
library(ricemathaerobasic)

half <- naca4_thickness(0.12, 0.3, "closed")
cat(sprintf("half thickness = %.5f\n", half))
```

```text
half thickness = 0.06001
```

All lengths are in chord units (the chord is the straight line from the front to the back of the airfoil). All angles are in radians.

## Functions
Each function takes plain numbers and gives a number, a vector, a matrix or a named list. The argument `te` is `"open"` (a small thickness at the back edge) or `"closed"` (a sharp back edge). `aerobasic_version()` gives the version of the library as text.

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

- **Call:** `elliptic_wing(aspect_ratio, a0, alpha)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `aspect_ratio` | none | span squared divided by area | above 0 |
  | `a0` | per radian | lift slope of the wing section | above 0 |
  | `alpha` | radian | angle of attack | finite |

- **Result:** A named list with `cl`, `cdi`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

- **Call:** `hess_smith(nodes, alpha)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `nodes` | one length unit | the corner points: a sequence of (x, y) pairs, or one flat sequence x0, y0, x1, y1, ... A tuple from `naca4_nodes` works | at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points are the same |
  | `alpha` | radian | angle of attack | finite |

- **Result:** A named list with `cl_circulation`, `cl_pressure`, `cm_origin`, `cp`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

- **Call:** `joukowski_cp(mux, muy, alpha, theta)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `mux` | none | sideways offset of the circle | 0 to 0.5 |
  | `muy` | none | up offset of the circle | 0 to 0.5 |
  | `alpha` | radian | angle of attack | finite |
  | `theta` | radian | the angle round the circle | finite. Do not use the back edge angle, where the formula has no value |

- **Result:** A single number.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

- **Call:** `joukowski_lift(mux, muy, alpha)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `mux` | none | sideways offset of the circle | 0 to 0.5 |
  | `muy` | none | up offset of the circle | 0 to 0.5 |
  | `alpha` | radian | angle of attack | finite |

- **Result:** A named list with `cl`, `chord`, `gamma`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

- **Call:** `joukowski_point(mux, muy, theta)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `mux` | none | the sideways offset of the circle. It sets the thickness | 0 to 0.5 |
  | `muy` | none | the up offset of the circle. It sets the camber | 0 to 0.5 |
  | `theta` | radian | the angle round the circle | finite |

- **Result:** A named list with `x`, `y`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

- **Call:** `lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `aspect_ratio` | none | span squared divided by area | above 0 |
  | `taper` | none | tip chord divided by root chord | 0 to 10 |
  | `alpha_root` | radian | angle of attack at the wing root | finite |
  | `washout` | radian | twist that lowers the tip angle. A positive value lowers the tip | finite |
  | `a0` | per radian | lift slope of the wing section. A thin airfoil has about 6.28 | above 0 |
  | `n` | none | the number of points along the half span | 1 to 500 |

- **Result:** A named list with `cl`, `cdi`, `e`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `naca4_camber(m, p, x)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `m` | chord | largest camber. Use 0.02 for a NACA 2412 | 0 to 0.5 |
  | `p` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `x` | chord | place along the chord | 0 to 1 |

- **Result:** A named list with `yc`, `slope`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

- **Call:** `naca4_nodes(m, p, t, n, te = "open")`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `m` | chord | largest camber | 0 to 0.5 |
  | `p` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `t` | chord | full thickness | above 0, at most 1 |
  | `te` | none | `"open"` keeps a small thickness at the back edge. `"closed"` makes it sharp | `"open"` or `"closed"` |
  | `n` | none | the number of panels | even, 4 to 100000 |

- **Result:** A numeric matrix with columns `x` and `y`; `n` panels give `n + 1` rows.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

- **Call:** `naca4_surface(m, p, t, x, te = "open")`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `m` | chord | largest camber | 0 to 0.5 |
  | `p` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `t` | chord | full thickness | above 0, at most 1 |
  | `x` | chord | place on the mean line | 0 to 1 |
  | `te` | none | `"open"` keeps a small thickness at the back edge. `"closed"` makes it sharp | `"open"` or `"closed"` |

- **Result:** A named list with `xu`, `yu`, `xl`, `yl`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

- **Call:** `naca4_thickness(t, x, te = "open")`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `t` | chord | full thickness. Use 0.12 for a NACA 0012 | above 0, at most 1 |
  | `x` | chord | place along the chord (0 is the front) | 0 to 1 |
  | `te` | none | `"open"` keeps a small thickness at the back edge. `"closed"` makes it sharp | `"open"` or `"closed"` |

- **Result:** A single number.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

- **Call:** `naca4_thickness_max(t, te = "open")`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `t` | chord | full thickness | above 0, at most 1 |
  | `te` | none | `"open"` keeps a small thickness at the back edge. `"closed"` makes it sharp | `"open"` or `"closed"` |

- **Result:** A named list with `x`, `thickness`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `naca5_camber(design_cl, p, x)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `design_cl` | none | design lift coefficient | above 0, at most 2 |
  | `p` | chord | place of the largest camber | 0.05 to 0.4 |
  | `x` | chord | place along the chord | 0 to 1 |

- **Result:** A named list with `yc`, `slope`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

- **Call:** `naca5_constants(design_cl, p)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `design_cl` | none | the lift coefficient that the curve is made for | above 0, at most 2 |
  | `p` | chord | place of the largest camber | 0.05 to 0.4 |

- **Result:** A named list with `m`, `k1`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

- **Call:** `naca5_surface(design_cl, p, t, x, te = "open")`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `design_cl` | none | design lift coefficient | above 0, at most 2 |
  | `p` | chord | place of the largest camber | 0.05 to 0.4 |
  | `t` | chord | full thickness | above 0, at most 1 |
  | `x` | chord | place on the mean line | 0 to 1 |
  | `te` | none | `"open"` keeps a small thickness at the back edge. `"closed"` makes it sharp | `"open"` or `"closed"` |

- **Result:** A named list with `xu`, `yu`, `xl`, `yl`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

- **Call:** `solve_dense(a, b)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `a` | none | the equations. Each of the `n` rows holds the `n` coefficients and then the right-hand side. Give a list of rows or one flat sequence | `n * (n + 1)` finite numbers |
  | `n` | none | the number of unknowns | 1 or more |

- **Result:** A numeric vector with the solution `x` of `a x = b`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

- **Call:** `thin_naca4(m, p, alpha)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `m` | chord | largest camber | 0 to 0.5 |
  | `p` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `alpha` | radian | angle of attack | finite |

- **Result:** A named list with `alpha_l0`, `cl`, `cm_le`, `cm_c4`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

- **Call:** `thin_naca4_fourier(m, p, n)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `m` | chord | largest camber | 0 to 0.5 |
  | `p` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `n` | none | the number of the term | whole number, 1 to 100000 |

- **Result:** A single number.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

- **Call:** `vlm(aspect_ratio, taper, sweep, alpha, n)`
- **Inputs:**

  | Name | Unit | Meaning | Limits |
  | --- | --- | --- | --- |
  | `aspect_ratio` | none | span squared divided by area. The span is 2 | above 0 |
  | `taper` | none | tip chord divided by root chord | 0 to 10 |
  | `sweep` | radian | the angle of lean | -1.4 to 1.4 |
  | `alpha` | radian | angle of attack | finite |
  | `n` | none | the number of strips along the span | even, 2 to 500 |

- **Result:** A named list with `cl`, `cdi`.
- **Errors:** an `aerobasic_error` when an input is NaN, infinite or out of its limits.

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch

The sections below describe the functions that this package has and that the sections above do not cover. The words after "In plain words" are the same as in [docs/pages/functions.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

### `vlm_general`

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:** `vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows = 1, spacing = "equal", dihedral = 0, camber_slope = numeric(0), moment_ref = c(0, 0))`

**Inputs:** - `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`. - `strips`: an even number from 2 to 100. `rows`: from 1 to 8 (`strips * rows` at most 200). - `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2). - `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows`.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**Errors:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Example:** the call has the form above.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

### `lifting_line_general`

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `lifting_line_general(aspect_ratio, taper, alpha, a0)`

**Inputs:** Finite aspect ratio greater than zero; tip/root chord ratio from 0 to 10; 1 to 500 finite angles in radians; finite section lift slope greater than zero per radian. For angle index `j`, the span position is `y/b = -cos(pi*(j+1)/(n+1))/2`. Give a work buffer of at least `n*(n+1)` numbers.

**Result:** `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Example:** the call has the form above.

**Method:** All sine terms of the unswept lifting-line equation. The section lift changes linearly with effective angle. Angles are relative to each section's zero-lift angle.

### `lifting_line_nonlinear`

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping = 0.5, tolerance = 1e-10, max_steps = 2000)`

**Inputs:** The wing and angle inputs follow `lifting_line_general`. The section function takes a point index and effective angle in radians and returns section lift with no units. Give `[damping, tolerance]`: damping greater than zero and at most 1, and a positive tolerance, both finite. The tolerance is the largest allowed difference in circulation divided by `2*b*U`. Give a positive step limit and a work buffer of at least `2*n` numbers.

**Result:** `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`.

**Errors:** An input that is not finite or is out of range gives the error of the language.

**Example:** the call has the form above.

**Method:** Starts from zero circulation and uses damped updates of the full sine series. It checks the difference before damping. Sweep and section data tables are outside this function.

### `naca5_reflex_camber`

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `naca5_reflex_camber(designation, design_cl, x)`

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**Errors:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

**Example:** the call has the form above.

**Method:** The method is the one of docs/pages/functions.md.

### `naca6_mean_line`

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `naca6_mean_line(a, design_cl, x)`

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are not available.

**Errors:** an input is out of range or not finite.

**Example:** the call has the form above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `kp_delta_star_ratio(lambda_)`

**Inputs:** `lambda`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_theta_ratio`

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `kp_theta_ratio(lambda_)`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_wall_shear_parameter`

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `kp_wall_shear_parameter(lambda_)`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `ludwieg_tillmann_cf`

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `ludwieg_tillmann_cf(h, re_theta)`

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**Errors:** an input is out of range or not finite. The field names the bad input.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_lambda`

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `thwaites_lambda(theta, nu, dudx)`

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**Errors:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_theta`

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `thwaites_theta(x, u, nu)`

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**Errors:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `standard_atmosphere`

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `standard_atmosphere(h)`

**Inputs:** - `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** `h` is not a finite number or is outside -5000 to 84852.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

### `geopotential_altitude`

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `geopotential_altitude(z, r0 = 6356766)`

**Inputs:** - `z`: geometric altitude in metres, above `-r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `geometric_altitude`

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `geometric_altitude(h, r0 = 6356766)`

**Inputs:** - `h`: geopotential altitude in metres, below `r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `pressure_altitude`

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `pressure_altitude(p)`

**Inputs:** - `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `p` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer pressure law.

### `density_altitude`

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `density_altitude(rho)`

**Inputs:** - `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `rho` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer density law.

### `prandtl_glauert`

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `prandtl_glauert(value, mach)`

**Inputs:** - `value`: a pressure coefficient or a lift slope, no unit. - `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Errors:** `value` is not finite, or `mach` is not in 0 to below 1.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the Prandtl-Glauert rule.

### `impact_pressure_gamma`

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Call:** `impact_pressure_gamma(mach, static_pressure, gamma)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument; [`Error::NotFinite`] for an overflow.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `impact_pressure`

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Call:** `impact_pressure(mach, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `mach_from_impact_pressure_gamma`

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Call:** `mach_from_impact_pressure_gamma(qc, static_pressure, gamma)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `mach_from_impact_pressure`

**In plain words:** Gives the Mach number from the impact pressure of air.

**Call:** `mach_from_impact_pressure(qc, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `cas_from_mach`

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Call:** `cas_from_mach(mach, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `mach_from_cas`

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `mach_from_cas(cas, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `tas_from_mach`

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Call:** `tas_from_mach(mach, temperature)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `mach_from_tas`

**In plain words:** Gives the Mach number from the true airspeed.

**Call:** `mach_from_tas(tas, temperature)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `cas_from_tas`

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Call:** `cas_from_tas(tas, static_pressure, temperature)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `tas_from_cas`

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Call:** `tas_from_cas(cas, static_pressure, temperature)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `eas_from_mach`

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Call:** `eas_from_mach(mach, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `eas_from_tas`

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Call:** `eas_from_tas(tas, density)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `tas_from_eas`

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Call:** `tas_from_eas(eas, density)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `eas_from_cas`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `eas_from_cas(cas, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `dynamic_pressure_gamma`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Call:** `dynamic_pressure_gamma(mach, static_pressure, gamma)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `dynamic_pressure`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Call:** `dynamic_pressure(mach, static_pressure)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `dynamic_pressure_from_tas`

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Call:** `dynamic_pressure_from_tas(tas, density)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `compressibility_ratio`

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Call:** `compressibility_ratio(mach)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `total_temperature`

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Call:** `total_temperature(static_temperature, mach, recovery_factor)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `static_temperature`

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Call:** `static_temperature(total_temperature, mach, recovery_factor)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `knots_to_ms`

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Call:** `knots_to_ms(knots)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `knots` is not finite.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `feet_to_m`

**In plain words:** Gives metres from feet (0.3048, exact).

**Call:** `feet_to_m(feet)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `feet` is not finite.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `impact_pressure_at_altitude`

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `impact_pressure_at_altitude(mach, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `cas_from_mach_at_altitude`

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `cas_from_mach_at_altitude(mach, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range, or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `mach_from_cas_at_altitude`

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `mach_from_cas_at_altitude(cas, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `tas_from_mach_at_altitude`

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `tas_from_mach_at_altitude(mach, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `tas_from_cas_at_altitude`

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `tas_from_cas_at_altitude(cas, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `cas_from_tas_at_altitude`

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `cas_from_tas_at_altitude(tas, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `tas`, an altitude out of range or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `eas_from_cas_at_altitude`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `eas_from_cas_at_altitude(cas, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `dynamic_pressure_at_altitude`

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `dynamic_pressure_at_altitude(mach, altitude)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `sutherland_viscosity`

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Call:** `sutherland_viscosity(t, mu_ref, t_ref, s)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `kinematic_viscosity`

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Call:** `kinematic_viscosity(mu, density)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `reynolds_number`

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Call:** `reynolds_number(density, speed, length, mu)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `reynolds_per_length`

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Call:** `reynolds_per_length(mach, static_pressure, temperature, mu)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.


## Errors
When the C library rejects an input, the function stops with an error of class `aerobasic_error`. The message starts with the kind of fault and the name of the input, for example `invalid_input (a): the matrix must be square and fit b`. The error also has the fields `kind`, `field` and `status`. R goes on running, so you can catch the error with `tryCatch`.

```r
e <- tryCatch(naca4_thickness(1.5, 0.5), error = function(e) e)
e$kind
```

```text
[1] "invalid_input"
```

A number that is NaN, infinite or out of its limits gives `invalid_input`. A matrix with no solution gives an error, not a wrong answer.

## Release notes
### 0.1.1
First release of the R package. It has the same functions as the C library, except the batch functions.

## Source
The source is in the folder [r](https://github.com/ricemath/ricemath-aero-basic/tree/main/r).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

## Calls added for the reflexed, 6-series and wing functions

These calls return a named list. A bad input gives an `aerobasic_error`.

| Call | Inputs | Result |
| --- | --- | --- |
| `naca5_reflex_constants(designation)` | whole number 221, 231, 241 or 251 | `m`, `k1`, `k2_k1` |
| `naca5_reflex_camber(designation, design_cl, x)` | number, lift coefficient, chord fraction | `yc`, `slope` |
| `naca5_reflex_surface(designation, design_cl, t, x, te = "open")` | as above, thickness | `xu`, `yu`, `xl`, `yl` |
| `naca6_mean_line(a, design_cl, x)` | loading fraction `a`, lift coefficient, chord fraction | `yc`, `slope` |
| `naca6_mean_line_g_h(a)` | loading fraction `a` | `g`, `h` |
| `standard_atmosphere(h)` | geopotential altitude in m, -5000 to 84852 | `temperature` K, `pressure` Pa, `density` kg/m^3, `speed_of_sound` m/s |
| `geopotential_altitude(z, r0 = 6356766)` | geometric altitude m, earth radius m | altitude in m |
| `geometric_altitude(h, r0 = 6356766)` | geopotential altitude m, earth radius m | altitude in m |
| `pressure_altitude(p)` | standard pressure in Pa | altitude in m |
| `density_altitude(rho)` | standard density in kg/m^3 | altitude in m |
| `prandtl_glauert(value, mach)` | incompressible value, Mach number below 1 | corrected value |
| `impact_pressure_gamma(mach, static_pressure, gamma)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `impact_pressure_gamma`; `mach` has no unit | one number |
| `impact_pressure(mach, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `impact_pressure`; `mach` has no unit | one number |
| `mach_from_impact_pressure_gamma(qc, static_pressure, gamma)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `mach_from_impact_pressure_gamma`; `mach` has no unit | one number |
| `mach_from_impact_pressure(qc, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `mach_from_impact_pressure`; `mach` has no unit | one number |
| `cas_from_mach(mach, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `cas_from_mach`; `mach` has no unit | one number |
| `mach_from_cas(cas, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `mach_from_cas`; `mach` has no unit | one number |
| `tas_from_mach(mach, temperature)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `tas_from_mach`; `mach` has no unit | one number |
| `mach_from_tas(tas, temperature)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `mach_from_tas`; `mach` has no unit | one number |
| `cas_from_tas(tas, static_pressure, temperature)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `cas_from_tas`; `mach` has no unit | one number |
| `tas_from_cas(cas, static_pressure, temperature)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `tas_from_cas`; `mach` has no unit | one number |
| `eas_from_mach(mach, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `eas_from_mach`; `mach` has no unit | one number |
| `eas_from_tas(tas, density)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `eas_from_tas`; `mach` has no unit | one number |
| `tas_from_eas(eas, density)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `tas_from_eas`; `mach` has no unit | one number |
| `eas_from_cas(cas, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `eas_from_cas`; `mach` has no unit | one number |
| `dynamic_pressure_gamma(mach, static_pressure, gamma)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `dynamic_pressure_gamma`; `mach` has no unit | one number |
| `dynamic_pressure(mach, static_pressure)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `dynamic_pressure`; `mach` has no unit | one number |
| `dynamic_pressure_from_tas(tas, density)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `dynamic_pressure_from_tas`; `mach` has no unit | one number |
| `compressibility_ratio(mach)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `compressibility_ratio`; `mach` has no unit | one number |
| `total_temperature(static_temperature, mach, recovery_factor)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `total_temperature`; `mach` has no unit | one number |
| `static_temperature(total_temperature, mach, recovery_factor)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `static_temperature`; `mach` has no unit | one number |
| `knots_to_ms(knots)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `knots_to_ms`; `mach` has no unit | one number |
| `feet_to_m(feet)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `feet_to_m`; `mach` has no unit | one number |
| `impact_pressure_at_altitude(mach, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `impact_pressure_at_altitude`; `mach` has no unit | one number |
| `cas_from_mach_at_altitude(mach, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `cas_from_mach_at_altitude`; `mach` has no unit | one number |
| `mach_from_cas_at_altitude(cas, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `mach_from_cas_at_altitude`; `mach` has no unit | one number |
| `tas_from_mach_at_altitude(mach, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `tas_from_mach_at_altitude`; `mach` has no unit | one number |
| `tas_from_cas_at_altitude(cas, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `tas_from_cas_at_altitude`; `mach` has no unit | one number |
| `cas_from_tas_at_altitude(tas, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `cas_from_tas_at_altitude`; `mach` has no unit | one number |
| `eas_from_cas_at_altitude(cas, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `eas_from_cas_at_altitude`; `mach` has no unit | one number |
| `dynamic_pressure_at_altitude(mach, altitude)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `dynamic_pressure_at_altitude`; `mach` has no unit | one number |
| `sutherland_viscosity(t, mu_ref, t_ref, s)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `sutherland_viscosity`; `mach` has no unit | one number |
| `kinematic_viscosity(mu, density)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `kinematic_viscosity`; `mach` has no unit | one number |
| `reynolds_number(density, speed, length, mu)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `reynolds_number`; `mach` has no unit | one number |
| `reynolds_per_length(mach, static_pressure, temperature, mu)` | SI units: Pa, K, m, m/s, kg/m^3 as in the Rust function `reynolds_per_length`; `mach` has no unit | one number |
| `vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows = 1, spacing = "equal", dihedral = 0, camber_slope = numeric(0), moment_ref = c(0, 0))` | angles in radians | `cl`, `cdi`, `cm` |
| `lifting_line_general(aspect_ratio, taper, alpha, a0)` | `alpha` is a vector of station angles in radians | `cl`, `cdi`, `roll` |
| `lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping = 0.5, tolerance = 1e-10, max_steps = 2000)` | `section(station, angle)` gives the section lift | `cl`, `cdi`, `roll` |

An error in `section` is caught. It gives an `aerobasic_error` of kind `not_finite`.
The example outputs of these calls are not on this page yet.

## Uncertain numbers

The functions with scalar inputs also take S3 objects of class `uncertain`, mixed with plain numbers,
in the same argument order. The nominal value and the standard deviation come from the caller's
`nominal()` and `std_dev()`; a caller's `covariance(a, b)` gives the correlations. Each result is
`value + sum(g * (x - nominal(x)))` in the caller's operators. A near limit gives a warning of class
`near_limit`. An unavailable field is `NA`, with the reason in `attr(result, "unavailable")`. A
negative, infinite or NaN `std_dev` stops with an `aerobasic_error` that names `std_dev`. Batch
functions (`solve_dense`, `naca4_nodes`, `hess_smith`, `thwaites_theta`, `lifting_line`, `vlm`,
`vlm_general`, `lifting_line_general`, `lifting_line_nonlinear`, `naca5_reflex_constants`) give an
`aerobasic_type_error`. The tests are in `r/tests/testthat/test-uncertain.R`.

Side by side, with the same argument order (`t` is an `uncertain` object with a nominal value and a `std_dev`):

```r
plain <- naca4_thickness(0.12, 0.3)   # plain call
tracked <- naca4_thickness(t, 0.3)    # call with an uncertain number
```

Plain calls do not change.

For when to use uncertain numbers, how a warning looks and which outputs can be unavailable, see the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).
