# ricemath-aero-basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb)

## In plain words

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

## Words to know

- **Airfoil:** the shape of a wing, cut across and seen from the side.
- **Chord:** the straight line from the front edge of an airfoil to the back edge. All lengths in the airfoil functions are fractions of the chord, so the chord is 1.
- **Leading edge and trailing edge:** the front edge and the back edge of an airfoil.
- **Camber:** how much the airfoil curves. A flat plate has no camber.
- **Mean line:** the curved line half way between the top surface and the bottom surface.
- **Half thickness:** the distance from the mean line to the top surface at one point.
- **NACA airfoil:** a standard airfoil family from the old US research group NACA. The 4-digit and 5-digit families have simple rules for their shape.
- **Angle of attack:** the angle between the chord and the direction of the air. This library takes it in radians.
- **Radian:** a unit of angle. A half turn is about 3.14159 radians. To change degrees to radians, multiply by 0.0174533.
- **Lift coefficient (CL):** lift as a number with no unit. It does not depend on the size of the wing or the speed of the air.
- **Induced drag (CDi):** the drag that comes from making lift on a wing of finite span. It is also given as a number with no unit.
- **Moment coefficient:** a number with no unit that tells how much the lift tries to turn the airfoil.
- **Pressure coefficient (cp):** a number with no unit that tells how much the air pressure on the surface is above or below the pressure of the free air.
- **Aspect ratio:** the span of a wing squared, divided by its area. A long thin wing has a high aspect ratio.
- **Taper:** the tip chord divided by the root chord of a wing.
- **Sweep:** the angle at which the wing leans back, in radians.
- **Washout:** a twist that gives the wing tip a lower angle than the wing root.
- **Span efficiency:** a number up to 1 that tells how close a wing is to the best possible induced drag. A value of 1 is the best.
- **Panel method:** a way to find the flow around an airfoil. It cuts the outline into short straight panels.
- **Work buffer:** a block of numbers that you give to a function so that it has room to do its work. The library never asks the system for memory.

## Airfoil shapes: NACA 4-digit

### naca4_thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Inputs:**
- `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1.
- `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1.
- `te`: `TrailingEdge::Open` keeps a small thickness at the back edge. `TrailingEdge::Closed` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**It fails when:** `t` or `x` is not a finite number or is out of range.

**Method:** It uses the polynomial that defines the NACA thickness.

### naca4_camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412.
- `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**It fails when:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

**Method:** It uses two parabolas that join at the place of the largest camber.

### naca4_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `m`, `p`, `t` or `x` is not a finite number or is out of range.

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### naca4_thickness_max

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Inputs:**
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**It fails when:** `t` is not a finite number or is out of range.

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

## Airfoil shapes: NACA 5-digit

### naca5_constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Inputs:**
- `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**It fails when:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### naca5_camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**It fails when:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses the two cubic parts of the standard mean line.

### naca5_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

## Thin airfoil theory

### thin_naca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**It fails when:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### thin_naca4_fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**It fails when:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

## Joukowski airfoil

### joukowski_point

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Inputs:**
- `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness.
- `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber.
- `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**It fails when:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### joukowski_lift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**It fails when:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### joukowski_cp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.
- `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**It fails when:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

## Panel method

### naca4_nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.
- `out`: your list of points to fill. It needs one more point than the number of panels. The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000.

**Result:** nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**It fails when:** `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### hess_smith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Inputs:**
- `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same.
- `alpha`: angle of attack in radians. It must be a finite number.
- `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers.
- `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**It fails when:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

## Finite wings

### lifting_line

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `alpha_root`: angle of attack at the wing root, in radians.
- `washout`: twist that lowers the tip angle, in radians. A positive value lowers the tip.
- `a0`: lift slope of the wing section, per radian, above 0. A thin airfoil has about 6.28.
- `n`: the number of points along the half span, from 1 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**It fails when:** an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### elliptic_wing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `a0`: lift slope of the wing section, per radian, above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**It fails when:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0. The span is 2.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `sweep`: the angle of lean, in radians, from -1.4 to 1.4.
- `alpha`: angle of attack in radians. It must be a finite number.
- `n`: the number of strips along the span, an even number from 2 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**It fails when:** an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### vlm_general

