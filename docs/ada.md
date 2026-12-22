# ricemath_aero_basic for Ada

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1670 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. You give a few numbers, and th <<cut 224 chars by kit>>

## Install

Add the crate to your Alire project:

```sh
alr with ricemath_aero_basic
```

Or use a clone of the repository:

```sh
alr with ricemath_aero_basic --use=../ricemath-aero-basic/ada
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

Each package is generic over a float type `Real`. The examples use `Long_Float` and write `Naca4`, `Naca5`, `Joukowski`, `Thin_Airfoil`, `Nodes`, `Linalg`, `Lifting_Line` and `Vlm` for the instances, for example `package Naca4 is new Ricema <<cut 229 chars by kit>>

Not in this language: batch_kernel, elliptic_wing_batch, hess_smith, naca4_camber, naca4_camber_batch, naca4_thickness, naca4_thickness_batch, naca4_thickness_max, naca5_surface

### Naca4_Surface

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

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

### Thin_Naca4

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `Thin_Airfoil.Thin_Naca4 (M, P, Alpha, Result, Ok, E)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| M | Real | chord fraction | maximum camber | 0 to 0.5 |
| P | Real | chord fraction | place of maximum camber | 0 to less than 1 |
| Alpha | Real | radian | angle of attack | finite |

**Result:** `Result` is `Quad`: zero-lift angle (radian), lift coefficient, moment about the front, moment about the quarter chord. The three coefficients have no unit.

**Errors:** `Invalid_Input` with name `m`, `p` or `alpha`; `Not_Finite`.

**Example:**

```ada
Thin_Airfoil.Thin_Naca4 (0.02, 0.4, 0.0698, Q, Ok, E);
```

```text
-0.036255 0.666361 -0.219710 -0.053120
```

**Method:** Thin-airfoil theory with Fourier terms of the mean line.

### Thin_Naca4_Fourier

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term  <<cut 8 chars by kit>>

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
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 11194 bytes)
