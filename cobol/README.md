# ricemath-aero-basic for COBOL

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. You give the library a few numbers, such as thickness and angle. It gives you outline points, lift and drag.

The COBOL binding is for people who write GnuCOBOL programs. You do not need to know Rust. Your program calls the C library of this project with `CALL`.

The methods assume smooth, steady, incompressible air with no friction: no boundary layer and no stall.

## Number types

The C forms ending in `_ratio` and `_i64` are not exposed here: the forms of this language come with its own task. This applies only when the C header also declares the plain function.

## Install

You need GnuCOBOL 3 or newer (`cobc`), a C compiler and Rust with `cargo`.

1. Build the C library from the source folder:

```sh
cargo build --release --manifest-path capi/Cargo.toml
```

2. Compile your program with the copybooks of the `cobol/copy` folder and link the static library:

```sh
cobc -x -free -I cobol/copy -o myprogram myprogram.cob \
  target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm
```

- Lengths are fractions of the chord, and angles are in radians.
- `COPY "rm-aerobasic.cpy"` gives you the status codes and the error record `RM-ERROR`.
- Pass a `double` as `COMP-2` and a `float` as `COMP-1`. Pass a 32-bit integer as `PIC S9(9) COMP-5`, and a length as `PIC 9(18) COMP-5`.
- Pass numbers `BY VALUE` where the C function takes a number. Pass result tables and `RM-ERROR` `BY REFERENCE`.

## Quick start

This program prints the half thickness of a NACA 0012 airfoil at 30% of the chord. It is the file `cobol/examples/thickness.cob`.

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THICKNESS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "rm-aerobasic.cpy".
       01 WS-T COMP-2 VALUE 0.12.
       01 WS-X COMP-2 VALUE 0.3.
       01 WS-EDGE PIC S9(9) COMP-5 VALUE 0.
       01 WS-OUT COMP-2.
       01 WS-RC PIC S9(9) COMP-5.
       01 WS-SHOW PIC 9.9999999.
       PROCEDURE DIVISION.
           CALL STATIC "rm_aerobasic_naca4_thickness"
               USING BY VALUE WS-T WS-X WS-EDGE
                     BY REFERENCE WS-OUT RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = RM-OK
               DISPLAY "error " WS-RC " " FUNCTION TRIM(RM-REASON)
               STOP RUN
           END-IF
           MOVE WS-OUT TO WS-SHOW
           DISPLAY "half thickness " WS-SHOW
           STOP RUN.
```

It prints:

```text
half thickness 0.0600172
```

## How to read an error

Every function returns a status code. The code 0 (`RM-OK`) means success. Any other code means that the function did not write a result.

| Code | Name | Meaning |
|------|------|---------|
| 0 | `RM-OK` | The call worked. |
| 1 | `RM-INVALID-INPUT` | An input is out of range. |
| 2 | `RM-NOT-FINITE` | An input is not a finite number. |
| 3 | `RM-NOT-CONVERGED` | An iteration did not settle. |
| 4 | `RM-SINGULAR` | The equations have no single answer. |
| 5 | `RM-NULL-POINTER` | A pointer was null. |
| 6 | `RM-PANIC` | The library stopped on an internal fault. |
| 7 | `RM-UNKNOWN` | An unknown fault. |

The last argument of each function is the record `RM-ERROR`. When the code is not 0, `RM-FIELD` names the input at fault and `RM-REASON` gives the reason in words. `RM-EXPECTED-VALUE` and `RM-FOUND-VALUE` hold the number that was wanted and the number that was given, when the bits in `RM-SET` say so. The function `rm_aerobasic_error_kind` turns a code into one of the kinds above, and `rm_aerobasic_error_kind_name` gives its name.

## Functions

Each function of the C library has a name that starts with `rm_aerobasic_`. The sections below use the short name. The section of a function gives its inputs, units and result. A function that writes more than one number writes them to a table of `COMP-2`, in the order of the result.

### elliptic_wing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `CALL STATIC "rm_aerobasic_elliptic_wing"`. The f32 form is `rm_aerobasic_elliptic_wing_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0.
- `a0`: lift slope of the wing section, per radian, above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**It fails when:** `aspect_ratio` or `a0` is not a finite number above 0, `alpha` is not finite, or a result is not finite.

