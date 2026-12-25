# ricemath-aero-basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb)

## In plain words

This library works out the shape of a wing section and the lift of a wing. You give a few numbers, such as thickness and angle, and it gives you outline points, lift and drag.

![A side view of a wing section (an airfoil) with the chord, the mean line, the camber, the thickness, the leading and trailing edges and the angle of attack marked](../images/airfoil-parts.svg)

**What you can do with it:**
- Draw the outline of a NACA 4-digit airfoil: [naca4_surface](#naca4_surface) gives the top and bottom points. [naca4_thickness_max](#naca4_thickness_max) finds the thickest place.
- Draw the 5-digit airfoils, the reflexed ones and the 6-series mean line: [naca5_surface](#naca5_surface), [naca5_reflex_camber](#naca5_reflex_camber) and [naca6_mean_line](#naca6_mean_line).
- Estimate the lift and the moment of a thin section in one step: [thin_naca4](#thin_naca4).
- Get exact answers for the Joukowski airfoil, to test your own code: [joukowski_lift](#joukowski_lift) and [joukowski_cp](#joukowski_cp).
- Find the lift, the moment and the surface pressure of any outline: [hess_smith](#hess_smith), fed by [naca4_nodes](#naca4_nodes).
- Size a straight wing for lift and induced drag: [lifting_line](#lifting_line) and [elliptic_wing](#elliptic_wing).
- Do the same for a wing that leans back: [vlm](#vlm) and [vlm_general](#vlm_general).
- Solve your own set of linear equations: [solve_dense](#solve_dense).

**Who uses it:**
- A student of <abbr title="the science of how air moves past solid shapes">aerodynamics</abbr> who wants to check a hand calculation against a known answer.
- A designer of a model glider or a <abbr title="a small aircraft with no pilot on board">drone</abbr> wing who needs the outline of a wing section.
- A designer of a [wind turbine](https://en.wikipedia.org/wiki/Wind_turbine) blade who wants a first estimate of lift before a long simulation.
- A programmer who writes a flow solver and needs exact test answers, such as the Joukowski functions.

**Main topics:**
- [NACA airfoil](https://en.wikipedia.org/wiki/NACA_airfoil): standard wing shapes that a few digits describe. The library has the 4-digit, 5-digit, reflexed 5-digit and 6-series mean line.
- [Thin-airfoil theory](https://en.wikipedia.org/wiki/Thin-airfoil_theory): a fast way to estimate lift and moment from the curve of the centre line.
- [Joukowsky transform](https://en.wikipedia.org/wiki/Joukowsky_transform): a map that turns a circle into an airfoil, so the flow around it is known exactly.
- **Panel method**, a kind of [boundary element method](https://en.wikipedia.org/wiki/Boundary_element_method): a way to find the flow around any airfoil by cutting its outline into short straight panels.
- [Lifting-line theory](https://en.wikipedia.org/wiki/Lifting-line_theory): a way to find the lift and the [induced drag](https://en.wikipedia.org/wiki/Lift-induced_drag) of a straight wing of finite span.
- [Vortex lattice method](https://en.wikipedia.org/wiki/Vortex_lattice_method): a way to find the same for a wing that leans back, with a grid of small vortices.
- [System of linear equations](https://en.wikipedia.org/wiki/System_of_linear_equations): the library solves them with [Gaussian elimination](https://en.wikipedia.org/wiki/Gaussian_elimination) and needs no extra memory.
- [SIMD](https://en.wikipedia.org/wiki/Single_instruction,_multiple_data): the batch functions can use it to do many inputs at once.

**A small example.** A NACA 0012 has a thickness of 12 percent of the chord. The half thickness at 30 percent of the chord is 0.0600173. A flat plate at an angle of 0.1 radian has a lift coefficient of 0.6283.

```rust
use ricemath_aero_basic::{TrailingEdge, naca4_thickness, thin_naca4};
let yt = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
// yt = 0.0600173 (half thickness, as a fraction of the chord)
let [_, cl, _, _] = thin_naca4(0.0_f64, 0.0, 0.1).unwrap();
// cl = 0.6283, which is 2 * pi * 0.1
```

**Limits.** The methods ignore the [boundary layer](https://en.wikipedia.org/wiki/Boundary_layer), [stall](https://en.wikipedia.org/wiki/Stall_(fluid_dynamics)) and [compressibility](https://en.wikipedia.org/wiki/Compressibility). The flow is <abbr title="Inviscid means the air has no friction; incompressible means its density does not change.">inviscid and incompressible</abbr>. All lengths are fractions of the chord (airfoils) or of the span (wings), and all angles are in radians. All functions run without a network and without asking the system for memory.

## Words to know

- **[Airfoil](https://en.wikipedia.org/wiki/Airfoil):** the shape of a wing, cut across and seen from the side.
- **[Chord](https://en.wikipedia.org/wiki/Chord_(aeronautics)):** the straight line from the front edge of an airfoil to the back edge. All lengths in the airfoil functions are fractions of the chord, so the chord is 1.
- **[Leading edge](https://en.wikipedia.org/wiki/Leading_edge) and [trailing edge](https://en.wikipedia.org/wiki/Trailing_edge):** the front edge and the back edge of an airfoil.
- **[Camber](https://en.wikipedia.org/wiki/Camber_(aerodynamics)):** how much the airfoil curves. A flat plate has no camber.
- **Mean line:** the curved line half way between the top surface and the bottom surface.
- **Half thickness:** the distance from the mean line to the top surface at one point.
- **[NACA airfoil](https://en.wikipedia.org/wiki/NACA_airfoil):** a standard airfoil family from the old US research group NACA. The 4-digit and 5-digit families have simple rules for their shape.
- **[Angle of attack](https://en.wikipedia.org/wiki/Angle_of_attack):** the angle between the chord and the direction of the air. This library takes it in radians.
- **[Radian](https://en.wikipedia.org/wiki/Radian):** a unit of angle. A half turn is about 3.14159 radians. To change degrees to radians, multiply by 0.0174533.
- **[Lift coefficient](https://en.wikipedia.org/wiki/Lift_coefficient) (CL):** lift as a number with no unit. It does not depend on the size of the wing or the speed of the air.
- **[Induced drag](https://en.wikipedia.org/wiki/Lift-induced_drag) (CDi):** the drag that comes from making lift on a wing of finite span. It is also given as a number with no unit.
- **[Moment coefficient](https://en.wikipedia.org/wiki/Pitching_moment):** a number with no unit that tells how much the lift tries to turn the airfoil.
- **[Pressure coefficient](https://en.wikipedia.org/wiki/Pressure_coefficient) (cp):** a number with no unit that tells how much the air pressure on the surface is above or below the pressure of the free air.
- **[Aspect ratio](https://en.wikipedia.org/wiki/Aspect_ratio_(aeronautics)):** the span of a wing squared, divided by its area. A long thin wing has a high aspect ratio.
- **Taper:** the tip chord divided by the root chord of a wing.
- **[Sweep](https://en.wikipedia.org/wiki/Swept_wing):** the angle at which the wing leans back, in radians.
- **[Washout](https://en.wikipedia.org/wiki/Washout_(aeronautics)):** a twist that gives the wing tip a lower angle than the wing root.
- **Span efficiency:** a number up to 1 that tells how close a wing is to the best possible induced drag. A value of 1 is the best.
- **[Dihedral](https://en.wikipedia.org/wiki/Dihedral_(aeronautics)):** the angle at which the wings tilt up (V shape) or down from level.
- **[Circulation](https://en.wikipedia.org/wiki/Circulation_(fluid_dynamics)):** the strength of the flow loop around an airfoil. It makes the lift.
- **[Kutta condition](https://en.wikipedia.org/wiki/Kutta_condition):** the rule that the air leaves the sharp back edge smoothly. It fixes the circulation.
- **Panel method** (a kind of [boundary element method](https://en.wikipedia.org/wiki/Boundary_element_method)): a way to find the flow around an airfoil. It cuts the outline into short straight panels.
- **[Horseshoe vortex](https://en.wikipedia.org/wiki/Horseshoe_vortex):** a vortex line with a bound part across the wing and two legs that run straight back.
- **[Fourier series](https://en.wikipedia.org/wiki/Fourier_series):** a sum of sine or cosine waves that builds up a curve.
- **Work buffer:** a block of numbers that you give to a function so that it has room to do its work. The library never asks the system for memory.

## How the parts fit together

![A map of the function groups: airfoil shape, then naca4_nodes, then hess_smith, with the exact Joukowski functions beside it for a check, the quick thin-airfoil estimates, the finite-wing methods, solve_dense and the batch functions](../images/call-map.svg)

- **Shape.** The `naca4_*`, `naca5_*`, `naca5_reflex_*` and `naca6_*` functions give the thickness, the mean line and the outline points of one airfoil.
  ![How naca4_surface builds a top point and a bottom point from a point of the mean line](../images/naca4-surface-point.svg)
- **Section flow.** The usual order is [naca4_nodes](#naca4_nodes), then [hess_smith](#hess_smith). Use [thin_naca4](#thin_naca4) first for a quick estimate.
- **Exact check.** The three `joukowski_*` functions give known answers for one shape. Compare them with the output of [hess_smith](#hess_smith).
- **Finite wing.** Use [lifting_line](#lifting_line) for a straight wing and [elliptic_wing](#elliptic_wing) for the best case. For a wing that leans back use [vlm](#vlm). Use [lifting_line_general](#lifting_line_general), [lifting_line_nonlinear](#lifting_line_nonlinear) and [vlm_general](#vlm_general) when you need more choices.
  ![A top view of a swept, tapered wing with six strips, a horseshoe vortex in each strip and a control point at three quarters of the chord](../images/wing-lattice.svg)
- **Linear solve.** [hess_smith](#hess_smith) and the wing methods call [solve_dense](#solve_dense). Call it yourself for equations of the same form.
- **Many inputs.** The `_batch` functions run the scalar functions over lists. [batch_kernel](#batch_kernel) says which method they use.

## Airfoil shapes: NACA 4-digit

### naca4_thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**More detail:** A NACA 4-digit name such as 2412 ends in two digits that give the thickness in percent of the chord, so 12 means `t = 0.12`. The half thickness is a [polynomial](https://en.wikipedia.org/wiki/Polynomial) in `sqrt(x)`: `yt = 5 t (0.2969 sqrt(x) - 0.1260 x - 0.3516 x^2 + 0.2843 x^3 + a4 x^4)`. The square-root term makes the nose round. The last coefficient `a4` is -0.1015 for an open back edge and -0.1036 for a closed one, so at `x = 1` the open edge keeps a half thickness of `0.0105 t` and the closed edge has none. For `t = 0.12` and `x = 0.3` the library gives 0.0600173 (a doc test of the library).

**How it fits:** Use [naca4_camber](#naca4_camber) for the curve of the centre line and [naca4_surface](#naca4_surface) to put thickness and curve together. To find the thickest point, use [naca4_thickness_max](#naca4_thickness_max). For many points in one call, use [naca4_thickness_batch](#naca4_thickness_batch).

**Inputs:**
- `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1.
- `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1.
- `te`: `TrailingEdge::Open` keeps a small thickness at the back edge. `TrailingEdge::Closed` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**It fails when:** `t` or `x` is not a finite number or is out of range.

**Uncertain form:** `naca4_thickness_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca4_thickness_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: t in (0,1], x in [0,1], te exact. Corners and jumps: E: x=0 square-root endpoint; te selects a polynomial. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses the polynomial that defines the NACA thickness.

### naca4_camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**More detail:** The mean line is the curve half way between the top and the bottom surface. For a NACA 4-digit airfoil it is two [parabolas](https://en.wikipedia.org/wiki/Parabola) that join at `x = p`: `yc = m / p^2 (2 p x - x^2)` ahead of the join and `yc = m / (1 - p)^2 (1 - 2 p + 2 p x - x^2)` behind it. The first digit of the name gives `m` (2 means `m = 0.02`) and the second digit gives `p` in tenths of the chord (4 means `p = 0.4`). The slope is `dyc/dx`. It is a plain ratio, not an angle, and it is 0 at `x = p`, where the height is `m` (for `m = 0.02`, `p = 0.4`, `x = 0.4` the library gives 0.02 and 0).

**How it fits:** Pair it with [naca4_thickness](#naca4_thickness), or call [naca4_surface](#naca4_surface), which does both. [thin_naca4](#thin_naca4) uses its slope to estimate lift, and [naca5_camber](#naca5_camber) is the 5-digit version. For many points use [naca4_camber_batch](#naca4_camber_batch).

**Inputs:**
- `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412.
- `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**It fails when:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

**Uncertain form:** `naca4_camber_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca4_camber_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: m in [0,0.5], p in [0,1), p>0 if m>0; x in [0,1]. Corners and jumps: C4: x=p; B: m=0. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses two parabolas that join at the place of the largest camber.

### naca4_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**More detail:** Take the point of the mean line at `x`, then walk one half thickness `yt` away from it, at a right angle to the line (the [normal](https://en.wikipedia.org/wiki/Normal_(geometry)) direction), once up and once down. With `theta = atan(slope)` the points are `xu = x - yt sin(theta)`, `yu = yc + yt cos(theta)`, `xl = x + yt sin(theta)` and `yl = yc - yt cos(theta)`. Where the mean line is steep, near the nose, the top point moves forward and the bottom point moves back, so `xu` and `xl` differ from `x`. For a flat symmetric section (`m = 0`) `xu` and `xl` equal `x` and `yu = -yl`. A NACA 2412 at `x = 0.3` has its top point above 0.07 and its bottom point below -0.04 (a doc test of the library).

**How it fits:** It combines [naca4_thickness](#naca4_thickness) and [naca4_camber](#naca4_camber). Call it for a list of `x` values to draw the outline. For the points of a panel method use [naca4_nodes](#naca4_nodes), which calls the same rule at cosine-spaced places.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `m`, `p`, `t` or `x` is not a finite number or is out of range.

**Uncertain form:** `naca4_surface_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca4_surface_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: camber limits; t in (0,1], te exact. Corners and jumps: S4: x=p; E: x=0; B: m=0; te exact. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### naca4_thickness_max

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**More detail:** A NACA 4-digit airfoil is thickest near 30 percent of the chord, and the thickness does not depend on the camber. The library finds the place where the slope of the thickness curve is zero with a [bisection search](https://en.wikipedia.org/wiki/Bisection_method) between 0.1 and 0.5. The answer is about `x = 0.2998` and a half thickness of `0.5001 t`. For `t = 0.12` with an open back edge the library gives `x = 0.299828` and a half thickness of 0.0600173 (a doc test of the library).

**How it fits:** Use it to label a section or to check the output of [naca4_thickness](#naca4_thickness). The half thickness at any other place comes from that function.

**Inputs:**
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**It fails when:** `t` is not a finite number or is out of range.

**Uncertain form:** `naca4_thickness_max_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca4_thickness_max_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: t in (0,1], te exact. Corners and jumps: No interior seam; te selects a polynomial; bisection rounds the root. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

## Airfoil shapes: NACA 5-digit

### naca5_constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**More detail:** In a name such as NACA 23012 the first digit `L` gives the design lift coefficient `design_cl = 0.15 L` and the second digit `P` gives the place `p = 0.05 P` of the largest camber (the third digit is 0 for the standard line). Here `m` is the place where the cubic part and the straight part of the mean line join. It solves `m (1 - sqrt(m / 3)) = p`, which the library finds with a [bisection search](https://en.wikipedia.org/wiki/Bisection_method). The scale `k1` is chosen so that [thin-airfoil theory](https://en.wikipedia.org/wiki/Thin-airfoil_theory) gives exactly the design lift coefficient (`p` starts at 0.05 because the closed form loses digits below it). The library computes both from these rules, not from a printed table, so the last digits can differ. For `design_cl = 0.3` and `p = 0.15` it gives `m = 0.202682` and `k1 = 15.9197` (a doc test of the library).

**How it fits:** You rarely need it alone: [naca5_camber](#naca5_camber) and [naca5_surface](#naca5_surface) compute these numbers for you. Call it when you want to see `m` and `k1`, or to build the curve yourself. [naca4_camber](#naca4_camber) is the 4-digit counterpart of the mean line.

**Inputs:**
- `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**It fails when:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

**Uncertain form:** `naca5_constants_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca5_constants_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: design_cl in (0,2], p in [0.05,0.4]. Corners and jumps: No interior seam; bisection rounds m. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### naca5_camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**More detail:** The mean line has two parts. Ahead of `x = m` it is a [cubic](https://en.wikipedia.org/wiki/Cubic_function): `yc = (k1 / 6) (x^3 - 3 m x^2 + m^2 (3 - m) x)`. Behind `x = m` it is a straight line: `yc = (k1 m^3 / 6) (1 - x)`. The constants `m` and `k1` come from [naca5_constants](#naca5_constants). The slope is the exact derivative of each part, so it is a plain ratio, not an angle. This function is for the standard 5-digit lines only, not the reflexed ones.

**How it fits:** It sets the curve for [naca5_surface](#naca5_surface). For the reflexed lines (221, 231, 241, 251) use [naca5_reflex_camber](#naca5_reflex_camber). The 4-digit version is [naca4_camber](#naca4_camber).

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**It fails when:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

**Uncertain form:** `naca5_camber_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca5_camber_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: constants limits; x in [0,1]. Corners and jumps: C5: x=m(p). At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses the two cubic parts of the standard mean line.

### naca5_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**More detail:** It takes the 5-digit mean line from [naca5_camber](#naca5_camber) and adds the NACA 4-digit half thickness at a right angle to that line, once up and once down. The method is the same as in [naca4_surface](#naca4_surface), so `xu` and `xl` differ from `x` where the line is steep. The thickness `t` follows the 4-digit rule, so a 5-digit airfoil with `t = 0.12` has the thickness of a NACA 0012. For `design_cl = 0.3`, `p = 0.15`, `t = 0.12` and `x = 0.3` the top point is above 0.04 and the bottom point is below 0 (a doc test of the library).

**How it fits:** Call it for a list of `x` values to draw the outline of the airfoil. [naca5_constants](#naca5_constants) and [naca4_thickness](#naca4_thickness) are the two parts it uses.

**Inputs:**
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.

**Uncertain form:** `naca5_surface_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `naca5_surface_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: constants limits; t in (0,1], x in [0,1], te exact. Corners and jumps: S5: x=m(p); E: x=0; te exact. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

## Thin airfoil theory

### thin_naca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**More detail:** [Thin-airfoil theory](https://en.wikipedia.org/wiki/Thin-airfoil_theory) treats the airfoil as its mean line. It changes the variable to `x = (1 - cos(th)) / 2` and sums the slope of the line against `cos(n th)` to get numbers `A_0`, `A_1` and `A_2`. Then `cl = 2 pi (alpha - alpha_l0)`, where `alpha_l0` is the angle of zero lift. The moments are `cm_le = -(pi / 2) (A_0 + A_1 - A_2 / 2)` about the leading edge and `cm_c4 = (pi / 4) (A_2 - A_1)` about the quarter chord. A flat plate (`m = 0`) has `alpha_l0 = 0` and `cl = 2 pi alpha`, so `alpha = 0.1` gives `cl = 0.6283` (a doc test of the library). The theory has no boundary layer and no stall, so use it for thin sections at small angles.

**How it fits:** It is the fast first check before [hess_smith](#hess_smith), which finds lift for any outline. [thin_naca4_fourier](#thin_naca4_fourier) gives the single terms `A_n` behind these numbers. [naca4_camber](#naca4_camber) gives the mean line that it uses.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**It fails when:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

**Uncertain form:** `thin_naca4_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `thin_naca4_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: camber m,p limits; alpha finite. Corners and jumps: T: break angle=1; B: m=0. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### thin_naca4_fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**More detail:** A [Fourier series](https://en.wikipedia.org/wiki/Fourier_series) writes a curve as a sum of cosine waves. Here the curve is the slope of the mean line, seen through `x = (1 - cos(th)) / 2`. The coefficient is `A_n = 2 I_n / pi`, with `I_n` the integral of the slope times `cos(n th)` from 0 to pi. The library uses a closed form of this integral, so it does not sum numbers and does not lose digits to a cancelling `1/n` term. The first terms matter most: `A_1` and `A_2` set the moment in [thin_naca4](#thin_naca4). A flat plate gives 0 (a doc test of the library).

**How it fits:** [thin_naca4](#thin_naca4) is built from these terms and gives the lift and moments directly. Use this function when you study the shape of the loading term by term.

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**It fails when:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

**Uncertain form:** `thin_naca4_fourier_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `thin_naca4_fourier_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: camber m,p limits; exact n in 1..=100000. Corners and jumps: B: m=0; n=1 versus n>=2 is exact mode selection. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

## Joukowski airfoil

### joukowski_point

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**More detail:** The [Joukowsky transform](https://en.wikipedia.org/wiki/Joukowsky_transform) `z = zeta + 1/zeta` turns a circle into an airfoil shape. The circle has its centre at `(-mux, muy)` and passes through `zeta = 1`, which becomes the back edge at `z = 2`. Its radius is `R = hypot(1 + mux, muy)`. With `mux = 0` and `muy = 0` the circle is the unit circle and the shape is a flat plate from -2 to 2. A larger `mux` makes the airfoil thicker and a larger `muy` makes it more curved. For `mux = 0.1`, `muy = 0` and `theta = 0` the library gives (2, 0) (a doc test of the library).

**How it fits:** Use [joukowski_lift](#joukowski_lift) and [joukowski_cp](#joukowski_cp) for the exact flow around the same shape. To feed a panel method with a NACA shape, use [naca4_nodes](#naca4_nodes) instead.

**Inputs:**
- `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness.
- `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber.
- `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**It fails when:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

**Uncertain form:** `joukowski_point_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `joukowski_point_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: mux,muy in [0,0.5], theta finite radians. Corners and jumps: No formula switch; map poles excluded by finite result check. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### joukowski_lift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**More detail:** The flow past the circle is known exactly, and the map carries it to the airfoil. The [Kutta condition](https://en.wikipedia.org/wiki/Kutta_condition) fixes the circulation so that the air leaves the back edge smoothly: `gamma = 4 pi R sin(alpha + beta)`, with `beta = atan2(muy, 1 + mux)`. The [Kutta-Joukowski theorem](https://en.wikipedia.org/wiki/Kutta%E2%80%93Joukowski_theorem) turns the circulation into lift, so `cl = 2 gamma / chord`. The chord is `2 - x_le`, where `x_le` is the front-most point of the shape. The library finds it with a bisection search. For `mux = 0`, `muy = 0` and `alpha = 0` the plate has `cl = 0`, chord 4 and `gamma = 0` (a doc test of the library).

**How it fits:** It gives the true answer that [hess_smith](#hess_smith) tries to match. [joukowski_cp](#joukowski_cp) gives the pressure and [joukowski_point](#joukowski_point) gives the outline.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**It fails when:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

**Uncertain form:** `joukowski_lift_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `joukowski_lift_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: mux,muy in [0,0.5], alpha finite radians. Corners and jumps: No interior model seam; chord extremum found by bisection. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### joukowski_cp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**More detail:** The pressure coefficient is `cp = 1 - (q / d)^2`. The number `q = 2 (sin(theta - alpha) + sin(alpha + beta))` is the air speed on the circle, with a free stream of speed 1. The number `d` is how much the map stretches lengths at that point of the circle. The air speed on the airfoil is `q / d`, and [Bernoulli's principle](https://en.wikipedia.org/wiki/Bernoulli%27s_principle) gives the pressure from the speed. At the back edge both `q` and `d` are 0, so the formula has no value there. For the flat plate at `alpha = 0` and `theta = pi/2` the library gives 0 (a doc test of the library).

**How it fits:** Compare it with the `cp` list from [hess_smith](#hess_smith). Use [joukowski_point](#joukowski_point) for the place on the outline and [joukowski_lift](#joukowski_lift) for the total lift.

**Inputs:**
- `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.
- `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**It fails when:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

**Uncertain form:** `joukowski_cp_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `joukowski_cp_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: mux,muy in [0,0.5], alpha,theta finite radians. Corners and jumps: J: zero map derivative at trailing edge; no limiting value substituted. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

## Panel method

### naca4_nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**More detail:** A panel method (a kind of [boundary element method](https://en.wikipedia.org/wiki/Boundary_element_method)) needs corner points. This function puts them at `x = sin^2(pi k / n)`. That is cosine spacing: the points are close together near the nose and the back edge, where the shape changes fast. Each point is the top or bottom point from [naca4_surface](#naca4_surface). The first and last points are the back edge and the middle point is the nose. For a NACA 0012 with 24 panels the library gives x = 1 for the first and last point and (0, 0) for the middle point (a doc test of the library).

**How it fits:** Pass the result to [hess_smith](#hess_smith) as `nodes`. The points use the same rule as [naca4_surface](#naca4_surface).

**Inputs:**
- `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.
- `out`: your list of points to fill. It needs one more point than the number of panels. The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000.

**Result:** nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**It fails when:** `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### hess_smith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**More detail:** The panel method (a kind of [boundary element method](https://en.wikipedia.org/wiki/Boundary_element_method)) replaces the outline by short straight panels. Each panel carries a source of constant strength, and one vortex of constant strength is shared by all panels. No air may pass through the surface at the middle of each panel, and the [Kutta condition](https://en.wikipedia.org/wiki/Kutta_condition) (the speeds along the first and the last panel add to zero) is the last equation. It solves the `n + 1` equations with [solve_dense](#solve_dense), and the pressure coefficient of each panel is `cp = 1 - v^2` (`v` is the speed along it). The lift comes out two ways (from the circulation and from the pressure), and the moment is about (0, 0), nose up positive. A small symmetric diamond at zero angle gives a lift near 0 (a doc test of the library).

**How it fits:** Build the points with [naca4_nodes](#naca4_nodes) for a NACA 4-digit airfoil. Check your result against the exact answers of [joukowski_lift](#joukowski_lift) and [joukowski_cp](#joukowski_cp). For a quick estimate without any panels use [thin_naca4](#thin_naca4).

**Inputs:**
- `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same.
- `alpha`: angle of attack in radians. It must be a finite number.
- `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers.
- `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**It fails when:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

## Finite wings

### lifting_line

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**More detail:** [Prandtl's lifting-line theory](https://en.wikipedia.org/wiki/Lifting-line_theory) treats the wing as a line of lift and writes its strength along the span as a [Fourier series](https://en.wikipedia.org/wiki/Fourier_series) of sines, `Gamma = 2 b U sum A_k sin(k th)`. The wing has span `b` and the chord is `c = c_r (1 - (1 - taper) |2 y / b|)`. The angle at each point is `alpha_root - washout |2 y / b|`, and `a0` is the lift slope of the section (2 pi for a thin airfoil). The library solves the equations at `n` points. Then `CL = pi AR A_1`, `CDi = pi AR sum k A_k^2` and the span efficiency is `e = A_1^2 / sum k A_k^2`. For AR 8, taper 0.4, root angle 0.1 and no washout, `e` is above 0.98 and at most 1 (a doc test of the library).

**How it fits:** [elliptic_wing](#elliptic_wing) is the closed-form best case (`e = 1`) that you can compare with. For a wing that leans back use [vlm](#vlm), and for different angles on the left and the right use [lifting_line_general](#lifting_line_general). The function calls [solve_dense](#solve_dense).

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

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### elliptic_wing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**More detail:** An [elliptical wing](https://en.wikipedia.org/wiki/Elliptical_wing) has the least [induced drag](https://en.wikipedia.org/wiki/Lift-induced_drag) that a wing of its span can have. Its lift is spread in the shape of an ellipse along the span. Then the formulas close: `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`. The span efficiency is exactly 1. A longer, thinner wing (higher `AR`) has less induced drag for the same lift.

**How it fits:** Use it as a quick estimate or to check [lifting_line](#lifting_line), which gives an efficiency of at most 1 for a tapered wing. For many wings in one call use [elliptic_wing_batch](#elliptic_wing_batch).

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0.
- `a0`: lift slope of the wing section, per radian, above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**It fails when:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

**Uncertain form:** `elliptic_wing_u` takes a measured number (value and standard deviation) for each real input, in the order of the plain call; `elliptic_wing_propagate` also gives the gradient. A `near_limit` warning names an input that is within two standard deviations of its limit. Limits: aspect_ratio>0, a0>0, alpha finite radians. Corners and jumps: No interior seam. At a jump that output is unavailable, with the reason, and the other outputs are normal. See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md).

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**More detail:** The [vortex lattice method](https://en.wikipedia.org/wiki/Vortex_lattice_method) cuts the span into `n` equal strips. Each strip has a [horseshoe vortex](https://en.wikipedia.org/wiki/Horseshoe_vortex): a bound segment on the quarter-chord line and two legs that run straight back. The [Biot-Savart law](https://en.wikipedia.org/wiki/Biot%E2%80%93Savart_law) gives the air speed that each vortex makes. The library asks that no air passes through the wing at the three-quarter-chord point of each strip, and it solves for the strength of each vortex. The span is 2 and the area is `4 / AR`. The lift is `CL = 2 sum Gamma (2 / n) / S` and the induced drag comes from the flow far behind the wing.

**How it fits:** [lifting_line](#lifting_line) is faster, but it has no sweep. For several rows along the chord, camber, dihedral or the pitching moment use [vlm_general](#vlm_general). The function calls [solve_dense](#solve_dense).

**Inputs:**
- `aspect_ratio`: span squared divided by area, no unit, above 0. The span is 2.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `sweep`: the angle of lean, in radians, from -1.4 to 1.4.
- `alpha`: angle of attack in radians. It must be a finite number.
- `n`: the number of strips along the span, an even number from 2 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**It fails when:** an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### vlm_general

**Availability:** Rust only.

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**More detail:** It builds the same [horseshoe vortex](https://en.wikipedia.org/wiki/Horseshoe_vortex) lattice as [vlm](#vlm), with more choices. With `Cosine` spacing the strips are narrow near the tips, where the load changes fast. Several rows along the chord let you give a camber slope at each control point. A positive [dihedral](https://en.wikipedia.org/wiki/Dihedral_(aeronautics)) makes the wing V-shaped. The pitching moment is `CM = 2 M / (S c_ref)` with the reference chord `c_ref = S / span`. For a flat wing the induced drag is the same as in `vlm`.

**How it fits:** Start with `VlmOptions::plain()`, which gives the same kind of answer as [vlm](#vlm), and add options one at a time. It calls [solve_dense](#solve_dense). This function is available in Rust.

**Inputs:**
- `aspect_ratio`, `taper`, `sweep`, `alpha`: as in `vlm`.
- `strips`: an even number from 2 to 100. `rows`: from 1 to 8 (`strips * rows` at most 200).
- `options`: `spacing` (`Equal` or `Cosine`), `dihedral` in radians (from -1.2 to 1.2), `camber_slope` (empty, or the slope of the camber line at each control point, `strips * rows` numbers from -1 to 1) and `moment_ref` (the point `[x, z]` of the moment, span is 2).
- `work`: a work buffer of at least `N * (N + 1)` numbers, `N = strips * rows`.

**Result:** three numbers with no unit: lift coefficient, induced drag coefficient and pitching moment coefficient (nose up is positive, reference chord is area divided by span).

**It fails when:** an input is out of range (the error names it), the equations have no single answer, or a result is not finite.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** One horseshoe vortex on each panel; the Biot-Savart law gives the influence; the flow must not pass through the surface at each control point. The derivation is in the module doc.

### lifting_line_general

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**More detail:** It uses the same sine series as [lifting_line](#lifting_line) with all integer terms, so the load may differ between the left and the right half of the wing. The span points are `y/b = -cos(pi (j + 1) / (n + 1)) / 2`. The results are `CL = pi AR A_1`, `CDi = pi AR sum k A_k^2` and the rolling moment `Cl = -pi AR A_2 / 4`. More upward lift on the positive side gives a positive rolling moment. Zero loading gives three zeros.

**How it fits:** Use [lifting_line](#lifting_line) when the wing is symmetric. For a section curve that is not a straight line use [lifting_line_nonlinear](#lifting_line_nonlinear). It calls [solve_dense](#solve_dense).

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

**Uncertain form:** none. This function takes plain numbers only.

**Method:** All sine terms of the unswept lifting-line equation. The section lift changes linearly with effective angle. Angles are relative to each section's zero-lift angle. This function is available in Rust.

### lifting_line_nonlinear

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**More detail:** Here the lift of a section is not a straight line in the angle. The function starts from zero circulation and repeats a [fixed-point iteration](https://en.wikipedia.org/wiki/Fixed-point_iteration). Each step moves the sine coefficients part of the way (the damping) toward the values that the section curve asks for. It stops when the largest difference in circulation, divided by `2 b U`, is below your tolerance. The library cannot promise convergence for every curve. A smaller damping often helps.

**How it fits:** It takes the wing and the angles as [lifting_line_general](#lifting_line_general) does, and adds your own section curve. For a linear curve, [lifting_line_general](#lifting_line_general) is faster.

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

**Uncertain form:** none. This function takes plain numbers only.

**Method:** Starts from zero circulation and uses damped updates of the full sine series. It checks the difference before damping. Sweep and section data tables are outside this function. This function is available in Rust.

## Linear equations

### solve_dense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**More detail:** It uses [Gaussian elimination](https://en.wikipedia.org/wiki/Gaussian_elimination) with partial pivoting. For each column it picks the row with the largest absolute value and swaps it up (a [pivot](https://en.wikipedia.org/wiki/Pivot_element)), then subtracts multiples of that row from the rows below. Back substitution then gives the unknowns. For `2 x + y = 3` and `x + 3 y = 5` the answer is x = 0.8 and y = 1.4 (a doc test of the library). It needs no extra memory: it works in your list.

**How it fits:** [hess_smith](#hess_smith), [lifting_line](#lifting_line) and [vlm](#vlm) all call it on their own equations. Call it when you have equations of the same form.

**Inputs:**
- `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers.
- `n`: the number of unknowns, 1 or more.

**Result:** nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**It fails when:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

**Uncertain form:** none. This function takes plain numbers only.

**Method:** It uses Gaussian elimination with row swaps.


## Batch functions

Input and result slices have equal lengths, including zero. Lanes keep scalar bits or errors. A `BatchError` reports a wrong length before any write. The trailing edge is shared.

### naca4_thickness_batch

**In plain words:** Finds the half thickness at each point in a list of airfoil inputs.

**More detail:** Each place in the lists is one lane. Lane `i` gives the same bits as a call of [naca4_thickness](#naca4_thickness) with `t[i]` and `x[i]`. An error in one lane stays in that lane and the other lanes still run. A wrong list length gives a `BatchError` before the function writes anything. On some processors the library may use [SIMD](https://en.wikipedia.org/wiki/Single_instruction,_multiple_data) instructions, with the same results.

**How it fits:** It is the list form of [naca4_thickness](#naca4_thickness). [batch_kernel](#batch_kernel) tells you which method runs. The same pattern is in [naca4_camber_batch](#naca4_camber_batch) and [elliptic_wing_batch](#elliptic_wing_batch).

**Uncertain form:** none. This function takes plain numbers only.

### naca4_camber_batch

**In plain words:** Finds the mean line height and slope at each point in a list of airfoil inputs.

**More detail:** Lane `i` gives the same answer as a call of [naca4_camber](#naca4_camber) with `m[i]`, `p[i]` and `x[i]`. Each lane holds its own result or its own error. The lists must have the same length as the output list, and zero is allowed. A wrong length gives a `BatchError` that names the first list with a wrong length.

**How it fits:** It is the list form of [naca4_camber](#naca4_camber). See also [naca4_thickness_batch](#naca4_thickness_batch) and [batch_kernel](#batch_kernel).

**Uncertain form:** none. This function takes plain numbers only.

### elliptic_wing_batch

**In plain words:** Finds the lift and induced drag for each elliptic wing in a list of wing inputs.

**More detail:** Lane `i` gives the same answer as a call of [elliptic_wing](#elliptic_wing) with `aspect_ratio[i]`, `a0[i]` and `alpha[i]`. It is useful for a sweep over aspect ratio or angle. An invalid lane gives an error in that lane only. The inputs are checked in argument order before anything is written.

**How it fits:** It is the list form of [elliptic_wing](#elliptic_wing). See also [naca4_thickness_batch](#naca4_thickness_batch) and [batch_kernel](#batch_kernel).

**Uncertain form:** none. This function takes plain numbers only.

### batch_kernel

**In plain words:** Tells you which method the batch functions use to process the list. It returns `"scalar"` without the feature `simd`, or with it on x86-64 when the processor has no AVX2. It returns `"avx2"` with the feature `simd` on x86-64 when the processor has AVX2. It returns `"neon"` with the feature `simd` on ARM64.

**More detail:** The batch functions run on one of several kernels. The answer is `"scalar"` in the default build: plain one-at-a-time code. With the feature `simd` on x86-64, the answer is `"avx2"` when the processor supports AVX2 and `"scalar"` otherwise; `"scalar"` also comes back when the crate is built without `std`. With the feature `simd` on ARM64, the answer is always `"neon"`. The kernel changes the speed and not the results.

**How it fits:** Call it once if you want to know what [naca4_thickness_batch](#naca4_thickness_batch), [naca4_camber_batch](#naca4_camber_batch) and [elliptic_wing_batch](#elliptic_wing_batch) will do on this machine.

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

**Languages:** these six functions are in Rust, C, C#, Java, Python, Perl, MATLAB and Octave, R and Fortran. They are not in COBOL and the Excel XLL yet; see docs/expansion/standard-atmosphere.md for the reason.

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
