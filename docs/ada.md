# ricemath_aero_basic for Ada

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. You give a few numbers, and the library gives you the outline of the wing and how much lift it gives. This Ada package is a native Ada 2022 port. It has no C library and no other package. It gives the same results as the Rust crate, to the last few bits.

## Install

The library is not in the Alire index yet, so `alr with ricemath_aero_basic` alone does not work. Use a copy of this repository:

```sh
git clone https://github.com/ricemath/ricemath-aero-basic ../ricemath-aero-basic
alr with ricemath_aero_basic --use=../ricemath-aero-basic/ada
```

The crate name in `ada/alire.toml` is `ricemath_aero_basic`. The option `--use=<path of the copy>/ada` points Alire at the folder `ada/` of the copy.

You can also build without Alire. Use the project file `ada/ricemath_aero_basic.gpr` with `gprbuild`:

```sh
gprbuild -P ../ricemath-aero-basic/ada/ricemath_aero_basic.gpr
```

## Quick start

Save this as `example.adb`. The spec `example.ads` has one line: `function Output return String;`. The program `example_main.adb` prints `Output`. The code is in `ada/examples/`.

```ada
with Ada.Characters.Latin_1;
with Ada.Long_Float_Text_IO;
with Ada.Strings.Fixed;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.Linalg;
with Ricemath_Aero_Basic.Naca4;

package body Example is
   package Naca4 is new Ricemath_Aero_Basic.Naca4 (Long_Float);
   package Linalg is new Ricemath_Aero_Basic.Linalg (Long_Float);

   function Fmt (X : Long_Float) return String is
      Text : String (1 .. 24);
   begin
      Ada.Long_Float_Text_IO.Put (Text, X, Aft => 6, Exp => 0);
      return Ada.Strings.Fixed.Trim (Text, Ada.Strings.Both);
   end Fmt;

   --  The surface points at x = 0.3 of a NACA 2412, or the error text.
   function Surface_Line (T : Long_Float) return String is
      Q  : Naca4.Quad;
      Ok : Boolean;
      E  : Error;
   begin
      Naca4.Surface (0.02, 0.4, T, 0.3, Open, Q, Ok, E);
      if not Ok then
         return Message (E);
      end if;
      return Fmt (Q (0)) & " " & Fmt (Q (1)) & " " & Fmt (Q (2)) & " " & Fmt (Q (3));
   end Surface_Line;

   --  Solves 2 x + y = 3 and x + 3 y = 5.
   function Solve_Line return String is
      A  : Linalg.Real_Array (0 .. 5) := [2.0, 1.0, 3.0, 1.0, 3.0, 5.0];
      Ok : Boolean;
      E  : Error;
   begin
      Linalg.Solve_Dense (A, 2, Ok, E);
      if not Ok then
         return Message (E);
      end if;
      return Fmt (A (2)) & " " & Fmt (A (5));
   end Solve_Line;

   function Output return String is
      Lf : constant Character := Ada.Characters.Latin_1.LF;
   begin
      return Surface_Line (0.12) & Lf & Solve_Line & Lf & Surface_Line (1.5);
   end Output;
end Example;
```

The program prints the surface points, the solution, and an input error (a thickness of 1.5 is too big). Correct the input and call it again.

```text
0.298500 0.078749 0.301500 -0.041249
0.800000 1.400000
invalid input t: must be at most 1
```

## Functions

Each package is generic over a float type `Real`. The examples use `Long_Float` and write `Naca4`, `Naca5`, `Joukowski`, `Thin_Airfoil`, `Nodes`, `Linalg`, `Lifting_Line` and `Vlm` for the instances, for example `package Naca4 is new Ricemath_Aero_Basic.Naca4 (Long_Float);`. Each procedure sets `Ok`. When `Ok` is `False`, `E` holds the error and the result is not valid. Angles are in radians. Lengths are chord fractions. A result of more than one value is an array.

Not in this language: batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness, naca4_thickness_batch

The 6-series thickness forms `naca6_thickness`, `naca6_thickness_max`, `naca6_leading_edge_radius` and `naca6_surface` are in the generic package `Naca6_Thickness`. `Naca6_Mean_Line` takes `A` up to and including 1.

### Hess_Smith

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `Panel.Hess_Smith (Nodes, Alpha, Work, Cp, Result, Ok, E)`

**Inputs:** `Nodes` holds `N + 1` points as `x0, y0, x1, y1, ...`, from the trailing edge along the lower surface to the leading edge and back along the upper surface. `Alpha` is the angle of attack in radians. `Work` needs `(N + 1) * (N + 2)` values. `Cp` needs `N` values, where `N` is the panel count.

**Result:** `Result (0)` is the lift from the circulation, `Result (1)` is the lift from the pressure, and `Result (2)` is the moment about the point (0, 0), positive nose up. `Cp` holds the pressure of each panel.

**Errors:** `Invalid_Input` with the name `nodes` (fewer than four points, a value that is not finite, or a panel of zero length), `alpha`, `work` (too short) or `cp` (length is not `N`). `Singular` and `Not_Finite` are also possible.

**Example:**

```ada
Panel.Hess_Smith (Nodes, Alpha, Work, Cp, Result, Ok, E);
```

The three values of `Result` are the lift from the circulation, the lift from the pressure and the moment. Check `Ok` before you read them.

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### Naca4_Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `Naca4.Surface (M, P, T, X, Edge, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1 |
| T | Real | chord fraction | thickness | more than 0, at most 1 |
| X | Real | chord fraction | place on the chord | 0 to 1 |
| Edge | Trailing_Edge | none | `Open` or `Closed` rear edge | - |

**Result:** `Result` is `Quad`: xu, yu, xl, yl (top and bottom point), in chord fractions.

**Errors:** `Invalid_Input` with name `m`, `p`, `t` or `x` when a limit is broken (fix the input); `Not_Finite` when a result is not finite (use smaller inputs).

**Example:**

```ada
Naca4.Surface (0.02, 0.4, 0.12, 0.3, Open, Q, Ok, E);
```

```text
0.298500 0.078749 0.301500 -0.041249
```

**Method:** The thickness polynomial of the NACA 4-digit family, set at a right angle to the mean line.

### Thickness

The helper `Naca4.Thickness (T, X, Edge)` gives the half thickness at chord fraction X. It makes no input check; `Naca4_Surface` and the reflexed 5-digit surface check the inputs first.

### Naca4_Check_Mp

**In plain words:** Checks the camber and the camber place of a NACA 4-digit airfoil. You need it when you want the input check without a result.