### hess_smith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `CALL STATIC "rm_aerobasic_hess_smith"`. The f32 form is `rm_aerobasic_hess_smith_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `nodes`: the corner points as x and y pairs, in one length unit. You need at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points may be the same.
- `alpha`: angle of attack in radians. It must be a finite number.
- `work`: a work buffer. With `n` panels (the number of points minus 1), it needs at least `(n + 1) * (n + 2)` numbers.
- `cp`: your list for the pressure coefficients. It must have exactly `n` entries.

**Result:** three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**It fails when:** there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, `work` or `cp` has a wrong size, the equations have no single answer, or a result is not finite.

### joukowski_cp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `CALL STATIC "rm_aerobasic_joukowski_cp"`. The f32 form is `rm_aerobasic_joukowski_cp_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.
- `theta`: the angle round the circle, in radians. Do not use the back edge angle, where the formula has no value.

**Result:** the pressure coefficient, with no unit. The air speed is 1.

**It fails when:** `mux`, `muy`, `alpha` or `theta` is not a finite number or is out of range, or the result is not finite (for example at the back edge).

### joukowski_lift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `CALL STATIC "rm_aerobasic_joukowski_lift"`. The f32 form is `rm_aerobasic_joukowski_lift_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `mux`: sideways offset of the circle, from 0 to 0.5.
- `muy`: up offset of the circle, from 0 to 0.5.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**It fails when:** `mux`, `muy` or `alpha` is not a finite number or is out of range, the search for the front edge does not converge, or a result is not finite.

### joukowski_point

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `CALL STATIC "rm_aerobasic_joukowski_point"`. The f32 form is `rm_aerobasic_joukowski_point_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `mux`: the sideways offset of the circle, from 0 to 0.5. It sets the thickness.
- `muy`: the up offset of the circle, from 0 to 0.5. It sets the camber.
- `theta`: the angle round the circle, in radians. It must be a finite number.

**Result:** two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**It fails when:** `mux`, `muy` or `theta` is not a finite number or is out of range, or a result is not finite.

### lifting_line

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `CALL STATIC "rm_aerobasic_lifting_line"`. The f32 form is `rm_aerobasic_lifting_line_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `alpha_root`: angle of attack at the wing root, in radians.
- `washout`: twist that lowers the tip angle, in radians. A positive value lowers the tip.
- `a0`: lift slope of the wing section, per radian, above 0. A thin airfoil has about 6.28.
- `n`: the number of points along the half span, from 1 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**It fails when:** an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or the result is not finite (for example when the lift is zero, so the efficiency has no value).

### lifting_line_general

**In plain words:** Tells you the lift, the induced drag and the rolling moment of a straight wing when the angle of attack is not the same along the span. You give one angle for each station. You need it for a wing with a twist that is not a straight line.

**Call:** `CALL STATIC "rm_aerobasic_lifting_line_general"`. The f32 form is `rm_aerobasic_lifting_line_general_f32`, with COMP-1 in place of COMP-2. The call is `BY VALUE aspect_ratio taper`, then `BY REFERENCE` the table of station angles, then `BY VALUE alpha_len a0`, then `BY REFERENCE` the work table, `BY VALUE work_len`, then `BY REFERENCE` the result table and the error record. The program `cobol/tests/rm-replay.cob` replays `tests/data/lifting_line_general.tsv` with this call.

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0.
- `taper`: tip chord divided by root chord, no unit.
- `alpha`: a table of `alpha_len` station angles in radians, one for each point along the half span.
- `a0`: lift slope of the wing section, per radian, above 0.
- `work`: a work buffer of at least `alpha_len * (alpha_len + 1)` numbers.

**Result:** three numbers: the lift coefficient, the induced drag coefficient and the rolling moment coefficient.

**It fails when:** an input is not a finite number or is out of range, `work` is too short, the equations have no single answer, or a result is not finite.

### naca4_camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `CALL STATIC "rm_aerobasic_naca4_camber"`. The f32 form is `rm_aerobasic_naca4_camber_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `m`: largest camber as a fraction of the chord, no unit. It must be from 0 to 0.5. Use 0.02 for a NACA 2412.
- `p`: place of the largest camber as a fraction of the chord. It must be from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**It fails when:** `m`, `p` or `x` is not a finite number or is out of range, or `p` is 0 while `m` is above 0.

