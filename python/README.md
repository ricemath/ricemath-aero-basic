# pyrmathaerobasic

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#go) | [Python](https://github. <<cut 1716 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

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

Use this line in your program:

```python
import pyrmathaerobasic as aero
```

See the [install guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-install.md) if the install fails. The [Python document](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md) has the technica <<cut 25 chars by kit>>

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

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
  - `InvalidInputError` (also a `ValueError`): an argument is NaN, infinite or out of r
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 26193 bytes)
