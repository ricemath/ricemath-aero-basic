# pyrmathaerobasic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-aero-basic/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-aero-basic/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-aero-basic/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-aero-basic/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

`pyrmathaerobasic` is the Python package of this library. It is for people who write Python. You do not need to know Rust.
The package gives you airfoil shapes (NACA 4-digit and 5-digit, Joukowski), thin-airfoil theory, a panel method, and the lift and induced drag of finite wings (lifting line and vortex lattice).
The methods assume smooth, steady, incompressible air with no friction: no boundary layer and no stall.
The calculations run in a compiled core, so the results are the same on every platform that the package supports.

## Install

```sh
pip install pyrmathaerobasic
```

- The package needs Python 3.11 or newer. One wheel works on all Python versions from 3.11.
- Linux x86_64 and aarch64 (manylinux), macOS x86_64 and arm64 (macOS 11.0 or newer), and Windows AMD64 have a wheel.
- The package has no other package to install with it.

| Platform | Package | State |
|---|---|---|
| Linux, macOS and Windows (the platforms above) | wheel | on PyPI |
| Other platforms with Rust (for example FreeBSD, riscv64 or ppc64le) | source package | not on PyPI yet |
| Free-threaded Python 3.14t (Linux, macOS, Windows) | wheel for 3.14t | built for each release, not on PyPI yet |

Use this line in your program:

```python
import pyrmathaerobasic as aero
```

See the [install guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-install.md) if the install fails. The [Python document](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md) has the technical details of the package.

## Quick start

This program calculates the lift of a NACA 2412 section at 4 degrees with 24 panels, and the lift and induced drag of a wing:

```python
import math

import pyrmathaerobasic as aero

alpha = math.radians(4)
nodes = aero.naca4_nodes(0.02, 0.4, 0.12, aero.TrailingEdge.CLOSED, 24)
section = aero.hess_smith(nodes, alpha)
print(f"section: cl = {section.cl_circulation:.4f}, lowest cp = {min(section.cp):.4f}")

wing = aero.vlm(aspect_ratio=8, taper=0.5, sweep=0.2, alpha=alpha, n=40)
print(f"wing: CL = {wing.cl:.4f}, CDi = {wing.cdi:.5f}")
```

Output:

```text
section: cl = 0.7429, lowest cp = -1.3751
wing: CL = 0.3311, CDi = 0.00428
```

This program gives a wrong input. The function raises an error, and the program prints the cause:

```python
import pyrmathaerobasic as aero

try:
    aero.naca4_thickness(0.12, 1.5, aero.TrailingEdge.CLOSED)
except aero.InvalidInputError as error:
    print(f"wrong input: {error.name} - {error.reason}")
```

Output:

```text
wrong input: x - is outside its stated range
```

## Functions

Angles are in radians. Airfoil lengths are in units of the chord (the chord is 1).
Each function has an `_f32` form that works with 32-bit numbers, for example `vlm` and `vlm_f32`. It has the same arguments and the same result type.
Click a name to go to its section.