### naca4_nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `CALL STATIC "rm_aerobasic_naca4_nodes"`. The f32 form is `rm_aerobasic_naca4_nodes_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.
- `out`: your list of points to fill. It needs one more point than the number of panels. The number of panels is the length of `out` minus 1. It must be even and from 4 to 100000.

**Result:** nothing. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**It fails when:** `m`, `p` or `t` is out of range, `out` has a wrong length, or a coordinate is not finite. It writes nothing when an input check fails.

### naca4_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `CALL STATIC "rm_aerobasic_naca4_surface"`. The f32 form is `rm_aerobasic_naca4_surface_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `m`, `p`, `t` or `x` is not a finite number or is out of range.

### naca4_thickness

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `CALL STATIC "rm_aerobasic_naca4_thickness"`. The f32 form is `rm_aerobasic_naca4_thickness_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `t`: full thickness as a fraction of the chord, no unit. Use 0.12 for a NACA 0012. It must be above 0 and at most 1.
- `x`: place along the chord, no unit. It runs from 0 at the front to 1 at the back. It must be from 0 to 1.
- `te`: `TrailingEdge::Open` keeps a small thickness at the back edge. `TrailingEdge::Closed` makes the back edge sharp.

**Result:** the half thickness, as a fraction of the chord.

**It fails when:** `t` or `x` is not a finite number or is out of range.

### naca4_thickness_max

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `CALL STATIC "rm_aerobasic_naca4_thickness_max"`. The f32 form is `rm_aerobasic_naca4_thickness_max_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `te`: open or closed back edge.

**Result:** two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.

**It fails when:** `t` is not a finite number or is out of range.

### naca5_camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `CALL STATIC "rm_aerobasic_naca5_camber"`. The f32 form is `rm_aerobasic_naca5_camber_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**It fails when:** `design_cl`, `p` or `x` is not a finite number or is out of range, or a result is not finite.

### naca5_constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `CALL STATIC "rm_aerobasic_naca5_constants"`. The f32 form is `rm_aerobasic_naca5_constants_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `design_cl`: the lift coefficient that the curve is made for, no unit, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.

**Result:** two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**It fails when:** `design_cl` or `p` is not a finite number or is out of range, or a result is not finite.

### naca5_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `CALL STATIC "rm_aerobasic_naca5_surface"`. The f32 form is `rm_aerobasic_naca5_surface_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `design_cl`: design lift coefficient, above 0 and at most 2.
- `p`: place of the largest camber, fraction of the chord, from 0.05 to 0.4.
- `t`: full thickness, fraction of the chord, above 0 and at most 1.
- `x`: place on the mean line, from 0 to 1.
- `te`: open or closed back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** `design_cl`, `p`, `t` or `x` is not a finite number or is out of range, or a result is not finite.

### naca5_reflex_constants

**In plain words:** Gives you the three numbers that set the curve of a reflexed NACA 5-digit airfoil (a curve whose back part bends up). You need them when you want to build the curve yourself.

**Call:** `CALL STATIC "rm_aerobasic_naca5_reflex_constants"`. The f32 form is `rm_aerobasic_naca5_reflex_constants_f32`, with COMP-1 in place of COMP-2. Pass `designation` `BY VALUE` as a 32-bit integer, then the result table and the error record `BY REFERENCE`.

**Inputs:** - `designation`: the three digits of the reflexed series as one whole number, for example 221.

**Result:** three numbers: `m`, `k1` and the ratio `k2/k1`. The number `m` is the place where the two parts of the curve join.

**It fails when:** `designation` is not one of the reflexed designations, or a result is not finite.

### naca5_reflex_camber

**In plain words:** Tells you the height and the slope of the centre line of a reflexed NACA 5-digit airfoil at one place along the chord.

**Call:** `CALL STATIC "rm_aerobasic_naca5_reflex_camber"`. The f32 form is `rm_aerobasic_naca5_reflex_camber_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `designation`: the reflexed designation, as for `naca5_reflex_constants`.
- `design_cl`: design lift coefficient, no unit.
- `x`: place along the chord, from 0 to 1.

**Result:** two numbers: the height of the mean line and its slope. The slope has no unit.

**It fails when:** an input is not a finite number or is out of range, or a result is not finite.

### naca5_reflex_surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a reflexed NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `CALL STATIC "rm_aerobasic_naca5_reflex_surface"`. The f32 form is `rm_aerobasic_naca5_reflex_surface_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `designation`: the reflexed designation, as for `naca5_reflex_constants`.
- `design_cl`: design lift coefficient, no unit.
- `t`: full thickness, fraction of the chord.
- `x`: place on the mean line, from 0 to 1.
- `te`: open (`RM-EDGE-OPEN`) or closed (`RM-EDGE-CLOSED`) back edge.