**Availability:** Rust only.

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Inputs:**
- `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`.
- `strips`: an even number from 2 to 100. `rows`: from 1 to 8 (`strips * rows` at most 200).
- `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2).
- `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows`.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**It fails when:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

### lifting_line_general

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:** `lifting_line_general(aspect_ratio, taper, alpha, a0, work)`.

**Inputs:** Finite aspect ratio greater than zero; tip/root chord ratio from 0 to 10; 1 to 500 finite angles in radians; finite section lift slope greater than zero per radian. For angle index `j`, the span position is `y/b = -cos(pi*(j+1)/(n+1))/2`. Give a work buffer of at least `n*(n+1)` numbers.

**Result:** `[CL, CDi, Cl]`, three numbers with no units: lift, induced drag and rolling moment divided by dynamic pressure, wing area and span. Zero loading gives three zeros.

**Errors:** Invalid input names the first bad argument. A singular system or a result too large for the float type returns an error.

**Example:**

```rust
use ricemath_aero_basic::lifting_line_general::lifting_line_general;
let mut work = [0.0_f64; 12];
let result = lifting_line_general(8.0, 0.4, &[0.06, 0.1, 0.12], 6.0, &mut work).unwrap();
assert!(result[0] > 0.0 && result[2] > 0.0);
```

**Method:** All sine terms of the unswept lifting-line equation. The section lift changes linearly with effective angle. Angles are relative to each section's zero-lift angle. This function is available in Rust.

### lifting_line_nonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:** `lifting_line_nonlinear(aspect_ratio, taper, alpha, section, iteration, max_steps, work)`.

**Inputs:** The wing and angle inputs follow `lifting_line_general`. The section function takes a point index and effective angle in radians and returns section lift with no units. Give `[damping, tolerance]`: damping greater than zero and at most 1, and a positive tolerance, both finite. The tolerance is the largest allowed difference in circulation divided by `2*b*U`. Give a positive step limit and a work buffer of at least `2*n` numbers.

**Result:** `[CL, CDi, Cl]`, with the same units and signs as `lifting_line_general`.

**Errors:** Invalid input names the first bad argument. A nonfinite section value or calculation gives an error. The function returns a convergence error if it reaches the step limit. Some curves need smaller damping; convergence is not guaranteed.

**Example:**

```rust
use ricemath_aero_basic::lifting_line_general::lifting_line_nonlinear;
let mut work = [0.0_f64; 6];
let curve = |_: usize, angle: f64| 6.0 * angle / (1.0 + angle * angle);
let result = lifting_line_nonlinear(8.0, 0.4, &[0.06, 0.1, 0.12],
    curve, [0.1, 1e-10], 2000, &mut work).unwrap();
assert!(result[0] > 0.0);
```

**Method:** Starts from zero circulation and uses damped updates of the full sine series. It checks the difference before damping. Sweep and section data tables are outside this function. This function is available in Rust.

## Linear equations

### solve_dense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Inputs:**
- `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers.
- `n`: the number of unknowns, 1 or more.

**Result:** nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**It fails when:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

**Method:** It uses Gaussian elimination with row swaps.


## Batch functions

Input and result slices have equal lengths, including zero. Lanes keep scalar bits or errors. A `BatchError` reports a wrong length before any write. The trailing edge is shared.

### naca4_thickness_batch

**In plain words:** Finds the half thickness at each point in a list of airfoil inputs.

### naca4_camber_batch

**In plain words:** Finds the mean line height and slope at each point in a list of airfoil inputs.

### elliptic_wing_batch

**In plain words:** Finds the lift and induced drag for each elliptic wing in a list of wing inputs.

### batch_kernel

**In plain words:** Tells you which method the batch functions use to process the list. Returns `"scalar"`.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

## Airfoil shapes: reflexed NACA 5-digit and NACA 6-series

### naca5_reflex_camber

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**It fails when:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

### naca6_mean_line

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are not available.

**It fails when:** an input is out of range or not finite.

## Expanded wing methods

### lifting_line_general

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

### lifting_line_nonlinear

**In plain words:** Finds lift, induced drag and roll using a section lift curve supplied by the caller.

### vlm_general

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