| Group | Functions |
| --- | --- |
| NACA 4-digit shapes | [`naca4_thickness`](#naca4_thickness), [`naca4_camber`](#naca4_camber), [`naca4_surface`](#naca4_surface), [`naca4_thickness_max`](#naca4_thickness_max) |
| NACA 5-digit shapes | [`naca5_constants`](#naca5_constants), [`naca5_camber`](#naca5_camber), [`naca5_surface`](#naca5_surface) |
| Thin-airfoil theory | [`thin_naca4`](#thin_naca4), [`thin_naca4_fourier`](#thin_naca4_fourier) |
| Joukowski airfoil | [`joukowski_point`](#joukowski_point), [`joukowski_lift`](#joukowski_lift), [`joukowski_cp`](#joukowski_cp) |
| Panel method | [`naca4_nodes`](#naca4_nodes), [`hess_smith`](#hess_smith) |
| Finite wings | [`lifting_line`](#lifting_line), [`elliptic_wing`](#elliptic_wing), [`vlm`](#vlm) |
| Linear equations | [`solve_dense`](#solve_dense) |
| Atmosphere | [`standard_atmosphere`](#standard_atmosphere), [`geopotential_altitude`](#geopotential_altitude), [`geometric_altitude`](#geometric_altitude), [`pressure_altitude`](#pressure_altitude), [`density_altitude`](#density_altitude), [`prandtl_glauert`](#prandtl_glauert) |
| Boundary layer | [`thwaites_theta`](#thwaites_theta), [`thwaites_lambda`](#thwaites_lambda), [`kp_delta_star_ratio`](#kp_delta_star_ratio), [`kp_theta_ratio`](#kp_theta_ratio), [`kp_wall_shear_parameter`](#kp_wall_shear_parameter), [`ludwieg_tillmann_cf`](#ludwieg_tillmann_cf) |

Words to know:

- **Chord:** the straight line from the front edge to the back edge of an airfoil.
- **Mean line:** the curved line half way between the top surface and the bottom surface.
- **Camber:** how much the airfoil curves.
- **Angle of attack:** the angle between the chord and the direction of the air.
- **CL and CDi:** the lift coefficient and the induced drag coefficient. They are numbers with no unit.
- **cp:** the pressure coefficient. It is a number with no unit.

### `naca4_thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

- **Call:** `aero.naca4_thickness(t: float, x: float, te: int) -> float`. The `_f32` form is `naca4_thickness_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `t` | `float` | chord | full thickness. Use 0.12 for a NACA 0012 | above 0, at most 1 |
  | `x` | `float` | chord | place along the chord (0 is the front) | 0 to 1 |
  | `te` | `TrailingEdge` | none | `OPEN` keeps a small thickness at the back edge. `CLOSED` makes it sharp | `TrailingEdge.OPEN` or `TrailingEdge.CLOSED` |

- **Result:** a `float` in chord units: half of the full thickness at `x`.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `t` or `x` is NaN, infinite or out of range. Give a finite value inside the limits.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  half = aero.naca4_thickness(0.12, 0.3, aero.TrailingEdge.CLOSED)
  print(f"half thickness = {half:.5f}")
  ```

  ```text
  half thickness = 0.06001
  ```

- **Method:** it uses the polynomial that defines the NACA thickness.

### `naca4_camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `aero.naca4_camber(m: float, p: float, x: float) -> Camber`. The `_f32` form is `naca4_camber_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `m` | `float` | chord | largest camber. Use 0.02 for a NACA 2412 | 0 to 0.5 |
  | `p` | `float` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `x` | `float` | chord | place along the chord | 0 to 1 |

- **Result:** a `Camber` named tuple (also used by `naca5_camber`). Its fields are `yc`, the height of the mean line (chord), and `slope`, the slope of the mean line (no unit, not an angle).
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): an argument is NaN, infinite or out of range, or `p` is 0 while `m` is above 0. Give a finite value inside the limits.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  c = aero.naca4_camber(0.02, 0.4, 0.2)
  print(f"yc = {c.yc:.5f}, slope = {c.slope:.5f}")
  ```

  ```text
  yc = 0.01500, slope = 0.05000
  ```

- **Method:** it uses two parabolas that join at the place of the largest camber.

### `naca4_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

- **Call:** `aero.naca4_surface(m: float, p: float, t: float, x: float, te: int) -> Surface`. The `_f32` form is `naca4_surface_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `m` | `float` | chord | largest camber | 0 to 0.5 |
  | `p` | `float` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `t` | `float` | chord | full thickness | above 0, at most 1 |
  | `x` | `float` | chord | place on the mean line | 0 to 1 |
  | `te` | `TrailingEdge` | none | open or closed back edge | `TrailingEdge.OPEN` or `TrailingEdge.CLOSED` |

- **Result:** a `Surface` named tuple (also used by `naca5_surface`). Its fields are `xu` and `yu`, the point on the top surface, and `xl` and `yl`, the point on the bottom surface. All are in chord units.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `m`, `p`, `t` or `x` is NaN, infinite or out of range. Give a finite value inside the limits.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  s = aero.naca4_surface(0.02, 0.4, 0.12, 0.5, aero.TrailingEdge.CLOSED)
  print(f"top ({s.xu:.4f}, {s.yu:.4f}), bottom ({s.xl:.4f}, {s.yl:.4f})")
  ```

  ```text
  top (0.5006, 0.0723), bottom (0.4994, -0.0334)
  ```

- **Method:** it adds the half thickness to the mean line along the normal of the mean line.

### `naca4_thickness_max`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

- **Call:** `aero.naca4_thickness_max(t: float, te: int) -> ThicknessMax`. The `_f32` form is `naca4_thickness_max_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `t` | `float` | chord | full thickness | above 0, at most 1 |
  | `te` | `TrailingEdge` | none | open or closed back edge | `TrailingEdge.OPEN` or `TrailingEdge.CLOSED` |

- **Result:** a `ThicknessMax` named tuple. Its fields are `x`, the place of the largest thickness (about 0.3 of the chord), and `value`, the half thickness there (chord).
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `t` is NaN, infinite or out of range. Give a finite value inside the limits.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  top = aero.naca4_thickness_max(0.12, aero.TrailingEdge.CLOSED)
  print(f"thickest at x = {top.x:.4f}, half thickness = {top.value:.5f}")
  ```

  ```text
  thickest at x = 0.2995, half thickness = 0.06001
  ```

- **Method:** it finds the place where the slope of the thickness is zero, with a bisection search (it halves an interval again and again).

### `naca5_constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

- **Call:** `aero.naca5_constants(design_cl: float, p: float) -> Naca5Constants`. The `_f32` form is `naca5_constants_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `design_cl` | `float` | none | the lift coefficient that the curve is made for | above 0, at most 2 |
  | `p` | `float` | chord | place of the largest camber | 0.05 to 0.4 |

- **Result:** a `Naca5Constants` named tuple. Its fields are `m`, the place where the two parts of the curve join (it is not the camber height), and `k1`, the scale of the curve.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `design_cl` or `p` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  k = aero.naca5_constants(0.3, 0.15)
  print(f"m = {k.m:.5f}, k1 = {k.k1:.4f}")
  ```

  ```text
  m = 0.20268, k1 = 15.9197
  ```

- **Method:** it solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `naca5_camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

- **Call:** `aero.naca5_camber(design_cl: float, p: float, x: float) -> Camber`. The `_f32` form is `naca5_camber_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `design_cl` | `float` | none | design lift coefficient | above 0, at most 2 |
  | `p` | `float` | chord | place of the largest camber | 0.05 to 0.4 |
  | `x` | `float` | chord | place along the chord | 0 to 1 |

- **Result:** a `Camber` named tuple with the fields `yc` (height of the mean line, chord) and `slope` (no unit).
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): an argument is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  c = aero.naca5_camber(0.3, 0.15, 0.5)
  print(f"yc = {c.yc:.5f}, slope = {c.slope:.5f}")
  ```

  ```text
  yc = 0.01105, slope = -0.02209
  ```

- **Method:** it uses the two cubic parts of the standard mean line.

### `naca5_surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

- **Call:** `aero.naca5_surface(design_cl: float, p: float, t: float, x: float, te: int) -> Surface`. The `_f32` form is `naca5_surface_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `design_cl` | `float` | none | design lift coefficient | above 0, at most 2 |
  | `p` | `float` | chord | place of the largest camber | 0.05 to 0.4 |
  | `t` | `float` | chord | full thickness | above 0, at most 1 |
  | `x` | `float` | chord | place on the mean line | 0 to 1 |
  | `te` | `TrailingEdge` | none | open or closed back edge | `TrailingEdge.OPEN` or `TrailingEdge.CLOSED` |

- **Result:** a `Surface` named tuple with the fields `xu`, `yu` (top point) and `xl`, `yl` (bottom point), in chord units.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `design_cl`, `p`, `t` or `x` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  s = aero.naca5_surface(0.3, 0.15, 0.12, 0.5, aero.TrailingEdge.CLOSED)
  print(f"top ({s.xu:.4f}, {s.yu:.4f}), bottom ({s.xl:.4f}, {s.yl:.4f})")
  ```

  ```text
  top (0.5012, 0.0639), bottom (0.4988, -0.0418)
  ```

- **Method:** it adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `thin_naca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

- **Call:** `aero.thin_naca4(m: float, p: float, alpha: float) -> ThinAirfoil`. The `_f32` form is `thin_naca4_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `m` | `float` | chord | largest camber | 0 to 0.5 |
  | `p` | `float` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `alpha` | `float` | radian | angle of attack | finite |

- **Result:** a `ThinAirfoil` named tuple. Its fields are `alpha_l0`, the angle of zero lift (radian), `cl`, the lift coefficient, `cm_le`, the moment coefficient about the leading edge, and `cm_c4`, the moment coefficient about the quarter chord. All except `alpha_l0` have no unit.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `m`, `p` or `alpha` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  r = aero.thin_naca4(0.02, 0.4, math.radians(4))
  print(f"alpha_l0 = {r.alpha_l0:.5f}, cl = {r.cl:.4f}, cm_c4 = {r.cm_c4:.4f}")
  ```

  ```text
  alpha_l0 = -0.03625, cl = 0.6664, cm_c4 = -0.0531
  ```

- **Method:** it uses closed-form integrals of the slope of the mean line from thin-airfoil theory.

### `thin_naca4_fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

- **Call:** `aero.thin_naca4_fourier(m: float, p: float, n: int) -> float`. The `_f32` form is `thin_naca4_fourier_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `m` | `float` | chord | largest camber | 0 to 0.5 |
  | `p` | `float` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `n` | `int` | none | the number of the term | whole number, 1 to 100000 |

- **Result:** a `float` with no unit: the coefficient. It is 0 for a flat plate.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `m` or `p` is out of range, or `n` is 0 or above 100000. Give a value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): the result is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(f"A1 = {aero.thin_naca4_fourier(0.02, 0.4, 1):.5f}")
  ```

  ```text
  A1 = 0.08150
  ```

- **Method:** it uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `joukowski_point`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

- **Call:** `aero.joukowski_point(mux: float, muy: float, theta: float) -> Point`. The `_f32` form is `joukowski_point_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `mux` | `float` | none | the sideways offset of the circle. It sets the thickness | 0 to 0.5 |
  | `muy` | `float` | none | the up offset of the circle. It sets the camber | 0 to 0.5 |
  | `theta` | `float` | radian | the angle round the circle | finite |

- **Result:** a `Point` named tuple (also the item of `naca4_nodes`) with the fields `x` and `y`. The back edge is at x = 2, so the chord is not 1.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `mux`, `muy` or `theta` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  p = aero.joukowski_point(0.1, 0.05, 1.0)
  print(f"x = {p.x:.4f}, y = {p.y:.4f}")
  ```

  ```text
  x = 0.9079, y = 0.1619
  ```

- **Method:** it maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `joukowski_lift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

- **Call:** `aero.joukowski_lift(mux: float, muy: float, alpha: float) -> JoukowskiLift`. The `_f32` form is `joukowski_lift_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `mux` | `float` | none | sideways offset of the circle | 0 to 0.5 |
  | `muy` | `float` | none | up offset of the circle | 0 to 0.5 |
  | `alpha` | `float` | radian | angle of attack | finite |

- **Result:** a `JoukowskiLift` named tuple. Its fields are `cl`, the lift coefficient (no unit), `chord`, the length of the chord, and `gamma`, the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `mux`, `muy` or `alpha` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotConvergedError` (also an `ArithmeticError`): the search for the front edge did not end. The attribute `steps` has the number of steps. Change `mux` or `muy`.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  r = aero.joukowski_lift(0.1, 0.05, math.radians(4))
  print(f"cl = {r.cl:.4f}, chord = {r.chord:.4f}, gamma = {r.gamma:.4f}")
  ```

  ```text
  cl = 0.7889, chord = 4.0334, gamma = 1.5910
  ```

- **Method:** it uses the Kutta-Joukowski law with the circulation of the circle flow.

### `joukowski_cp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

- **Call:** `aero.joukowski_cp(mux: float, muy: float, alpha: float, theta: float) -> float`. The `_f32` form is `joukowski_cp_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `mux` | `float` | none | sideways offset of the circle | 0 to 0.5 |
  | `muy` | `float` | none | up offset of the circle | 0 to 0.5 |
  | `alpha` | `float` | radian | angle of attack | finite |
  | `theta` | `float` | radian | the angle round the circle | finite. Do not use the back edge angle, where the formula has no value |

- **Result:** a `float` with no unit: the pressure coefficient. The air speed is 1.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `mux`, `muy`, `alpha` or `theta` is NaN, infinite or out of range. Give a finite value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): the result is not finite, for example at the back edge. Use another `theta`.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  print(f"cp = {aero.joukowski_cp(0.1, 0.05, math.radians(4), 1.0):.4f}")
  ```

  ```text
  cp = -0.2531
  ```

- **Method:** it computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `naca4_nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

- **Call:** `aero.naca4_nodes(m: float, p: float, t: float, te: int, n: int) -> tuple[Point, ...]`. The `_f32` form is `naca4_nodes_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `m` | `float` | chord | largest camber | 0 to 0.5 |
  | `p` | `float` | chord | place of the largest camber | 0 up to but not including 1. Above 0 when `m` is above 0 |
  | `t` | `float` | chord | full thickness | above 0, at most 1 |
  | `te` | `TrailingEdge` | none | open or closed back edge | `TrailingEdge.OPEN` or `TrailingEdge.CLOSED` |
  | `n` | `int` | none | the number of panels | even, 4 to 100000 |

- **Result:** a tuple of `n + 1` `Point` items (fields `x` and `y`, in chord units). They run from the back edge along the bottom to the front edge and back along the top.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `m`, `p` or `t` is out of range, or `n` is odd or out of range. Give a value inside the limits.
  - `NotFiniteError` (also an `ArithmeticError`): a coordinate is not finite. Change the inputs.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  nodes = aero.naca4_nodes(0.02, 0.4, 0.12, aero.TrailingEdge.CLOSED, 4)
  print(len(nodes))
  print(f"front edge: ({nodes[2].x:.4f}, {nodes[2].y:.4f})")
  ```

  ```text
  5
  front edge: (0.0000, 0.0000)
  ```

- **Method:** it puts the points at cosine spacing and finds each point with the same rule as `naca4_surface`.

### `hess_smith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

- **Call:** `aero.hess_smith(nodes: Matrix, alpha: float) -> Panel`. The `_f32` form is `hess_smith_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `nodes` | `Matrix` | one length unit | the corner points: a sequence of (x, y) pairs, or one flat sequence x0, y0, x1, y1, ... A tuple from `naca4_nodes` works | at least 4 points. They run from the back edge along the bottom to the front edge and back along the top. No two next points are the same |
  | `alpha` | `float` | radian | angle of attack | finite |

- **Result:** a `Panel` named tuple. Its fields are `cl_circulation`, the lift coefficient from the circulation, `cl_pressure`, the lift coefficient from the pressure, `cm_origin`, the moment coefficient about the origin, and `cp`, a tuple with the pressure coefficient of each panel. The number of panels is the number of points minus 1. The air speed is 1.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): there are fewer than 4 points, a coordinate or `alpha` is NaN or infinite, or a panel has zero length. Give valid points.
  - `SingularError` (also an `ArithmeticError`): the equations have no single answer. Check the points for a bad shape.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  nodes = aero.naca4_nodes(0.02, 0.4, 0.12, aero.TrailingEdge.CLOSED, 24)
  r = aero.hess_smith(nodes, math.radians(4))
  print(f"cl_circulation = {r.cl_circulation:.4f}, cl_pressure = {r.cl_pressure:.4f}")
  print(f"cm_origin = {r.cm_origin:.4f}, panels = {len(r.cp)}")
  ```

  ```text
  cl_circulation = 0.7429, cl_pressure = 0.7071
  cm_origin = -0.2273, panels = 24
  ```

- **Method:** it puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `lifting_line`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

- **Call:** `aero.lifting_line(aspect_ratio: float, taper: float, alpha_root: float, washout: float, a0: float, n: int) -> LiftingLine`. The `_f32` form is `lifting_line_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `aspect_ratio` | `float` | none | span squared divided by area | above 0 |
  | `taper` | `float` | none | tip chord divided by root chord | 0 to 10 |
  | `alpha_root` | `float` | radian | angle of attack at the wing root | finite |
  | `washout` | `float` | radian | twist that lowers the tip angle. A positive value lowers the tip | finite |
  | `a0` | `float` | per radian | lift slope of the wing section. A thin airfoil has about 6.28 | above 0 |
  | `n` | `int` | none | the number of points along the half span | 1 to 500 |

- **Result:** a `LiftingLine` named tuple with the fields `cl` (lift coefficient), `cdi` (induced drag coefficient) and `e` (span efficiency). None has a unit.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): an argument is NaN, infinite or out of range. Give a finite value inside the limits.
  - `SingularError` (also an `ArithmeticError`): the equations have no single answer. Change the wing.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite, for example when the lift is zero, so the efficiency has no value. Change the angles.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  w = aero.lifting_line(8, 0.5, math.radians(4), 0.0, 2 * math.pi, 20)
  print(f"CL = {w.cl:.4f}, CDi = {w.cdi:.5f}, e = {w.e:.4f}")
  ```

  ```text
  CL = 0.3466, CDi = 0.00486, e = 0.9831
  ```

- **Method:** it solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `elliptic_wing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

- **Call:** `aero.elliptic_wing(aspect_ratio: float, a0: float, alpha: float) -> WingLift`. The `_f32` form is `elliptic_wing_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `aspect_ratio` | `float` | none | span squared divided by area | above 0 |
  | `a0` | `float` | per radian | lift slope of the wing section | above 0 |
  | `alpha` | `float` | radian | angle of attack | finite |

- **Result:** a `WingLift` named tuple (also used by `vlm`) with the fields `cl` (lift coefficient) and `cdi` (induced drag coefficient). Both have no unit. The span efficiency is exactly 1.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `aspect_ratio` or `a0` is not a finite number above 0, or `alpha` is not finite. Give valid values.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  w = aero.elliptic_wing(8, 2 * math.pi, math.radians(4))
  print(f"CL = {w.cl:.4f}, CDi = {w.cdi:.5f}")
  ```

  ```text
  CL = 0.3509, CDi = 0.00490
  ```

- **Method:** it uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `vlm`

**In plain words:** Tells you the lift and the induced drag of a flat wing that can taper and sweep back. You need it when the wing leans back, so `lifting_line` does not fit.

- **Call:** `aero.vlm(aspect_ratio: float, taper: float, sweep: float, alpha: float, n: int) -> WingLift`. The `_f32` form is `vlm_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `aspect_ratio` | `float` | none | span squared divided by area. The span is 2 | above 0 |
  | `taper` | `float` | none | tip chord divided by root chord | 0 to 10 |
  | `sweep` | `float` | radian | the angle of lean | -1.4 to 1.4 |
  | `alpha` | `float` | radian | angle of attack | finite |
  | `n` | `int` | none | the number of strips along the span | even, 2 to 500 |

- **Result:** a `WingLift` named tuple with the fields `cl` and `cdi`. Both have no unit.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): an argument is NaN, infinite or out of range, or `n` is odd. Give a value inside the limits.
  - `SingularError` (also an `ArithmeticError`): the equations have no single answer. Change the wing.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the inputs.
- **Example:**

  ```python
  import math

  import pyrmathaerobasic as aero

  w = aero.vlm(aspect_ratio=8, taper=0.5, sweep=0.2, alpha=math.radians(4), n=40)
  print(f"CL = {w.cl:.4f}, CDi = {w.cdi:.5f}")
  ```

  ```text
  CL = 0.3311, CDi = 0.00428
  ```

- **Method:** it puts one horseshoe vortex on each strip and solves the linear equations for the strength of each vortex.

### `solve_dense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

- **Call:** `aero.solve_dense(a: Matrix, n: int) -> tuple[float, ...]`. The `_f32` form is `solve_dense_f32`.
- **Inputs:**

  | Name | Type | Unit | Meaning | Limits |
  | --- | --- | --- | --- | --- |
  | `a` | `Matrix` | none | the equations. Each of the `n` rows holds the `n` coefficients and then the right-hand side. Give a list of rows or one flat sequence | `n * (n + 1)` finite numbers |
  | `n` | `int` | none | the number of unknowns | 1 or more |

- **Result:** a tuple of `n` `float` values: the unknowns. The function does not change `a`.
- **Errors:**
  - `InvalidInputError` (also a `ValueError`): `n` is 0, the length of `a` is not `n * (n + 1)`, or a number is NaN or infinite. Correct the size or the numbers.
  - `SingularError` (also an `ArithmeticError`): the equations have no single answer. Remove an equation that repeats another one.
  - `NotFiniteError` (also an `ArithmeticError`): a result is not finite. Change the numbers.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  # 2x + y = 5 and x + 3y = 10
  print(aero.solve_dense([[2, 1, 5], [1, 3, 10]], 2))
  ```

  ```text
  (1.0, 3.0)
  ```

- **Method:** it uses Gaussian elimination with row swaps.

### `vlm_general`

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

```python
import pyrmathaerobasic as aero

result = aero.vlm_general(6, 1, 0, 0.1, 6, 1, {})
print(" ".join(f"{value:.6f}" for value in result))
```

```text
0.457438 0.009638 -0.113788
```

Computes lift, induced drag and pitching moment for a swept wing.

**Inputs and units:** Aspect ratio is positive; taper is in [0, 10]. Sweep and incidence are radians, with |sweep| at most 1.4. Strips are even in 2..100, rows are in 1..8, and their product is at most 200. The final options dictionary can set spacing (0 equal, 1 cosine), dihedral (radians, magnitude at most 1.2), camber_slope (empty or one slope per panel, in [-1, 1]) and moment_ref ([x, z] in wing length units, span 2).

**Result:** a `WingMoment` named tuple with dimensionless `cl`, `cdi` and `moment`. The moment is pitching for VLM and rolling for lifting line.

**Errors:** invalid or nonfinite inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`. Linear solves can raise `SingularError`; the nonlinear solver can raise `NotConvergedError`.

Use the `_f32` suffix for single precision. Both backends allocate their own work buffers.

### `lifting_line_general`

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

```python
import pyrmathaerobasic as aero

result = aero.lifting_line_general(8, 0.4, [0.1], 6)
print(" ".join(f"{value:.6f}" for value in result))
```

```text
0.530973 0.011218 -0.000000
```

Computes full-span lift, induced drag and rolling moment from station angles.

**Inputs and units:** Aspect ratio and section slope a0 (per radian) are positive; taper is in [0, 10]. The alpha sequence holds 1..500 finite angles in radians, ordered from negative to positive span.

**Result:** a `WingMoment` named tuple with dimensionless `cl`, `cdi` and `moment`. The moment is pitching for VLM and rolling for lifting line.

**Errors:** invalid or nonfinite inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`. Linear solves can raise `SingularError`; the nonlinear solver can raise `NotConvergedError`.

Use the `_f32` suffix for single precision. Both backends allocate their own work buffers.

### `lifting_line_nonlinear`

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

```python
import pyrmathaerobasic as aero

result = aero.lifting_line_nonlinear(
    8, 0.4, [0.1], lambda station, angle: 6 * angle, 0.1, 1e-12, 1000
)
print(" ".join(f"{value:.6f}" for value in result))
```

```text
0.530973 0.011218 -0.000000
```

Computes full-span lift using a caller section curve.

**Inputs and units:** Geometry and alpha have the same units and limits as lifting_line_general. The callback takes a zero-based station and effective angle in radians and returns dimensionless section lift. Damping is in (0, 1], tolerance is positive, and max_steps is a positive residual-evaluation count. Callback exceptions are retained until the solver returns, then rethrown.

**Result:** a `WingMoment` named tuple with dimensionless `cl`, `cdi` and `moment`. The moment is pitching for VLM and rolling for lifting line.

**Errors:** invalid or nonfinite inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`. Linear solves can raise `SingularError`; the nonlinear solver can raise `NotConvergedError`.

Use the `_f32` suffix for single precision. Both backends allocate their own work buffers.

### `naca5_reflex_constants`

**In plain words:** Gives the reflexed or 6-series mean-line result.

- **Call:** `aero.naca5_reflex_constants(221)` first. Add `_f32` to the name for single precision.
- **Inputs:** Inputs, units and errors follow the [Python API page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md).
- **Result:** The result is a named tuple: `Naca5ReflexConstants(m=0.13, k1=51.99, k2k1=0.0007638537713571533)`.

- **Errors:** Invalid inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The Rust NACA section equations.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca5_reflex_constants(221))
  ```

  ```text
  Naca5ReflexConstants(m=0.13, k1=51.99, k2k1=0.0007638537713571533)
  ```

### `naca5_reflex_camber`

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

- **Call:** `aero.naca5_reflex_camber(221, 0.3, 0.5)` first. Add `_f32` to the name for single precision.
- **Inputs:** Inputs, units and errors follow the [Python API page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md).
- **Result:** The result is a named tuple: `Camber(yc=0.007674516718223003, slope=-0.02067716174413784)`.

- **Errors:** Invalid inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The Rust NACA section equations.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca5_reflex_camber(221, 0.3, 0.5))
  ```

  ```text
  Camber(yc=0.007674516718223003, slope=-0.02067716174413784)
  ```

### `naca5_reflex_surface`

**In plain words:** Gives the reflexed or 6-series mean-line result.

- **Call:** `aero.naca5_reflex_surface(221, 0.3, 0.12, 0.5, 0)` first. Add `_f32` to the name for single precision.
- **Inputs:** Inputs, units and errors follow the [Python API page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md).
- **Result:** The result is a named tuple: `Surface(xu=0.5010944202214361, yu=0.06060345517596021, xl=0.49890557977856387, yl=-0.04525442173951421)`.

- **Errors:** Invalid inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The Rust NACA section equations.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca5_reflex_surface(221, 0.3, 0.12, 0.5, 0))
  ```

  ```text
  Surface(xu=0.5010944202214361, yu=0.06060345517596021, xl=0.49890557977856387, yl=-0.04525442173951421)
  ```

### `naca6_mean_line`

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

- **Call:** `aero.naca6_mean_line(0.5, 0.3, 0.5)` first. Add `_f32` to the name for single precision.
- **Inputs:** Inputs, units and errors follow the [Python API page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md).
- **Result:** The result is a named tuple: `Camber(yc=0.022063560015265164, slope=-0.015915494309189534)`.

- **Errors:** Invalid inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The Rust NACA section equations.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_mean_line(0.5, 0.3, 0.5))
  ```

  ```text
  Camber(yc=0.022063560015265164, slope=-0.015915494309189534)
  ```

### `naca6_mean_line_g_h`

**In plain words:** Gives the reflexed or 6-series mean-line result.

- **Call:** `aero.naca6_mean_line_g_h(0.5)` first. Add `_f32` to the name for single precision.
- **Inputs:** Inputs, units and errors follow the [Python API page](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md).
- **Result:** The result is a named tuple: `Naca6MeanLineGH(g=-0.20171320486001365, h=-0.5)`.

- **Errors:** Invalid inputs raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The Rust NACA section equations.
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_mean_line_g_h(0.5))
  ```

  ```text
  Naca6MeanLineGH(g=-0.20171320486001365, h=-0.5)
  ```

### `naca6_thickness`

**In plain words:** Gives the half thickness and slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

- **Call:** `aero.naca6_thickness(64, 0.12, 0.4)` first. Add `_f32` to the name for single precision.
- **Inputs:** `family` (the whole number 63, 64, 65 or 66), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord).
- **Result:** A named tuple `Naca6Thickness(y, slope)` in chord units.
- **Errors:** Invalid inputs, such as the family 62, raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The conformal map of the Rust function (see docs/methods/naca6.md).
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_thickness(64, 0.12, 0.4))
  ```

  ```text
  Naca6Thickness(y=0.05981709819519492, slope=-0.016580628245844522)
  ```

### `naca6_thickness_max`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family.

- **Call:** `aero.naca6_thickness_max(64)` first. Add `_f32` to the name for single precision.
- **Inputs:** `family` (63, 64, 65 or 66).
- **Result:** One number: the chord place of the largest thickness at `t` = 0.12.
- **Errors:** Invalid inputs, such as the family 62, raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The conformal map of the Rust function (see docs/methods/naca6.md).
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_thickness_max(64))
  ```

  ```text
  0.3769972956901573
  ```

### `naca6_leading_edge_radius`

**In plain words:** Gives the leading edge radius (chord units) of a 6-series section of thickness `t` (0.06 to 0.21).

- **Call:** `aero.naca6_leading_edge_radius(63, 0.09)` first. Add `_f32` to the name for single precision.
- **Inputs:** `family` (63, 64, 65 or 66), `t` (0.06 to 0.21).
- **Result:** One number: the radius in chord units.
- **Errors:** Invalid inputs, such as the family 62, raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The conformal map of the Rust function (see docs/methods/naca6.md).
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_leading_edge_radius(63, 0.09))
  ```

  ```text
  0.00599461595306455
  ```

### `naca6_surface`

**In plain words:** Gives upper and lower surface points `[xu, yu, xl, yl]` of a 6-series section with the mean line of `naca6_mean_line`.

- **Call:** `aero.naca6_surface(64, 0.12, 1.0, 0.4, 0.3)` first. Add `_f32` to the name for single precision.
- **Inputs:** `family`, `t` (0.06 to 0.21), `a` (0 to 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1).
- **Result:** A named tuple `Surface(xu, yu, xl, yl)` in chord units.
- **Errors:** Invalid inputs, such as the family 62, raise `InvalidInputError`; nonfinite results raise `NotFiniteError`.
- **Method:** The conformal map of the Rust function (see docs/methods/naca6.md).
- **Example:**

  ```python
  import pyrmathaerobasic as aero

  print(aero.naca6_surface(64, 0.12, 1.0, 0.4, 0.3))
  ```

  ```text
  Surface(xu=0.29842444768529086, yu=0.07786240209355098, xl=0.3015755523147091, yl=-0.03897357280138421)
  ```

The sections below describe the functions that this package has and that the sections above do not cover. The words after "In plain words" are the same as in [docs/pages/functions.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

**Example for the boundary layer group:**

```python
import pyrmathaerobasic as aero

print(f"{aero.kp_theta_ratio(0.0):.5f}")
```

```text
0.11746
```

**Example for the atmosphere group:**

```python
import pyrmathaerobasic as aero

t, p, rho, a = aero.standard_atmosphere(0.0)
print(f"{t:.2f} {p:.0f} {rho:.3f} {a:.2f}")
print(f"{aero.prandtl_glauert(-0.6, 0.6):.2f}")
```

```text
288.15 101325 1.225 340.29
-0.75
```

### `kp_delta_star_ratio`

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `aero.kp_delta_star_ratio(lam: float) -> float`

**Inputs:** `lam`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**Errors:** `lam` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_theta_ratio`

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `aero.kp_theta_ratio(lam: float) -> float`

**Inputs:** `lam`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lam` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `kp_wall_shear_parameter`

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `aero.kp_wall_shear_parameter(lam: float) -> float`

**Inputs:** `lam`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lam` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `ludwieg_tillmann_cf`

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `aero.ludwieg_tillmann_cf(h: float, re_theta: float) -> float`

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**Errors:** an input is out of range or not finite. The field names the bad input.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_lambda`

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `aero.thwaites_lambda(theta: float, nu: float, dudx: float) -> float`

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**Errors:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `thwaites_theta`

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `aero.thwaites_theta(x: Matrix, u: Matrix, nu: float) -> float`

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**Errors:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `standard_atmosphere`

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `aero.standard_atmosphere(h: float) -> Atmosphere`

**Inputs:** - `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** `h` is not a finite number or is outside -5000 to 84852.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

### `geopotential_altitude`

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `aero.geopotential_altitude(z: float, r0: float) -> float`

**Inputs:** - `z`: geometric altitude in metres, above `-r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `geometric_altitude`

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `aero.geometric_altitude(h: float, r0: float) -> float`

**Inputs:** - `h`: geopotential altitude in metres, below `r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `pressure_altitude`

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `aero.pressure_altitude(p: float) -> float`

**Inputs:** - `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `p` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer pressure law.

### `density_altitude`

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `aero.density_altitude(rho: float) -> float`

**Inputs:** - `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `rho` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer density law.

### `prandtl_glauert`

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `aero.prandtl_glauert(value: float, mach: float) -> float`

**Inputs:** - `value`: a pressure coefficient or a lift slope, no unit. - `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Errors:** `value` is not finite, or `mach` is not in 0 to below 1.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the Prandtl-Glauert rule.

Not in this language: `impact_pressure_gamma`, `impact_pressure`, `mach_from_impact_pressure_gamma`, `mach_from_impact_pressure`, `cas_from_mach`, `mach_from_cas`, `tas_from_mach`, `mach_from_tas`, `cas_from_tas`, `tas_from_cas`, `eas_from_mach`, `eas_from_tas`, `tas_from_eas`, `eas_from_cas`, `dynamic_pressure_gamma`, `dynamic_pressure`, `dynamic_pressure_from_tas`, `compressibility_ratio`, `total_temperature`, `static_temperature`, `knots_to_ms`, `feet_to_m`, `impact_pressure_at_altitude`, `cas_from_mach_at_altitude`, `mach_from_cas_at_altitude`, `tas_from_mach_at_altitude`, `tas_from_cas_at_altitude`, `cas_from_tas_at_altitude`, `eas_from_cas_at_altitude`, `dynamic_pressure_at_altitude`, `sutherland_viscosity`, `kinematic_viscosity`, `reynolds_number`, `reynolds_per_length`.


### Numbers with a standard deviation

The plain calls above do not change. Each scalar function also accepts an object with numeric
`nominal` and `std_dev` (and, for correlations, a method `covariance(other)`) in place of a plain
number, in the same argument order:

```text
import pyrmathaerobasic as aero

plain = aero.naca4_thickness(0.12, 0.3, aero.TrailingEdge.CLOSED)  # plain call
tracked = aero.naca4_thickness(t, 0.3, aero.TrailingEdge.CLOSED)  # t has nominal 0.12 and a std_dev
```

The nominal bits equal the plain call. The variance is the sum over i and j of
g[i] g[j] u[i] u[j] r[i][j] (identity correlation by default); deviations use the input units, and a
temperature deviation is a difference. Near a limit the call warns with `NearLimitWarning`
(reported deviation u + s). Outputs made unreliable by a jump are unavailable with a reason; if none
is available the call raises the binding error. Plain calls do not change.

## Errors

A function returns a `float`, a tuple or a named tuple, or it raises an exception.
All calculation errors are subclasses of `AeroBasicError`.

| Class | Also a | Cause |
| --- | --- | --- |
| `InvalidInputError` | `ValueError` | An argument is NaN, infinite, out of range or of a wrong length. |
| `NotFiniteError` | `ArithmeticError` | The arguments are valid, but a result is not finite. |
| `NotConvergedError` | `ArithmeticError` | A search did not end in its number of steps. |
| `SingularError` | `ArithmeticError` | A linear system has no single answer. |

Each exception has these attributes:

- `kind`: an `ErrorKind` value, for example `ErrorKind.INVALID_INPUT`.
- `name`: the name of the argument that is wrong. It is an empty string when no argument is the cause.
- `position`: the place of that argument in the call, counted from 0. It is `None` when no argument is the cause.
- `reason`: the cause in words.
- `steps`: the number of steps of a search that did not end. Otherwise it is `None`.

```python
import pyrmathaerobasic as aero

try:
    aero.vlm(8, 0.5, 0.2, 0.07, 3)
except aero.InvalidInputError as error:
    print(f"{error.kind.name}: argument {error.name} (number {error.position}): {error.reason}")

try:
    aero.solve_dense([[1, 2, 3], [2, 4, 6]], 2)
except aero.SingularError as error:
    print(f"{error.kind.name}: {error.reason}")
except ValueError:
    print("not reached: this error is not a ValueError")
```

```text
INVALID_INPUT: argument n (number 4): must be even and in 2..=500
SINGULAR: the linear system is singular
```

`NullPointerError`, `PanicError` and `UnknownError` are also subclasses of `AeroBasicError`. They report an internal fault, and a normal program does not see them.

## Number types

The Python name chooses a form from its real arguments. Python `float` arguments use the
existing 64-bit backend, with the same results. Integers and `fractions.Fraction` values
use the ratio form. An exact formula returns a `Fraction`; other formulas return the
usual float or named tuple. For example:

```python
import pyrmathaerobasic as aero
from fractions import Fraction

print(aero.geopotential_altitude(10.0, 100.0))
print(aero.geopotential_altitude(10, 100))
print(aero.geopotential_altitude(Fraction(1, 2), 100))
```

```text
9.090909090909092
100/11
100/201
```

A float beside an integer or fraction selects the plain form. An integer must fit
exactly in a Python float; `2**53 + 1` raises an error on a rounded path. Ratio inputs
and exact results must fit the C interface's signed 64-bit numerator and denominator.
A zero denominator raises an error. Boolean real arguments are refused.

When all real arguments are `numpy.float32`, the same name selects the existing
32-bit backend. The package does not import NumPy; this form uses it only after the
caller has imported it. The explicit `_f32` names remain available. Finite arguments
above the range of 32-bit floats raise an error.

```python
import numpy as np
import pyrmathaerobasic as aero

print(round(aero.naca4_thickness(np.float32(0.12), np.float32(0.3), 0), 6))
```

```text
0.060017
```

Bindings that need converted lists, callbacks or structures retain their existing
float forms. The [number-form exclusions](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-number-form-exclusions.md)
name each unavailable form and its reason, including Rust interfaces without a present
Python binding. Angles are in radians; airfoil lengths are in chord units. Use
`TrailingEdge.OPEN` or `TrailingEdge.CLOSED` for trailing edges.

## Accuracy

The tests send 1,448 test cases for each number type through the package. They compare every bit of the answers with the Rust core, and the bits are the same.
The core is compared with reference values that come from the `mpmath` package with 60 digits.
The error is the difference from the reference value, divided by the rounding step of the number type and by the size of the value.
The largest error is 105.6 for 64-bit numbers (`naca5_camber`) and 170 for 32-bit numbers (`thin_naca4`).
The [validation report](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/validation-report.json) gives the largest error of each function.
The values agree with the mathematical models. They are not a comparison with measured airfoil data.


## Numbers with an uncertainty

This section is optional. The plain calls above do not change. To get a standard deviation of the answer, pass objects that have `nominal` and `std_dev` attributes in place of plain numbers, in the same argument order. A call near a limit warns with `near_limit` and an unavailable output is reported with its reason. See the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).

## Release notes

Newest first. The [full changelog](https://github.com/ricemath/ricemath-aero-basic/blob/main/CHANGELOG.md) lists all changes.

### 0.1.1 (2026-12-13, PyPI)

- First release of `pyrmathaerobasic` on PyPI.
- 18 functions, each with an `_f32` form, and the result classes and exceptions of this page.
- The package has a native module and a fallback layer. It works with Python 3.11 and later, with one wheel for each platform.

### 0.1.0 (2026-12-07, Rust crate only)

- The first release of the Rust core. It has all 18 functions of this page. Python had no package yet.

## Help

If something is wrong or unclear, open a ticket on the [issues page](https://github.com/ricemath/ricemath-aero-basic/issues).
The [Python document](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md) has the technical details. The Rust crate [ricemath-aero-basic](https://crates.io/crates/ricemath-aero-basic) holds the core.

The batch functions and `batch_kernel` are available only in the Rust library.
Not in this language: naca4_thickness_batch, naca4_camber_batch, elliptic_wing_batch, batch_kernel

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