**Result:** four numbers in chord units: top x, top y, bottom x and bottom y.

**It fails when:** an input is not a finite number or is out of range, or a result is not finite.

### naca6_mean_line_g_h

**In plain words:** Gives you the two numbers `g` and `h` that set a NACA 6-series mean line for a loading length `a`. You need them when you want to build the mean line yourself.

**Call:** `CALL STATIC "rm_aerobasic_naca6_mean_line_g_h"`. The f32 form is `rm_aerobasic_naca6_mean_line_g_h_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `a`: the length of the loading, fraction of the chord.

**Result:** two numbers, `g` and `h`.

**It fails when:** `a` is not a finite number or is out of range, or a result is not finite.

### naca6_thickness

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `CALL STATIC "rm_aerobasic_naca6_thickness"`. The f32 form is `rm_aerobasic_naca6_thickness_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `family`: the whole number 63, 64, 65 or 66 (`PIC S9(9) COMP-5`).
- `t`: thickness over chord, 0.06 to 0.21.
- `x`: place on the chord, 0 to 1.

**Result:** two numbers: the half thickness `y` and the slope, in chord units.

**It fails when:** the family is not 63, 64, 65 or 66, an input is not a finite number or is out of range.

### naca6_thickness_max

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

**Call:** `CALL STATIC "rm_aerobasic_naca6_thickness_max"`. The f32 form is `rm_aerobasic_naca6_thickness_max_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `family`: the whole number 63, 64, 65 or 66.

**Result:** one number: the chord place of the largest thickness at `t` = 0.12.

**It fails when:** the family is not 63, 64, 65 or 66, an input is not a finite number or is out of range.

### naca6_leading_edge_radius

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

**Call:** `CALL STATIC "rm_aerobasic_naca6_leading_edge_radius"`. The f32 form is `rm_aerobasic_naca6_leading_edge_radius_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `family`: the whole number 63, 64, 65 or 66.
- `t`: thickness over chord, 0.06 to 0.21.

**Result:** one number: the radius in chord units.

**It fails when:** the family is not 63, 64, 65 or 66, an input is not a finite number or is out of range.

### naca6_surface

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

**Call:** `CALL STATIC "rm_aerobasic_naca6_surface"`. The f32 form is `rm_aerobasic_naca6_surface_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `family`: the whole number 63, 64, 65 or 66.
- `t`: thickness over chord, 0.06 to 0.21.
- `a`: loaded chord fraction, 0 to 1.
- `design_cl`: design lift coefficient, above 0 and at most 2.
- `x`: place on the chord, above 0 and at most 1.

**Result:** four numbers: `xu`, `yu`, `xl`, `yl`, in chord units.

**It fails when:** the family is not 63, 64, 65 or 66, an input is not a finite number or is out of range.

### solve_dense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `CALL STATIC "rm_aerobasic_solve_dense"`. The f32 form is `rm_aerobasic_solve_dense_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `a`: the equations as one list of numbers. Each of the `n` rows holds the `n` coefficients and then the right-hand side, so the list has `n * (n + 1)` finite numbers.
- `n`: the number of unknowns, 1 or more.

**Result:** nothing. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**It fails when:** `n` is 0, the length of `a` is not `n * (n + 1)`, a number is not finite, the equations have no single answer, or a result is not finite.

### thin_naca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `CALL STATIC "rm_aerobasic_thin_naca4"`. The f32 form is `rm_aerobasic_thin_naca4_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `alpha`: angle of attack in radians. It must be a finite number.

**Result:** four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**It fails when:** `m`, `p` or `alpha` is not a finite number or is out of range, or a result is not finite.

### thin_naca4_fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `CALL STATIC "rm_aerobasic_thin_naca4_fourier"`. The f32 form is `rm_aerobasic_thin_naca4_fourier_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `m`: largest camber, fraction of the chord, from 0 to 0.5.
- `p`: place of the largest camber, fraction of the chord, from 0 up to but not including 1. It must be above 0 when `m` is above 0.
- `n`: the number of the term, a whole number from 1 to 100000.