**Call:** `Naca4.Check_Mp (M, P, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1; more than 0 when M is more than 0 |

**Result:** `Ok` only.

**Errors:** `Invalid_Input` with name `m` or `p` (fix the input).

**Example:**

```ada
Naca4.Check_Mp (0.6, 0.4, Ok, E);
Ada.Text_IO.Put_Line (Ok'Image);
```

```text
FALSE
```

**Method:** Range tests only.

### Naca4_Camber

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `Naca4.Camber (M, P, X, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1; more than 0 when M is more than 0 |
| X | Real | chord fraction | position on the chord | 0 to 1 |

**Result:** `Result` is `Pair`: yc and slope. With `Measured` inputs, `Result` is a `Unc.Result_List` of two outputs; a step at the seam x = p gives a `near_limit: x` note, or no output for a jump.

**Errors:** `Invalid_Input` with name `m`, `p` or `x`; `Not_Finite`.

**Example:**

```ada
Naca4.Camber (0.04, 0.4, 0.7, R, Ok, E);
```

**Method:** Two parabolas that meet at x = p.

### Naca4_Thickness_Max

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `Naca4.Thickness_Max (T, Edge, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| T | Real | chord fraction | thickness | more than 0, up to 1 |
| Edge | Trailing_Edge | none | open or closed trailing edge | Open or Closed |

**Result:** `Result` is `Pair`: x and y. With a `Measured` T, `Result` is a `Unc.Result_List` of two outputs; the place x has deviation 0.

**Errors:** `Invalid_Input` with name `t`; `Not_Converged`; `Not_Finite`.

**Example:**

```ada
Naca4.Thickness_Max (0.12, Open, R, Ok, E);
```

**Method:** Bisection of the slope of the thickness in 0.1 to 0.5.

### Naca5_Constants

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `Naca5.Naca5_Constants (Design_Cl, P, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Design_Cl | Real | none | design lift coefficient | more than 0, at most 2 |
| P | Real | chord fraction | place of maximum camber | 0.05 to 0.4 |

**Result:** `Result` is `Pair`: m and k1, no unit.

**Errors:** `Invalid_Input` with name `design_cl` or `p`; `Not_Converged` if the root search fails; `Not_Finite`.

**Example:**

```ada
Naca5.Naca5_Constants (0.3, 0.15, R, Ok, E);
```

```text
0.202682 15.919652
```

**Method:** Bisection of m (1 - sqrt (m / 3)) = p.

### Naca5_Camber

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `Naca5.Naca5_Camber (Design_Cl, P, X, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Design_Cl | Real | none | design lift coefficient | more than 0, at most 2 |
| P | Real | chord fraction | place of maximum camber | 0.05 to 0.4 |
| X | Real | chord fraction | place on the chord | 0 to 1 |

**Result:** `Result` is `Pair`: height in chord fractions and slope (no unit).

**Errors:** As `Naca5_Constants`, and `Invalid_Input` with name `x`.

**Example:**

```ada
Naca5.Naca5_Camber (0.3, 0.15, 0.3, R, Ok, E);
```

```text
0.015464 -0.022092
```

**Method:** The cubic mean line of the 5-digit family.

### Naca5_Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `Naca5.Naca5_Surface (Design_Cl, P, T, X, Edge, Result, Ok, E)`

**Inputs:** `Design_Cl` is more than 0 and at most 2. `P` is a chord fraction, 0.05 to 0.4. `T` is the thickness ratio, more than 0 and at most 1. `X` is a chord fraction, 0 to 1. `Edge` is `Open` or `Closed`.

**Result:** `Result` is `Quad`: xu, yu, xl and yl in chord fractions. With `Measured` inputs, `Result` is a `Unc.Result_List` of four outputs; the seam x = m is a jump of the slope, so an output near it has a `near_limit` note on `x` or is unavailable.

**Errors:** As `Naca5_Constants`, then `Invalid_Input` with name `t` or `x`; `Not_Finite` for a result that is not finite.

**Example:**

```ada
Naca5.Naca5_Surface (0.3, 0.15, 0.12, 0.5, Open, Q, Ok, E);
```

**Method:** The NACA 4-digit thickness on the 5-digit mean line.

### Naca5_Reflexed and Naca6

**In plain words:** The package `Naca5_Reflexed` gives the centre line of a reflexed NACA 5-digit airfoil (221, 231, 241, 251). The package `Naca6` gives the centre line of a 6-series airfoil. Both are written but not yet run on a machine with the Ada tools; the example outputs are not recorded here yet.

**Calls:** `Naca5_Reflexed.Naca5_Reflex_Constants (Designation, Result, Ok, E)`, `Naca5_Reflexed.Naca5_Reflex_Camber (Designation, Design_Cl, X, Result, Ok, E)`, `Naca5_Reflexed.Naca5_Reflex_Surface (Designation, Design_Cl, T, X, Edge, Result, Ok, E)`, `Naca6.Naca6_Mean_Line (A, Design_Cl, X, Result, Ok, E)`, `Naca6.Naca6_Mean_Line_G_H (A, Result, Ok, E)`.

**Inputs:** `Designation` is 221, 231, 241 or 251. `Design_Cl` is more than 0 and at most 2. `X` is a chord fraction, 0 to 1 (more than 0 for `Naca6`). `A` is 0 to less than 1. `T` is more than 0 and at most 1.

**Result:** Chord fractions; the slope has no unit.

**Errors:** `Invalid_Input` with the name of the input (`designation`, `design_cl`, `x`, `t`, `a`); `Not_Finite` for a result that is not finite.

**Method:** NACA Report 537 (reflexed) and NASA TM 4741 (6-series). The 6-series thickness is not offered: it needs stored tables.

### Naca5_Reflex_Constants

See "Naca5_Reflexed and Naca6" above for the inputs, the result, the errors and the method.

### Naca5_Reflex_Camber

See "Naca5_Reflexed and Naca6" above for the inputs, the result, the errors and the method.

### Naca5_Reflex_Surface

See "Naca5_Reflexed and Naca6" above for the inputs, the result, the errors and the method.

### Naca6_Mean_Line

See "Naca5_Reflexed and Naca6" above for the inputs, the result, the errors and the method.

### Naca6_Mean_Line_G_H

See "Naca5_Reflexed and Naca6" above for the inputs, the result, the errors and the method.

### Naca6_Thickness

**In plain words:** Gives the half thickness and the slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `Naca6_Thickness.Naca6_Thickness (F, T, X, Result, Ok, E)`

**Inputs:** `F` (`Family`: `S63`, `S64`, `S65` or `S66`), `T` (`Real`, 0.06 to 0.21, thickness over chord), `X` (`Real`, 0 to 1, fraction of the chord).

**Result:** `Result` is two `Real` values: the half thickness `y` in chord units and the slope. At `X = 0` the slope is `Real'Last`, which stands for infinity.

**Errors:** `Invalid_Input` names `t` or `x`; `Not_Finite` when the result is not finite.

**Example:** `Naca6_Thickness.Naca6_Thickness (S64, 0.12, 0.4, R, Ok, E)` gives `R (0)` near 0.0598 (checked in `ada/tests/naca6_thickness_tests.adb`).

**Method:** The method is the one of docs/pages/functions.md.

### Naca6_Thickness_Max

**In plain words:** Gives the chord place of the largest thickness of a 6-series family, found at `T = 0.12`.

**Call:** `Naca6_Thickness.Naca6_Thickness_Max (F, Result, Ok, E)`

**Inputs:** `F` (`Family`).

**Result:** `Result` is one `Real`, a fraction of the chord.

**Errors:** `Not_Converged` cannot happen for the stored lists.

**Example:** for `S64` the result is between 0.3 and 0.45.

### Naca6_Leading_Edge_Radius

**In plain words:** Gives the leading edge radius of a 6-series section.

**Call:** `Naca6_Thickness.Naca6_Leading_Edge_Radius (F, T, Result, Ok, E)`

**Inputs:** `F` (`Family`), `T` (`Real`, 0.06 to 0.21).

**Result:** `Result` is one `Real`, in chord units.

**Errors:** `Invalid_Input` names `t`.

**Example:** for `S63` and `T = 0.09` the result is near 0.0063.

### Naca6_Surface

**In plain words:** Gives the upper and lower surface points of a 6-series section with the mean line of `Naca6_Mean_Line`.

**Call:** `Naca6_Thickness.Naca6_Surface (F, T, A, Design_Cl, X, Result, Ok, E)`

**Inputs:** `F`, `T` (0.06 to 0.21), `A` (0 to 1), `Design_Cl` (above 0, at most 2), `X` (above 0, at most 1).

**Result:** `Result` is four `Real` values: `xu`, `yu`, `xl`, `yl` in chord units.

**Errors:** `Invalid_Input` names `t`, `a`, `design_cl` or `x`, in that order.

**Example:** for `S64`, `T = 0.12`, `A = 1`, `Design_Cl = 0.4` and `X = 0.3`, `yu` is larger than `yl`.

### Thin_Naca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `Thin_Airfoil.Thin_Naca4 (M, P, Alpha, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1 |
| Alpha | Real | radian | angle of attack | finite |

**Result:** `Result` is four `Real` values, no unit except the first: the angle of zero lift (radian), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** `Invalid_Input` with name `m`, `p` or `alpha`; `Not_Finite`.

**Example:**

```ada
Thin_Airfoil.Thin_Naca4 (0.02, 0.4, 0.05, Q, Ok, E);
```

```text
-0.036255  0.541954  -0.188608  -0.053120
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### Thin_Naca4_Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `Thin_Airfoil.Thin_Naca4_Fourier (M, P, N, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1 |
| N | Natural | none | number of the term | 1 to 100000 |

**Result:** `Result` is one `Real`, no unit.

**Errors:** `Invalid_Input` with name `m`, `p` or `n`; `Not_Finite`.

**Example:**

```ada
Thin_Airfoil.Thin_Naca4_Fourier (0.02, 0.4, 2, C, Ok, E);
```

```text
0.013861
```

**Method:** The integral of the slope times cos (n theta), with the cosine substitution.

### Joukowski_Point

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `Joukowski.Point (Mux, Muy, Theta, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Mux | Real | map length | circle offset along x | 0 to 0.5 |
| Muy | Real | map length | circle offset along y | 0 to 0.5 |
| Theta | Real | radian | angle round the circle | finite |

**Result:** `Result` is `Pair`: x and y of the point. The chord is about 4.

**Errors:** `Invalid_Input` with name `mux`, `muy` or `theta`; `Not_Finite`.

**Example:**

```ada
Joukowski.Point (0.1, 0.05, 1.0, R, Ok, E);
```

```text
0.907860 0.161858
```

**Method:** The map z = zeta + 1 / zeta of a circle through zeta = 1.

### Joukowski_Lift

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `Joukowski.Lift (Mux, Muy, Alpha, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Mux | Real | map length | circle offset along x | 0 to 0.5 |
| Muy | Real | map length | circle offset along y | 0 to 0.5 |
| Alpha | Real | radian | angle of attack | finite |

**Result:** `Result` is `Lift_Result`: lift coefficient, chord (map length) and circulation.

**Errors:** `Invalid_Input` with name `mux`, `muy` or `alpha`; `Not_Converged`; `Not_Finite`.

**Example:**

```ada
Joukowski.Lift (0.1, 0.05, 0.0698, L, Ok, E);
```

```text
0.788839 4.033401 1.590851
```

**Method:** The Kutta condition on the circle, and a bisection for the front edge.

### Joukowski_Cp

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `Joukowski.Cp (Mux, Muy, Alpha, Theta, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Mux | Real | map length | circle offset along x | 0 to 0.5 |
| Muy | Real | map length | circle offset along y | 0 to 0.5 |
| Alpha | Real | radian | angle of attack | finite |
| Theta | Real | radian | angle round the circle | finite |

**Result:** `Result` is one `Real`: the pressure coefficient, no unit.

**Errors:** `Invalid_Input` with name `mux`, `muy`, `alpha` or `theta`; `Not_Finite`.

**Example:**

```ada
Joukowski.Cp (0.1, 0.05, 0.0698, 1.0, C, Ok, E);
```

```text
-0.253082
```

**Method:** cp = 1 - v squared, with the speed v from the map.

### Naca4_Nodes

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `Nodes.Naca4_Nodes (M, P, T, Edge, Out_Nodes, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M, P, T | Real | chord fraction | as for `Naca4_Surface` | as there |
| Edge | Trailing_Edge | none | `Open` or `Closed` | - |
| Out_Nodes | Real_Array | chord fraction | 2 (N + 1) values for N panels, x then y | N even, 4 to 100000 |

**Result:** `Out_Nodes` holds the x and y of each node in turn.

**Errors:** `Invalid_Input` with name `m`, `p`, `t` or `out` (fix the length); `Not_Finite`.

**Example:**

```ada
Nodes.Naca4_Nodes (0.02, 0.4, 0.12, Closed, O, Ok, E);
```

```text
0.499413 -0.033414
```

The example has `O : Nodes.Real_Array (0 .. 49)` (24 panels) and prints `O (12)` and `O (13)`, node 6.

**Method:** Cosine spacing of x, then `Naca4_Surface` at each place.

### Solve_Dense

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `Linalg.Solve_Dense (A, N, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| A | Real_Array | of your equations | N rows of N + 1 values: the coefficients, then the right side | length N (N + 1), finite |
| N | Integer | none | number of unknowns | 1 or more |

**Result:** The last column of `A` holds the solution. The other values change.

**Errors:** `Invalid_Input` with name `n` or `a`; `Singular` when a pivot is 0 (the equations are not independent); `Not_Finite`.

**Example:**

```ada
A := [2.0, 1.0, 3.0, 1.0, 3.0, 5.0];
Linalg.Solve_Dense (A, 2, Ok, E);
```

```text
0.800000 1.400000
```

The program prints `A (2)` and `A (5)`.

**Method:** Gaussian elimination with row swaps, then back substitution.

### Lifting_Line

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `Lifting_Line.Lifting_Line (Aspect_Ratio, Taper, Alpha_Root, Washout, A0, N, Work, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Aspect_Ratio | Real | none | span squared over area | more than 0 |
| Taper | Real | none | tip chord over root chord | 0 to 10 |
| Alpha_Root | Real | radian | angle at the root | finite |
| Washout | Real | radian | twist from root to tip | finite |
| A0 | Real | per radian | section lift slope | more than 0 |
| N | Integer | none | number of terms | 1 to 500 |
| Work | Lin.Real_Array | none | at least N (N + 1) values, changed by the call | - |

**Result:** `Result` is `Triple`: lift coefficient, induced drag coefficient, efficiency e.

**Errors:** `Invalid_Input` with the name of the input; `Singular`; `Not_Finite` (also for zero load).

**Example:**

```ada
Lifting_Line.Lifting_Line (8.0, 0.5, 0.0698, 0.01, 6.283185307179586, 12, W, R, Ok, E);
```

```text
0.325335 0.004270 0.986293
```

**Method:** The odd sine series of Prandtl, solved with `Solve_Dense`.

### Elliptic_Wing

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `Lifting_Line.Elliptic_Wing (Aspect_Ratio, A0, Alpha, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Aspect_Ratio | Real | none | span squared over area | more than 0 |
| A0 | Real | per radian | section lift slope | more than 0 |
| Alpha | Real | radian | angle of attack | finite |

**Result:** `Result` is `Pair`: lift coefficient and induced drag coefficient.

**Errors:** `Invalid_Input` with name `aspect_ratio`, `a0` or `alpha`; `Not_Finite`.

**Example:**

```ada
Lifting_Line.Elliptic_Wing (8.0, 6.283185307179586, 0.0698, R, Ok, E);
```

```text
0.350853 0.004898
```

**Method:** CL = a0 alpha / (1 + a0 / (pi AR)) and CDi = CL squared / (pi AR).

### Vlm

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

**Call:** `Vlm.Vlm (Aspect_Ratio, Taper, Sweep, Alpha, N, Work, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Aspect_Ratio | Real | none | span squared over area | more than 0 |
| Taper | Real | none | tip chord over root chord | 0 to 10 |
| Sweep | Real | radian | sweep angle | at most 1.4 in size |
| Alpha | Real | radian | angle of attack | finite |
| N | Integer | none | number of vortices | even, 2 to 500 |
| Work | Lin.Real_Array | none | at least N (N + 1) values, changed by the call | - |

**Result:** `Result` is `Pair`: lift coefficient and induced drag coefficient.

**Errors:** `Invalid_Input` with the name of the input; `Singular`; `Not_Finite`.

**Example:**

```ada
Vlm.Vlm (8.0, 0.5, 0.2, 0.0698, 24, W, R, Ok, E);
```

```text
0.333681 0.004277
```

**Method:** One row of horseshoe vortices, with the velocity in the Trefftz plane.

### Vlm_Check

**In plain words:** Checks the inputs of `Vlm` and the length of the work array, and does no other work. You need it to find an input error before the big call.

**Call:** `Vlm.Check (Aspect_Ratio, Taper, Sweep, Alpha, N, Work_Length, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Aspect_Ratio, Taper, Sweep, Alpha, N | as `Vlm` | as `Vlm` | as `Vlm` | as `Vlm` |
| Work_Length | Integer | none | length of your work array | at least N (N + 1) |

**Result:** `Ok` only.

**Errors:** `Invalid_Input` with name `work` or the name of the input (fix the input).

**Example:**

```ada
Vlm.Check (8.0, 0.5, 0.2, 0.0698, 24, 100, Ok, E);
Ada.Text_IO.Put_Line (Ok'Image);
```

```text
FALSE
```

**Method:** The same tests as `Vlm`.

### Solve_Bisect

**In plain words:** Finds the `x` where your function `F` is 0. You need it when you have a function that is negative at one end and positive at the other end of a range.

**Call:** `Solve.Bisect (Lo, Hi, Root, Ok, E)` (a generic procedure with your function `F`)

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| F | function | of your function | the function to solve | `F (Lo) < 0` and `F (Hi) > 0` |
| Lo | Real | of `x` | start of the range | finite |
| Hi | Real | of `x` | end of the range | finite |

**Result:** `Root` is the `x` where `F (x)` is 0. `Ok` is `True`.

**Errors:** `Not_Converged` when there is no sign change in the range (steps 0), when `F` gives NaN, or after 2200 steps.

**Example:**

```ada
Root_Of_Two (1.0, 2.0, Root, Ok, E);
```

```text
1.414214
```

The program prints `Root` for `F (X) = X * X - 2`.

**Method:** Bisection. The range is halved, and the half with the sign change is kept.

### Message

**In plain words:** Gives you the text of an error. You need it to show the user why a call gave no result.

**Call:** `Message (E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| E | Error | none | the error of a call | - |

**Result:** A `String`, the same text as the Rust crate.

**Errors:** None.

**Example:**

```ada
Ada.Text_IO.Put_Line (Message (Invalid ("t", "must be at most 1")));
```

```text
invalid input t: must be at most 1
```

**Method:** Joins the kind, the name and the reason.

### Invalid

**In plain words:** Makes an invalid-input error from a name and a reason. You need it when you write a check of your own that gives the same kind of error.

**Call:** `Invalid (Name, Reason)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| Name | String | none | name of the input | cut to 32 characters |
| Reason | String | none | what is wrong | cut to 64 characters |

**Result:** An `Error` of kind `Invalid_Input`.

**Errors:** None.

**Example:**

```ada
E := Invalid ("x", "must be at most 1");
```

```text
invalid input x: must be at most 1
```

**Method:** Copies the two strings into the record.


## Expanded wing methods

Instantiate `package G is new Ricemath_Aero_Basic.General (Long_Float);`. All three calls are native Ada. Angles are radians and coefficients have no unit.

### lifting_line_general

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

**Call:** `G.Lifting_Line_General (8.0, 0.4, Alpha, 6.0, Work, Result, Ok, E);`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, a0 | Real | none, none, per radian | aspect ratio, tip/root chord ratio, section slope | ar and a0 > 0; taper in [0,10] |
| alpha | G.Real_Array | radians | full-span station angles | 1..500 finite values |
| work | G.Real_Array | none | overwritten scratch space | at least n*(n+1) values; tail preserved |

**Result:** `G.Triple` gives [CL, CDi, Cl]. `Ok` is true on success.

**Errors:** When `Ok` is false, `E` names invalid input, nonfinite arithmetic, or a singular solve.

**Example:** The call above uses Alpha=[0.06,0.1,0.12] and the buffers in the program below. Its output is:

```text
0.466521 0.009426 0.020240
```

**Method:** Full-span Fourier collocation with every integer sine order.

### lifting_line_nonlinear

**In plain words:** Finds lift, induced drag and roll using a section lift curve supplied by the caller.

**Call:** `G.Lifting_Line_Nonlinear (8.0, 0.4, Alpha, Curve'Access, [0.1, 1.0E-10], 2000, Work, Result, Ok, E);`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, alpha | T, T, G.Real_Array | none, none, radians | wing and full-span angles | same as the linear call |
| section | func(int,T) Real | none | zero-based station and effective angle to section lift | consistent finite curve |
| iteration, maxSteps | G.Pair, uint32 | none | damping, residual tolerance, evaluations | 0<damping<=1; tolerance>0; steps>0 |
| work | G.Real_Array | none | overwritten scratch space | at least 2*n values; tail preserved |

**Result:** `G.Triple` gives [CL, CDi, Cl]. `Ok` is true on success.

**Errors:** When `Ok` is false, `E` names invalid input, nonfinite arithmetic, or nonconvergence. Callback exceptions become `Not_Finite` inside Ada.

**Example:** The call above uses Alpha=[0.06,0.1,0.12] and the buffers in the program below. Its output is:

```text
0.464112 0.009325 0.019985
```

**Method:** Damped fixed-point iteration from zero, checking the undamped station residual before each update.

### vlm_general

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

**Call:** `G.Vlm_General (6.0, 1.0, 0.0, 0.1, 10, 1, Work, Result, Ok, E);`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, sweep, alpha | Real | none, none, radians, radians | wing geometry and incidence | ar>0; taper in [0,10]; absolute sweep<=1.4; finite alpha |
| strips, rows | int | none | span strips and chord rows | even strips in 2..100; rows in 1..8; product<=200 |
| options | G.Vlm_Options | radians and half-span units | spacing, dihedral, slopes, moment reference | see options below |
| work | G.Real_Array | none | overwritten scratch space | at least N*(N+1); tail preserved |

**Result:** `G.Triple` gives [CL, CDi, CM]. `Ok` is true on success.

**Errors:** When `Ok` is false, `E` names invalid input, nonfinite arithmetic, or a singular solve.

**Example:** The call above uses Alpha=[0.06,0.1,0.12] and the buffers in the program below. Its output is:

```text
0.443139 0.009611 -0.110231
```

**Method:** Three-dimensional horseshoe influences, a dense solve and Trefftz-plane induced drag.

For VLM, omit `Options` for a plain wing. Otherwise give `G.Vlm_Options` with `Strip_Spacing` (`Equal` or `Cosine`), `Dihedral` in [-1.2,1.2] radians, `Moment_Ref` as finite [x,z] in half-span units, and zero or N `Camber_Slope` values in [-1,1]. Panel order is strip then chord row. Station positions for lifting line are theta=pi*(j+1)/(n+1), y/b=-cos(theta)/2. Positive roll means more lift at positive y.

The complete example is [general_example.adb](https://github.com/ricemath/ricemath-aero-basic/blob/main/ada/examples/general_example.adb):

```ada
with Ada.Text_IO;
with Ricemath_Aero_Basic; use Ricemath_Aero_Basic;
with Ricemath_Aero_Basic.General;
procedure General_Example is
   package G is new Ricemath_Aero_Basic.General (Long_Float);
   package IO is new Ada.Text_IO.Float_IO (Long_Float);
   Work : G.Real_Array (0 .. 109) := [others => 0.0];
   Alpha : constant G.Real_Array := [0.06, 0.1, 0.12];
   Result : G.Triple;
   Ok : Boolean;
   E : Error;
   function Curve (Station : Natural; Angle : Long_Float) return Long_Float is
      pragma Unreferenced (Station);
   begin return 6.0 * Angle / (1.0 + Angle * Angle); end Curve;
   procedure Print is
   begin
      if not Ok then raise Program_Error with Message (E); end if;
      for I in Result'Range loop
         if I > 0 then Ada.Text_IO.Put (" "); end if;
         IO.Put (Result (I), Fore => 1, Aft => 6, Exp => 0);
      end loop;
      Ada.Text_IO.New_Line;
   end Print;
begin
   G.Lifting_Line_General (8.0, 0.4, Alpha, 6.0, Work, Result, Ok, E);
   Print;
   G.Lifting_Line_Nonlinear (8.0, 0.4, Alpha, Curve'Access,
     [0.1, 1.0E-10], 2000, Work, Result, Ok, E);
   Print;
   G.Vlm_General (6.0, 1.0, 0.0, 0.1, 10, 1, Work, Result, Ok, E);
   Print;
end General_Example;
```

<!-- expanded wing example output -->

```text
0.466521 0.009426 0.020240
0.464112 0.009325 0.019985
0.443139 0.009611 -0.110231
```

## Measured inputs and uncertainty

The plain calls above do not change. This section is for a caller that has a standard deviation for an input. Every plain procedure that has a measured form keeps its name; a second procedure with the same name takes `Measured` inputs in the same order. Today the measured forms cover the boundary-layer correlations of `Ricemath_Aero_Basic.Thwaites` except `Thwaites_Theta`: `Thwaites_Lambda`, `Thwaites_L_Cb`, `Thwaites_H_Cb`, `Kp_Delta_Star_Ratio`, `Kp_Theta_Ratio`, `Kp_Wall_Shear_Parameter`, `Head_H1_Cb`, `Head_Entrainment_F_Cb` and `Ludwieg_Tillmann_Cf`. The other modules stay plain for now.

Paired calls:

```ada
package T is new Ricemath_Aero_Basic.Thwaites (Long_Float);
Plain  : Long_Float;
R      : T.Measured_Result;
Ok     : Boolean;
E      : Error;
...
T.Thwaites_L_Cb (0.02, Plain, Ok, E);                           --  plain
T.Thwaites_L_Cb ((Value => 0.02, Std_Dev => 0.001), R, Ok, E);  --  measured
```

`Measured` has `Value` and `Std_Dev`; a deviation of zero means the input is exact. A deviation that is negative, infinite or not a number gives an `Invalid_Input` error named `std_dev`. A nominal value outside its range gives the same error as the plain call. `R.Value` is the plain result, bit for bit. `R.Std_Dev` is the propagated standard deviation and `R.Gradient` holds the partial derivatives in input order. With several inputs, the call without a matrix uses independent inputs; the overload with a `Correlation_Matrix` after the inputs uses the full covariance.

### Note

Each result has a `Note`. `T.Unc.Image (R.Note)` gives its text: `none`, `near_limit: <input>` when the two-standard-deviation interval of that input leaves its range (the value is still valid), or `unavailable: <reason>`. Near a seam where the formula changes, a small step gives a larger deviation and a `near_limit` note; a large step (a jump) leaves no output, and the call raises `Unavailable_Output` with the reason. `T.Unc.Get_Value (R)` raises the same exception for an unavailable output.

Plain calls do not change: their signatures, results and errors are the same, and they need no new package.

### Measured forms of Joukowski

`Joukowski.Point`, `Joukowski.Lift` and `Joukowski.Cp` have same-name overloads for `Measured` inputs, with an optional `Corr` matrix. `Point` and `Lift` give a `Unc.Result_List` (x, y; cl, chord, gamma). `Cp` gives one `Measured_Result`. Near the trailing edge theta = -beta the pressure has no single slope: `Cp` raises `Unavailable_Output`.

### Measured forms of the airfoil mean lines and thin-airfoil calls

`Naca5.Naca5_Surface`, `Naca5_Reflexed.Naca5_Reflex_Camber`, `Naca5_Reflexed.Naca5_Reflex_Surface`, `Naca6.Naca6_Mean_Line`, `Naca6.Naca6_Mean_Line_G_H`, `Thin_Airfoil.Thin_Naca4` and `Thin_Airfoil.Thin_Naca4_Fourier` have same-name overloads for `Measured` inputs, with an optional `Corr` matrix. The designation and the order `N` stay exact. The value has the bits of the plain call. The seam x = m (x = a for `Naca6`) gives a `near_limit` note or an unavailable output.

The package `Ricemath_Aero_Basic.Airspeed` has `Measured` forms of `Mach_From_Impact_Pressure`, `Cas_From_Mach`, `Tas_From_Cas` and `Total_Temperature`. At Mach 0, `Mach_From_Impact_Pressure` raises `Unavailable_Output` on value access, because the slope is not finite.

### Example: a plain call and a call with an uncertainty

Every function named in the sections above has the plain call and the measured form. This example uses `Naca4.Camber`.

Plain call (the result is a `Pair`):

```ada
Naca4.Camber (0.04, 0.4, 0.7, R, Ok, E);
```

Call with an uncertainty (the result is a `Unc.Result_List` of yc and slope; a deviation of zero means the input is exact):

```ada
Naca4.Camber
  ((Value => 0.04, Std_Dev => 0.001), (Value => 0.4, Std_Dev => 0.0),
   (Value => 0.7, Std_Dev => 0.0), L, Ok, E);
```

### Uncertain helpers

The package `Ricemath_Aero_Basic.Uncertain` holds the types and the helper subprograms of the measured forms. Each has a section below. A caller uses `Image`, `Get_Value` and `Get_Std_Dev`. The other subprograms are for the packages of the measured forms.

### Image

`Image (N)` gives the text of a `Note_Record`: `none`, `near_limit: <input>` or `unavailable: <reason>`.

### Get_Value

`Get_Value (R)` gives the value of a `Measured_Result`. It raises `Unavailable_Output` when the note of the output says `unavailable`.

### Get_Std_Dev

`Get_Std_Dev (R)` gives the standard deviation of a `Measured_Result`. It raises `Unavailable_Output` when the output has no value.

### Identity

`Identity (N)` gives the N by N identity matrix. It is the correlation matrix when the caller gives none.

### Check_Std_Devs

`Check_Std_Devs (S, Ok, E)` sets `Ok` to False and gives an `Invalid_Input` error named `std_dev` when a deviation is negative, infinite or not a number.

### Check_Corr

`Check_Corr (C, N, Ok, E)` checks that the correlation matrix is square, has a unit diagonal, is symmetric and has entries from -1 to 1.

### Deviation

`Deviation (G, S, C)` gives the square root of the sum over i and j of `G(i) G(j) C(i, j) S(i) S(j)`.

### Near_Limit_Of

`Near_Limit_Of (X, S, Lo, Hi)` is True when `X - 2 S` or `X + 2 S` is outside `Lo .. Hi`. A deviation of zero gives False.

### Near

`Near (Name)` gives a note of the kind `near_limit` for the input `Name`.

### Gone

`Gone (Reason)` gives a note of the kind `unavailable` with the reason.

### Seam_One

`Seam_One` handles a seam of one input: it gives the total deviation and the gradient of the winning side. A step of at most 0.01 times the deviation is a corner; a larger step is a jump.

## Airspeed and viscosity

These functions have the same results as the Rust functions of the same name. They are in the generic packages `Airspeed` and `Viscosity`, for example `package A is new Ricemath_Aero_Basic.Airspeed (Long_Float);`. Call one with plain numbers first: `A.Impact_Pressure (0.8, 95000.0, R, Ok, E);`. Each call is a procedure. It sets `Result`, and `Ok` is `True` when there is a result. When `Ok` is `False`, `E` names the input that is out of range. Every function gives one number, so no result record is needed. All work is done in `Long_Float`, and the result is rounded once to `Real`.

The `_at_altitude` forms take a geopotential altitude in m (-5000 to 84852) and read the temperature and pressure from `Standard_Atmosphere`. An altitude out of range gives the error name `h`. `Mach_From_Impact_Pressure`, `Cas_From_Mach`, `Tas_From_Cas` and `Total_Temperature` have same-name overloads for `Measured` inputs, with an optional `Corr` matrix. Each gives one `Measured_Result`. The value is the plain result. At Mach 0 the slope of the inverse is not finite, so `Mach_From_Impact_Pressure` raises `Unavailable_Output` when an input has a deviation. The other airspeed forms have no measured form.

A callback error cannot cross a C call. The functions below take no callback from the caller. The test `airspeed C call callback` shows that an exception in a callback of `Solve.Bisect` stays inside a call with convention C and becomes a status.

### Impact_Pressure

**In plain words:** Gives the impact pressure qc, the pressure that a Pitot tube reads above the static pressure.

**Call:** `A.Impact_Pressure (0.8, 95000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Impact_Pressure (0.8, 95000.0, R, Ok, E);
```

The result `R` gives `49812.3009081`.

**Method:** the Rust function `impact_pressure`, translated to Ada.

### Impact_Pressure_Gamma

**In plain words:** Gives the impact pressure for a gas with the ratio of specific heats gamma.

**Call:** `A.Impact_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Impact_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);
```

The result `R` gives `46330.5361833`.

**Method:** the Rust function `impact_pressure_gamma`, translated to Ada.

### Mach_From_Impact_Pressure

**In plain words:** Gives the Mach number from the impact pressure qc and the static pressure.

**Call:** `A.Mach_From_Impact_Pressure (12000.0, 95000.0, R, Ok, E);`

**Inputs:** qc in Pa (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Mach_From_Impact_Pressure (12000.0, 95000.0, R, Ok, E);
```

The result `R` gives `0.41575474349`.

**Method:** the Rust function `mach_from_impact_pressure`, translated to Ada.

### Mach_From_Impact_Pressure_Gamma

**In plain words:** Gives the Mach number from qc and the static pressure for a gas with gamma.

**Call:** `A.Mach_From_Impact_Pressure_Gamma (12000.0, 95000.0, 1.3, R, Ok, E);`

**Inputs:** qc in Pa (0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Mach_From_Impact_Pressure_Gamma (12000.0, 95000.0, 1.3, R, Ok, E);
```

The result `R` gives `0.430741091158`.

**Method:** the Rust function `mach_from_impact_pressure_gamma`, translated to Ada.

### Cas_From_Mach

**In plain words:** Gives the calibrated airspeed (CAS) from the Mach number and the static pressure.

**Call:** `A.Cas_From_Mach (0.8, 95000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Cas_From_Mach (0.8, 95000.0, R, Ok, E);
```

The result `R` gives `264.71525605`.

**Method:** the Rust function `cas_from_mach`, translated to Ada.

### Mach_From_Cas

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `A.Mach_From_Cas (200.0, 95000.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Mach_From_Cas (200.0, 95000.0, R, Ok, E);
```

The result `R` gives `0.605407628991`.

**Method:** the Rust function `mach_from_cas`, translated to Ada.

### Tas_From_Mach

**In plain words:** Gives the true airspeed (TAS) from the Mach number and the static temperature.

**Call:** `A.Tas_From_Mach (0.8, 260.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); temperature in K (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Tas_From_Mach (0.8, 260.0, R, Ok, E);
```

The result `R` gives `258.595985398`.

**Method:** the Rust function `tas_from_mach`, translated to Ada.

### Mach_From_Tas

**In plain words:** Gives the Mach number from the true airspeed and the static temperature.

**Call:** `A.Mach_From_Tas (250.0, 260.0, R, Ok, E);`

**Inputs:** tas in m/s (0 or more); temperature in K (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Mach_From_Tas (250.0, 260.0, R, Ok, E);
```

The result `R` gives `0.773407211608`.

**Method:** the Rust function `mach_from_tas`, translated to Ada.

### Cas_From_Tas

**In plain words:** Gives the calibrated airspeed from the true airspeed, the static pressure and the static temperature.

**Call:** `A.Cas_From_Tas (250.0, 95000.0, 260.0, R, Ok, E);`

**Inputs:** tas in m/s (0 or more); static_pressure in Pa (above 0); temperature in K (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Cas_From_Tas (250.0, 95000.0, 260.0, R, Ok, E);
```

The result `R` gives `255.855865275`.

**Method:** the Rust function `cas_from_tas`, translated to Ada.

### Tas_From_Cas

**In plain words:** Gives the true airspeed from the calibrated airspeed, the static pressure and the static temperature.

**Call:** `A.Tas_From_Cas (200.0, 95000.0, 260.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0); temperature in K (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Tas_From_Cas (200.0, 95000.0, 260.0, R, Ok, E);
```

The result `R` gives `195.694977983`.

**Method:** the Rust function `tas_from_cas`, translated to Ada.

### Eas_From_Mach

**In plain words:** Gives the equivalent airspeed (EAS) from the Mach number and the static pressure.

**Call:** `A.Eas_From_Mach (0.8, 95000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Eas_From_Mach (0.8, 95000.0, R, Ok, E);
```

The result `R` gives `263.601521555`.

**Method:** the Rust function `eas_from_mach`, translated to Ada.

### Eas_From_Tas

**In plain words:** Gives the equivalent airspeed from the true airspeed and the air density.

**Call:** `A.Eas_From_Tas (250.0, 1.0, R, Ok, E);`

**Inputs:** tas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Eas_From_Tas (250.0, 1.0, R, Ok, E);
```

The result `R` gives `225.877053549`.

**Method:** the Rust function `eas_from_tas`, translated to Ada.

### Tas_From_Eas

**In plain words:** Gives the true airspeed from the equivalent airspeed and the air density.

**Call:** `A.Tas_From_Eas (200.0, 1.0, R, Ok, E);`

**Inputs:** eas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Tas_From_Eas (200.0, 1.0, R, Ok, E);
```

The result `R` gives `221.359359946`.

**Method:** the Rust function `tas_from_eas`, translated to Ada.

### Eas_From_Cas

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `A.Eas_From_Cas (200.0, 95000.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Eas_From_Cas (200.0, 95000.0, R, Ok, E);
```

The result `R` gives `199.482965204`.

**Method:** the Rust function `eas_from_cas`, translated to Ada.

### Dynamic_Pressure

**In plain words:** Gives the dynamic pressure from the Mach number and the static pressure.

**Call:** `A.Dynamic_Pressure (0.8, 95000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Dynamic_Pressure (0.8, 95000.0, R, Ok, E);
```

The result `R` gives `42560`.

**Method:** the Rust function `dynamic_pressure`, translated to Ada.

### Dynamic_Pressure_Gamma

**In plain words:** Gives the dynamic pressure from the Mach number, the static pressure and gamma.

**Call:** `A.Dynamic_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Dynamic_Pressure_Gamma (0.8, 95000.0, 1.3, R, Ok, E);
```

The result `R` gives `39520`.

**Method:** the Rust function `dynamic_pressure_gamma`, translated to Ada.

### Dynamic_Pressure_From_Tas

**In plain words:** Gives the dynamic pressure from the true airspeed and the air density.

**Call:** `A.Dynamic_Pressure_From_Tas (250.0, 1.0, R, Ok, E);`

**Inputs:** tas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Dynamic_Pressure_From_Tas (250.0, 1.0, R, Ok, E);
```

The result `R` gives `31250`.

**Method:** the Rust function `dynamic_pressure_from_tas`, translated to Ada.

### Compressibility_Ratio

**In plain words:** Gives the ratio of the impact pressure to the dynamic pressure; it is 1 at Mach 0.

**Call:** `A.Compressibility_Ratio (0.8, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Compressibility_Ratio (0.8, R, Ok, E);
```

The result `R` gives `1.17040180705`.

**Method:** the Rust function `compressibility_ratio`, translated to Ada.

### Total_Temperature

**In plain words:** Gives the total temperature from the static temperature, the Mach number and the recovery factor.

**Call:** `A.Total_Temperature (260.0, 0.8, 0.9, R, Ok, E);`

**Inputs:** static_temperature in K (above 0); Mach number (no unit, 0 or more); recovery_factor, no unit (0 to 1). All inputs must be finite numbers.

**Result:** `Result`, one number in K.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Total_Temperature (260.0, 0.8, 0.9, R, Ok, E);
```

The result `R` gives `289.952`.

**Method:** the Rust function `total_temperature`, translated to Ada.

### Static_Temperature

**In plain words:** Gives the static temperature from the total temperature, the Mach number and the recovery factor.

**Call:** `A.Static_Temperature (280.0, 0.8, 0.9, R, Ok, E);`

**Inputs:** total_temperature in K (above 0); Mach number (no unit, 0 or more); recovery_factor, no unit (0 to 1). All inputs must be finite numbers.

**Result:** `Result`, one number in K.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Static_Temperature (280.0, 0.8, 0.9, R, Ok, E);
```

The result `R` gives `251.076040172`.

**Method:** the Rust function `static_temperature`, translated to Ada.

### Knots_To_Ms

**In plain words:** Changes a speed in knots to metres per second (1852/3600).

**Call:** `A.Knots_To_Ms (250.0, R, Ok, E);`

**Inputs:** knots. All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Knots_To_Ms (250.0, R, Ok, E);
```

The result `R` gives `128.611111111`.

**Method:** the Rust function `knots_to_ms`, translated to Ada.

### Feet_To_M

**In plain words:** Changes a length in feet to metres (0.3048).

**Call:** `A.Feet_To_M (30000.0, R, Ok, E);`

**Inputs:** feet. All inputs must be finite numbers.

**Result:** `Result`, one number in m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Feet_To_M (30000.0, R, Ok, E);
```

The result `R` gives `9144`.

**Method:** the Rust function `feet_to_m`, translated to Ada.

### Sutherland_Viscosity

**In plain words:** Gives the dynamic viscosity of a gas with the law of Sutherland.

**Call:** `V.Sutherland_Viscosity (288.15, 1.716E-05, 273.15, 110.4, R, Ok, E);`

**Inputs:** t in K (above 0); mu_ref in Pa s (above 0); t_ref in K (above 0); s in K (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
V.Sutherland_Viscosity (288.15, 1.716E-05, 273.15, 110.4, R, Ok, E);
```

The result `R` gives `1.78929762604e-05`.

**Method:** the Rust function `sutherland_viscosity`, translated to Ada.

### Kinematic_Viscosity

**In plain words:** Gives the kinematic viscosity: the dynamic viscosity divided by the density.

**Call:** `V.Kinematic_Viscosity (1.8E-05, 1.2, R, Ok, E);`

**Inputs:** mu in Pa s (above 0); density in kg/m^3 (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m^2/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
V.Kinematic_Viscosity (1.8E-05, 1.2, R, Ok, E);
```

The result `R` gives `1.5e-05`.

**Method:** the Rust function `kinematic_viscosity`, translated to Ada.

### Reynolds_Number

**In plain words:** Gives the Reynolds number from the density, the speed, a length and the dynamic viscosity.

**Call:** `V.Reynolds_Number (1.2, 50.0, 2.0, 1.8E-05, R, Ok, E);`

**Inputs:** density in kg/m^3 (above 0); speed in m/s (0 or more); length in m (above 0); mu in Pa s (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
V.Reynolds_Number (1.2, 50.0, 2.0, 1.8E-05, R, Ok, E);
```

The result `R` gives `6666666.66667`.

**Method:** the Rust function `reynolds_number`, translated to Ada.

### Reynolds_Per_Length

**In plain words:** Gives the Reynolds number for one metre of length from the Mach number, the static pressure, the static temperature and the dynamic viscosity.

**Call:** `V.Reynolds_Per_Length (0.8, 95000.0, 260.0, 1.8E-05, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); temperature in K (above 0); mu in Pa s (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in 1/m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
V.Reynolds_Per_Length (0.8, 95000.0, 260.0, 1.8E-05, R, Ok, E);
```

The result `R` gives `18286783.8478`.

**Method:** the Rust function `reynolds_per_length`, translated to Ada.

### Impact_Pressure_At_Altitude

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `A.Impact_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Impact_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);
```

The result `R` gives `28324.8012288`.

**Method:** the Rust function `impact_pressure_at_altitude`, translated to Ada.

### Cas_From_Mach_At_Altitude

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `A.Cas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Cas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);
```

The result `R` gives `205.545941247`.

**Method:** the Rust function `cas_from_mach_at_altitude`, translated to Ada.

### Mach_From_Cas_At_Altitude

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `A.Mach_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Mach_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
```

The result `R` gives `0.779594017561`.

**Method:** the Rust function `mach_from_cas_at_altitude`, translated to Ada.

### Tas_From_Mach_At_Altitude

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `A.Tas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Tas_From_Mach_At_Altitude (0.8, 5000.0, R, Ok, E);
```

The result `R` gives `256.423605798`.

**Method:** the Rust function `tas_from_mach_at_altitude`, translated to Ada.

### Tas_From_Cas_At_Altitude

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `A.Tas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Tas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
```

The result `R` gives `249.882886302`.

**Method:** the Rust function `tas_from_cas_at_altitude`, translated to Ada.

### Cas_From_Tas_At_Altitude

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `A.Cas_From_Tas_At_Altitude (250.0, 5000.0, R, Ok, E);`

**Inputs:** tas in m/s (0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Cas_From_Tas_At_Altitude (250.0, 5000.0, R, Ok, E);
```

The result `R` gives `200.099119369`.

**Method:** the Rust function `cas_from_tas_at_altitude`, translated to Ada.

### Eas_From_Cas_At_Altitude

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `A.Eas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);`

**Inputs:** cas in m/s (0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Eas_From_Cas_At_Altitude (200.0, 5000.0, R, Ok, E);
```

The result `R` gives `193.705324005`.

**Method:** the Rust function `eas_from_cas_at_altitude`, translated to Ada.

### Dynamic_Pressure_At_Altitude

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `A.Dynamic_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);`

**Inputs:** Mach number (no unit, 0 or more); Altitude in m (geopotential, -5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, one number in Pa.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), an altitude out of range is named `h`, or `Not_Finite` when the result is not finite.

**Example:**

```ada
A.Dynamic_Pressure_At_Altitude (0.8, 5000.0, R, Ok, E);
```

The result `R` gives `24200.9206225`.

**Method:** the Rust function `dynamic_pressure_at_altitude`, translated to Ada.

## Atmosphere

The generic package `Atmosphere` has the 1976 standard atmosphere and the altitude maps, for example `package M is new Ricemath_Aero_Basic.Atmosphere (Long_Float);`. Each call is a procedure with `Ok` and `E` as in the airspeed functions. All work is done in `Long_Float`, and the result is rounded once to `Real`. The gas constant is 8.31432 J/(mol K), the value of the 1976 standard.

### Standard_Atmosphere

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `M.Standard_Atmosphere (5000.0, S, Ok, E);`

**Inputs:** h, the geopotential altitude in m (-5000 to 84852). All inputs must be finite numbers.

**Result:** `Result`, an array of 4 numbers: temperature in K, pressure in Pa, density in kg/m^3 and speed of sound in m/s.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), `h` when the altitude is out of range, or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Standard_Atmosphere (5000.0, S, Ok, E);
```

The result `S (1)` gives `54019.9121038`.

**Method:** the Rust function `standard_atmosphere`, translated to Ada.

### Geopotential_Altitude

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `M.Geopotential_Altitude (10000.0, 6356766.0, R, Ok, E);`

**Inputs:** z in m (above -r0); r0 in m (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Geopotential_Altitude (10000.0, 6356766.0, R, Ok, E);
```

The result `R` gives `9984.29343877`.

**Method:** the Rust function `geopotential_altitude`, translated to Ada.

### Geometric_Altitude

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `M.Geometric_Altitude (9984.3, 6356766.0, R, Ok, E);`

**Inputs:** h in m (below r0); r0 in m (above 0). All inputs must be finite numbers.

**Result:** `Result`, one number in m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Geometric_Altitude (9984.3, 6356766.0, R, Ok, E);
```

The result `R` gives `10000.0065819`.

**Method:** the Rust function `geometric_altitude`, translated to Ada.

### Pressure_Altitude

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `M.Pressure_Altitude (54048.0, R, Ok, E);`

**Inputs:** p in Pa (from the pressure at 84852 m to the pressure at -5000 m). All inputs must be finite numbers.

**Result:** `Result`, one number in m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), `p` when the pressure is out of range, or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Pressure_Altitude (54048.0, R, Ok, E);
```

The result `R` gives `4996.10989563`.

**Method:** the Rust function `pressure_altitude`, translated to Ada.

### Density_Altitude

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `M.Density_Altitude (0.7364, R, Ok, E);`

**Inputs:** rho in kg/m^3 (from the density at 84852 m to the density at -5000 m). All inputs must be finite numbers.

**Result:** `Result`, one number in m.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), `rho` when the density is out of range, or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Density_Altitude (0.7364, R, Ok, E);
```

The result `R` gives `4996.42696996`.

**Method:** the Rust function `density_altitude`, translated to Ada.

### Prandtl_Glauert

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `M.Prandtl_Glauert (-0.6, 0.6, R, Ok, E);`

**Inputs:** value, a pressure coefficient or a lift slope; Mach number (0 or more, less than 1). All inputs must be finite numbers.

**Result:** `Result`, one number in no unit.

**Errors:** `Ok` is `False` and `E` is `Invalid_Input` with the name of the input that is not valid (`E.Name`), `mach` when it is not below 1, or `Not_Finite` when the result is not finite.

**Example:**

```ada
M.Prandtl_Glauert (-0.6, 0.6, R, Ok, E);
```

The result `R` gives `-0.75`.

**Method:** the Rust function `prandtl_glauert`, translated to Ada.

## Errors

`Error` is a record with the kind `Invalid_Input`, `Not_Finite`, `Not_Converged` or `Singular`. `Invalid_Input` has a `Name` and a `Reason`. `Not_Converged` has `Steps`. No procedure raises an exception for bad input. Call `Message (E)` for the text.

## Number types

Each package is generic over `Real`. Use `Float` or `Long_Float`. A result can differ from the Rust result in the last bits, because the math functions of the Ada run time are not the same as the Rust ones.

## Accuracy

The Ada tests keep every result within the bound of the Rust tests. The build has no fused multiply-add (`-ffp-contract=off`).

## Release notes

Version 0.1.1: the first Ada release. It has 13 of the 22 functions of the Rust crate. The other 9 are listed above.

## Help

Write to info@ricemath.com, or read [the home page](https://ricemath.com/aerobasic).

## Technical notes

The Ada code is in `ada/src/`. Its unit tests (AUnit) are in `ada/tests/` and run in `tools/gate.sh`. The helper packages `Float_Ops` and `Constants`, the generic procedure `Solve.Bisect` and the test helpers `Gap_Direct`, `Gap_Series` and `Gap` are part of the packages but are not user functions. The test `Doc_Tests` keeps the function list and the example of this page equal to the code.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