**Result:** the coefficient, with no unit. It is 0 for a flat plate.

**It fails when:** `m` or `p` is out of range, `n` is 0 or above 100000, or the result is not finite.

### vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `CALL STATIC "rm_aerobasic_vlm"`. The f32 form is `rm_aerobasic_vlm_f32`, with COMP-1 in place of COMP-2.

**Inputs:** - `aspect_ratio`: span squared divided by area, no unit, above 0. The span is 2.
- `taper`: tip chord divided by root chord, from 0 to 10.
- `sweep`: the angle of lean, in radians, from -1.4 to 1.4.
- `alpha`: angle of attack in radians. It must be a finite number.
- `n`: the number of strips along the span, an even number from 2 to 500.
- `work`: a work buffer of at least `n * (n + 1)` numbers.

**Result:** two numbers with no unit: the lift coefficient and the induced drag coefficient.

**It fails when:** an input is not a finite number or is out of range, `n` is odd, `work` is too short, the equations have no single answer, or a result is not finite.


Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch, standard_atmosphere, geopotential_altitude, geometric_altitude, pressure_altitude, density_altitude, prandtl_glauert

Reason: the COBOL binding does not have the six atmosphere functions yet. Call their C exports with `CALL STATIC` in the way of the other functions until a COBOL example is added.

### vlm_general

**In plain words:** Tells you the lift, the induced drag and the pitching moment of a wing with a taper, a sweep, a dihedral and a camber. The wing is split into strips and rows. You need it when `vlm` is too simple.

**Call:** `CALL STATIC "rm_aerobasic_vlm_general"`. The f32 form is `rm_aerobasic_vlm_general_f32`, with COMP-1 in place of COMP-2. The call is `BY VALUE aspect_ratio taper sweep alpha strips rows spacing dihedral`, then `BY REFERENCE` the camber slope table, `BY VALUE camber_slope_len`, then `BY REFERENCE` the moment reference table and the work table, `BY VALUE work_len`, then `BY REFERENCE` the result table and the error record. The program `cobol/tests/rm-replay.cob` replays `tests/data/vlm_general.tsv` with this call.

**Inputs:** - `aspect_ratio`, `taper`, `sweep` and `alpha`: as for `vlm`.
- `strips` and `rows`: the number of strips along the span (even) and of rows along the chord.
- `spacing`: 0 for equal strips, 1 for cosine spacing.
- `dihedral`: the angle of the wing tips above the root, in radians.
- `camber_slope`: a table of `camber_slope_len` slopes (0 entries for a flat wing).
- `moment_ref`: a table of two numbers, the x and z place of the moment reference, in chord units.
- `work`: a work buffer of at least `n * (n + 1)` numbers, where `n` is `strips * rows`.

**Result:** three numbers with no unit: the lift coefficient, the induced drag coefficient and the moment coefficient.

**It fails when:** an input is not a finite number or is out of range, `strips` is odd, `work` is too short, the equations have no single answer, or a result is not finite.

### version

**In plain words:** Gives you the version of the library as text. You need it to log which library a program runs with.

**Call:** `CALL STATIC "rm_aerobasic_version" RETURNING pointer`. It takes no argument. The result is a pointer to a text that ends with a NUL byte. Use `SET ADDRESS OF` to read it in the LINKAGE SECTION, as in `cobol/tests/rm-replay.cob`.

**Result:** a pointer to the version text. It is never null, and you must not free it.

**It fails when:** it does not fail.

## thwaites_theta

`rm_aerobasic_thwaites_theta(x, u, len, nu, out, detail)` takes two arrays of doubles (`BY REFERENCE`),
the count `len` and the viscosity `nu` (`BY VALUE`). `cobol/tests/rm-replay.cob` calls it with
`x = 0, 0.5, 1`, `u = 10, 10, 10` and `nu = 1.5e-5`: the result is 8.21584E-04 (length), equal to
`sqrt(0.45 * nu * x / u)` at relative 1e-12. With `nu = 0` the status is invalid input and the field is `nu`.
The units and the errors are in `docs/pages/functions.md`.

## Callbacks

The function `rm_aerobasic_lifting_line_nonlinear` takes a section lift function. In COBOL, write the function as a COBOL program and pass it as a `PROCEDURE-POINTER` that you set with `SET ... TO ENTRY`. The program `RM-SECTION` in `cobol/tests/rm-replay.cob` is an example. A small C file, `cobol/src/nonlinear.c`, links the COBOL program to the C callback type. Every function of the C library can be called from COBOL this way.

## Measured inputs: paired calls

Each function has a second call that takes a measured value and its standard deviation for every input. The plain call and the measured call sit side by side. Use the copybook `rm-aerobasic-u.cpy`; entries in it end in `-U`. The example is `cobol/examples/uncertain.cob`.

| Plain call | Measured call |
|---|---|
| `rm_aerobasic_naca4_thickness` with `BY VALUE t x edge` | `rm_aerobasic_naca4_thickness_propagate` with the tables `RM-VALUES-TABLE-U`, `RM-STD-DEVS-TABLE-U` BY REFERENCE, then a null correlation (`RM-NO-CORR-U`) BY VALUE, then `edge` BY VALUE |
| `rm_aerobasic_naca5_reflex_camber` | `rm_aerobasic_naca5_reflex_camber_propagate` takes `designation` `BY VALUE` first, then the value and standard-deviation tables for the two inputs (`design_cl`, `x`), as sized by `RM-NACA5-REFLEX-CAMBER-IN-U`, and the correlation. |
| `rm_aerobasic_naca5_reflex_surface` | `rm_aerobasic_naca5_reflex_surface_propagate` takes `designation` `BY VALUE` first, then the value and standard-deviation tables for the three inputs (`design_cl`, `t`, `x`), as sized by `RM-NACA5-REFLEX-SURFACE-IN-U`, the correlation, and `te` `BY VALUE`. |
| `rm_aerobasic_naca6_mean_line_g_h` | `rm_aerobasic_naca6_mean_line_g_h_propagate` takes the tables for one input (`a`), as sized by `RM-NACA6-MEAN-LINE-G-H-IN-U`, and the correlation, with two outputs. |

The C header also has the calls `naca5_reflex_camber_u`, `naca5_reflex_surface_u` and `naca6_mean_line_g_h_u`. They take each measured input as a 16-byte record by value and return a record of results. A COBOL `CALL` cannot pass a record `BY VALUE`, so COBOL uses the `_propagate` call of the same function.

Fill `RM-VALUES-U` and `RM-STD-DEVS-U` in the order of the plain call. A standard deviation of 0 marks an exact input. Pass `RM-NO-CORR-U` BY VALUE for independent inputs, or pass `RM-CORR-TABLE-U` BY REFERENCE for a row-major correlation matrix. Exact choices (edge, designation, Fourier order) stay plain integers BY VALUE. The results are in `RM-OUT-U` (value, standard deviation and note of each output) and `RM-GRAD-U` (one row per output, one column per input). The copybook names the input and output counts of every function, for example `RM-NACA4-THICKNESS-IN-U`.

A negative, infinite or NaN standard deviation gives status 8 and `RM-FIELD` names `std_devs` or the input. An input outside the range of the plain call gives the same error as the plain call. A call that returns 0 can still carry a note, so read the note of every output.

### Note access

`RM-OUT-NOTE-U` of each output holds the note. Its low byte is the kind: `RM-NOTE-NONE-U` (0), `RM-NOTE-NEAR-LIMIT-U` (1: the value is valid, but an input is within two standard deviations of a limit or a seam) and `RM-NOTE-UNAVAILABLE-U` (2: this output has no standard deviation, and its value and deviation are NaN). Bits 8 to 15 hold the input of a near-limit note or the reason of an unavailable output. `CALL STATIC "rm_aero_basic_note_text" USING BY VALUE note RETURNING RM-NOTE-PTR-U` gives the text. Declare an item `RM-NOTE-TEXT-U PIC X(80)` in the LINKAGE SECTION, use `SET ADDRESS OF RM-NOTE-TEXT-U TO RM-NOTE-PTR-U`, and cut the text at the first NUL byte, as the example does. Next to a corner, when the step is 0.01 times the largest deviation or less, the deviation grows by the step and the gradient is the one of the winning side. A larger jump leaves the affected outputs unavailable and the others usable.

## Plain calls do not change

For when to use uncertain numbers, how a warning looks and which outputs can be unavailable, see the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).

Every plain call keeps its arguments, its errors, its result bits and its speed. The measured calls add a copybook and a library file of calls; no plain program needs a change.

## Functions the test program does not call

The test program replays the test data of the repository for the functions that have data, and one invalid input. These functions have no data. A call to each of them follows the pattern of the example above.

- `rm_aerobasic_elliptic_wing`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_elliptic_wing_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_error_kind_name`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_head_entrainment_f_cb`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_head_entrainment_f_cb_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_head_h1_cb`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_head_h1_cb_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_hess_smith`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_hess_smith_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_joukowski_cp`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_joukowski_cp_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_joukowski_lift`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_joukowski_lift_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_joukowski_point`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_joukowski_point_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_kp_delta_star_ratio`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_kp_delta_star_ratio_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_kp_theta_ratio`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_kp_theta_ratio_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_kp_wall_shear_parameter`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_kp_wall_shear_parameter_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_lifting_line`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_lifting_line_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_lifting_line_general_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_lifting_line_nonlinear_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_ludwieg_tillmann_cf`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_ludwieg_tillmann_cf_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca4_camber`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca4_camber_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca4_nodes`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca4_nodes_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca4_surface`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca4_surface_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca4_thickness_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca4_thickness_max`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca4_thickness_max_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_camber`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca5_camber_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_constants`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca5_constants_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_reflex_camber_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_reflex_constants_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_reflex_surface_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca5_surface`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_naca5_surface_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_mean_line_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_mean_line_g_h_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_thickness_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_thickness_max_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_leading_edge_radius_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_naca6_surface_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_solve_dense`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_solve_dense_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thin_naca4`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_thin_naca4_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thin_naca4_fourier`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_thin_naca4_fourier_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thwaites_h_cb`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_thwaites_h_cb_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thwaites_l_cb`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_thwaites_l_cb_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thwaites_lambda`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_thwaites_lambda_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_thwaites_theta_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_vlm`: the call is the same as in the example, and no test data replays it.
- `rm_aerobasic_vlm_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_vlm_general_f32`: same call as the f64 form with COMP-1, and no test data replays it.
- `rm_aerobasic_standard_atmosphere`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_standard_atmosphere_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_geopotential_altitude`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_geopotential_altitude_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_geometric_altitude`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_geometric_altitude_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_pressure_altitude`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_pressure_altitude_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_density_altitude`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_density_altitude_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_prandtl_glauert`: the COBOL test program has no example for it yet; call the C export with `CALL STATIC`.
- `rm_aerobasic_prandtl_glauert_f32`: same call as the f64 form with COMP-1, and no COBOL example exists yet.
- `rm_aerobasic_cas_from_mach`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_mach_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_mach_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_mach_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_tas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_tas_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_tas_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_cas_from_tas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_compressibility_ratio`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_compressibility_ratio_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_from_tas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_from_tas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_gamma`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_dynamic_pressure_gamma_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_cas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_cas_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_cas_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_cas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_mach`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_mach_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_tas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_eas_from_tas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_feet_to_m`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_feet_to_m_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure_gamma`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_impact_pressure_gamma_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_kinematic_viscosity`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_kinematic_viscosity_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_knots_to_ms`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_knots_to_ms_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_cas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_cas_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_cas_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_cas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_impact_pressure`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_impact_pressure_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_impact_pressure_gamma`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_impact_pressure_gamma_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_tas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_mach_from_tas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_reynolds_number`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_reynolds_number_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_reynolds_per_length`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_reynolds_per_length_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_static_temperature`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_static_temperature_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_sutherland_viscosity`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_sutherland_viscosity_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_cas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_cas_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_cas_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_cas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_eas`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_eas_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_mach`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_mach_at_altitude`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_mach_at_altitude_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_tas_from_mach_f32`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_total_temperature`: the airspeed and viscosity functions are not available in COBOL yet.
- `rm_aerobasic_total_temperature_f32`: the airspeed and viscosity functions are not available in COBOL yet.

## Release notes

- First release of the COBOL binding. It covers every function of the C header, including the expanded wing methods, the reflexed NACA 5-digit lines and the NACA 6-series mean lines.

## Source

The source folder is at https://github.com/ricemath/ricemath-aero-basic/tree/main/cobol .

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
