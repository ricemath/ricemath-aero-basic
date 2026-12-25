# ricemath-aero-basic for Go

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model glider, a drone wing or a wind turbine blade needs to know the outline of the wing and how much lift it gives. This library gives you the outline and the lift from a few numbers. For example, you give the thickness and the curve of a standard wing shape, and the library gives you the points of its top and bottom surface. Then you give the angle of the wing to the air, and the library tells you the lift. All the functions run without a network and without extra packages.

The Go package `aerobasic` is for people who write Go. You do not need to know Rust. It uses the Go standard library only. It has no other package to install with it.

The methods assume smooth, steady, incompressible air with no friction: no boundary layer and no stall.

## Install

```sh
go get ricemath.com/aero-basic
```

- The package needs Go 1.24 or newer.
- It works on every platform that Go supports. It has no C code.
- Lengths are fractions of the chord, and angles are in radians.

Use this line in your program:

```go
import aerobasic "ricemath.com/aero-basic"
```

## Quick start

This program prints one point on the top surface and one on the bottom surface of a NACA 2412 airfoil. The airfoil has 2% camber at 40% of the chord and 12% thickness. Look at x = 0.5 of the chord.

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca4Surface(0.02, 0.4, 0.12, 0.5, aerobasic.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
}
```

It prints:

```text
0.500588 0.072381 0.499412 -0.033493
```

This short program shows how to catch an error. A thickness of 1.5 is too large, so the function returns an error. Use `errors.Is` to test the kind of error. Use `errors.As` to read the name of the bad input.

```go
package main

import (
	"errors"
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	_, err := aerobasic.Naca4Thickness(1.5, 0.3, aerobasic.TrailingEdgeOpen)
	fmt.Println(errors.Is(err, aerobasic.ErrInvalidInput))
	var bad *aerobasic.InvalidInputError
	if errors.As(err, &bad) {
		fmt.Println(bad.Name)
	}
	fmt.Println(err)
}
```

It prints:

```text
true
t
invalid input t: must be at most 1
```

## Functions

Every function takes `float64` or `float32` (the type `T`). All the numbers of one call have the same type. Every function returns an error as its last result.

| Function | What it does |
| --- | --- |
| [`Naca4Thickness`](#naca4thickness) | Tells you how thick a NACA 4-digit airfoil is at one place along the chord. |
| [`Naca4Camber`](#naca4camber) | Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. |
| [`Naca4Surface`](#naca4surface) | Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. |
| [`Naca4ThicknessMax`](#naca4thicknessmax) | Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. |
| [`Naca5Constants`](#naca5constants) | Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. |
| [`Naca5Camber`](#naca5camber) | Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. |
| [`Naca5Surface`](#naca5surface) | Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. |
| [`ThinNaca4`](#thinnaca4) | Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. |
| [`ThinNaca4Fourier`](#thinnaca4fourier) | Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. |
| [`JoukowskiPoint`](#joukowskipoint) | Gives you one point on the outline of a Joukowski airfoil. |
| [`JoukowskiLift`](#joukowskilift) | Tells you the exact lift of a Joukowski airfoil at one angle of attack. |
| [`JoukowskiCp`](#joukowskicp) | Tells you the exact pressure on the surface of a Joukowski airfoil at one point. |
| [`Naca4Nodes`](#naca4nodes) | Makes the list of corner points of a NACA 4-digit airfoil for a panel method. |
| [`HessSmith`](#hesssmith) | Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. |
| [`LiftingLine`](#liftingline) | Tells you the lift and the induced drag of a straight wing with a taper and a twist. |
| [`EllipticWing`](#ellipticwing) | Tells you the lift and the induced drag of a wing that has an elliptic lift spread. |
| [`SolveDense`](#solvedense) | Solves a set of linear equations. |

Not in this language: vlm, naca4_thickness_batch, naca4_camber_batch, elliptic_wing_batch, batch_kernel

The type `TrailingEdge` has two values: `aerobasic.TrailingEdgeOpen` and `aerobasic.TrailingEdgeClosed`.

### `Naca4Thickness`

**In plain words:** Tells you how thick a NACA 4-digit airfoil is at one place along the chord. You need it when you draw only the thickness of a wing section. The answer is half of the full thickness at that place.

**Call:** `func Naca4Thickness[T Float](t, x T, te TrailingEdge) (T, error)`. The Go name of `naca4_thickness` is `Naca4Thickness`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `t` | `T` | none | Full thickness, fraction of the chord | Above 0, at most 1 |
| `x` | `T` | none | Place along the chord | 0 to 1 |
| `te` | `TrailingEdge` | none | `aero.TrailingEdgeOpen` keeps a small thickness at the back edge. `aero.TrailingEdgeClosed` makes it sharp. | One of the two values |

**Result:** The half thickness, as a fraction of the chord (`T`).

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `t` or `x` is not finite or is out of range. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	y, _ := aerobasic.Naca4Thickness(0.12, 0.3, aerobasic.TrailingEdgeOpen)
	fmt.Printf("%.6f\n", y)
}
```

It prints:

```text
0.060017
```

**Method:** It uses the polynomial that defines the NACA thickness.

### `Naca4Camber`

**In plain words:** Tells you the height and the slope of the curved centre line of a NACA 4-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `func Naca4Camber[T Float](m, p, x T) ([2]T, error)`. The Go name of `naca4_camber` is `Naca4Camber`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | `T` | none | Largest camber, fraction of the chord | 0 to 0.5 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0 up to but not including 1; above 0 when `m` is above 0 |
| `x` | `T` | none | Place along the chord | 0 to 1 |

**Result:** An array of two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p` or `x` is out of range or not finite, or `p` is 0 while `m` is above 0. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca4Camber(0.02, 0.4, 0.2)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.015000 0.050000
```

**Method:** It uses two parabolas that join at the place of the largest camber.

### `Naca4Surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre line.

**Call:** `func Naca4Surface[T Float](m, p, t, x T, te TrailingEdge) ([4]T, error)`. The Go name of `naca4_surface` is `Naca4Surface`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | `T` | none | Largest camber, fraction of the chord | 0 to 0.5 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0 up to but not including 1; above 0 when `m` is above 0 |
| `t` | `T` | none | Full thickness, fraction of the chord | Above 0, at most 1 |
| `x` | `T` | none | Place on the mean line | 0 to 1 |
| `te` | `TrailingEdge` | none | `aero.TrailingEdgeOpen` keeps a small thickness at the back edge. `aero.TrailingEdgeClosed` makes it sharp. | One of the two values |

**Result:** An array of four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p`, `t` or `x` is out of range or not finite. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca4Surface(0.02, 0.4, 0.12, 0.5, aerobasic.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
}
```

It prints:

```text
0.500588 0.072381 0.499412 -0.033493
```

**Method:** It adds the half thickness to the mean line along the normal of the mean line.

### `Naca4ThicknessMax`

**In plain words:** Tells you where a NACA 4-digit airfoil is thickest and how thick it is there. You need it to check or to label a section.

**Call:** `func Naca4ThicknessMax[T Float](t T, te TrailingEdge) ([2]T, error)`. The Go name of `naca4_thickness_max` is `Naca4ThicknessMax`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `t` | `T` | none | Full thickness, fraction of the chord | Above 0, at most 1 |
| `te` | `TrailingEdge` | none | `aero.TrailingEdgeOpen` keeps a small thickness at the back edge. `aero.TrailingEdgeClosed` makes it sharp. | One of the two values |

**Result:** An array of two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness there.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `t` is out of range or not finite. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca4ThicknessMax(0.12, aerobasic.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.299828 0.060017
```

**Method:** It finds the place where the slope of the thickness is zero, with a bisection search.

### `Naca5Constants`

**In plain words:** Gives you the two numbers that set the curve of a standard NACA 5-digit airfoil. You need them when you want to build the curve yourself.

**Call:** `func Naca5Constants[T Float](designCl, p T) ([2]T, error)`. The Go name of `naca5_constants` is `Naca5Constants`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designCl` | `T` | none | Design lift coefficient | Above 0, at most 2 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0.05 to 0.4 |

**Result:** An array of two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `designCl` or `p` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca5Constants(0.3, 0.15)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.202682 15.919652
```

**Method:** It solves the join condition with a bisection search and finds the scale from an integral in closed form.

### `Naca5Camber`

**In plain words:** Tells you the height and the slope of the centre line of a standard NACA 5-digit airfoil at one place along the chord. You need it when you want the curve without the thickness.

**Call:** `func Naca5Camber[T Float](designCl, p, x T) ([2]T, error)`. The Go name of `naca5_camber` is `Naca5Camber`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designCl` | `T` | none | Design lift coefficient | Above 0, at most 2 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0.05 to 0.4 |
| `x` | `T` | none | Place along the chord | 0 to 1 |

**Result:** An array of two numbers: the height of the mean line and its slope. The slope has no unit.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `designCl`, `p` or `x` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca5Camber(0.3, 0.15, 0.2)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.017673 -0.022034
```

**Method:** It uses the two cubic parts of the standard mean line.

### `Naca5Surface`

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a standard NACA 5-digit airfoil. You need it when you draw the outline of such a wing section.

**Call:** `func Naca5Surface[T Float](designCl, p, t, x T, te TrailingEdge) ([4]T, error)`. The Go name of `naca5_surface` is `Naca5Surface`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `designCl` | `T` | none | Design lift coefficient | Above 0, at most 2 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0.05 to 0.4 |
| `t` | `T` | none | Full thickness, fraction of the chord | Above 0, at most 1 |
| `x` | `T` | none | Place on the mean line | 0 to 1 |
| `te` | `TrailingEdge` | none | `aero.TrailingEdgeOpen` keeps a small thickness at the back edge. `aero.TrailingEdgeClosed` makes it sharp. | One of the two values |

**Result:** An array of four numbers in chord units: top x, top y, bottom x and bottom y.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `designCl`, `p`, `t` or `x` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca5Surface(0.3, 0.15, 0.12, 0.5, aerobasic.TrailingEdgeOpen)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
}
```

It prints:

```text
0.501169 0.063973 0.498831 -0.041882
```

**Method:** It adds the NACA 4-digit half thickness to the 5-digit mean line along the normal of the mean line.

### `ThinNaca4`

**In plain words:** Gives you a fast estimate of the lift and the moment of a thin NACA 4-digit airfoil. You need it for a first design check, before you use a slower method.

**Call:** `func ThinNaca4[T Float](m, p, alpha T) ([4]T, error)`. The Go name of `thin_naca4` is `ThinNaca4`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | `T` | none | Largest camber, fraction of the chord | 0 to 0.5 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0 up to but not including 1; above 0 when `m` is above 0 |
| `alpha` | `T` | radian | Angle of attack | Finite |

**Result:** An array of four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p` or `alpha` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.ThinNaca4(0.02, 0.4, 0.05)
	fmt.Printf("%.6f %.6f %.6f %.6f\n", r[0], r[1], r[2], r[3])
}
```

It prints:

```text
-0.036255 0.541954 -0.188608 -0.053120
```

**Method:** It uses closed-form integrals of the slope of the mean line from thin airfoil theory.

### `ThinNaca4Fourier`

**In plain words:** Gives you one Fourier coefficient of the slope of the centre line of a NACA 4-digit airfoil. A Fourier coefficient is one term in a sum of cosine waves that describes the curve. You need it when you study the curve term by term.

**Call:** `func ThinNaca4Fourier[T Float](m, p T, n uint32) (T, error)`. The Go name of `thin_naca4_fourier` is `ThinNaca4Fourier`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | `T` | none | Largest camber, fraction of the chord | 0 to 0.5 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0 up to but not including 1; above 0 when `m` is above 0 |
| `n` | `uint32` | none | The number of the term | 1 to 100000 |

**Result:** The coefficient (`T`), with no unit. It is 0 for a flat plate.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m` or `p` is out of range, or `n` is 0 or above 100000. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	c, _ := aerobasic.ThinNaca4Fourier(0.02, 0.4, 1)
	fmt.Printf("%.6f\n", c)
}
```

It prints:

```text
0.081495
```

**Method:** It uses the closed form of the integral of the slope times the cosine of `n` times the angle.

### `JoukowskiPoint`

**In plain words:** Gives you one point on the outline of a Joukowski airfoil. This is an airfoil shape from a simple map, and the flow around it is known exactly. You need it to draw the outline.

**Call:** `func JoukowskiPoint[T Float](mux, muy, theta T) ([2]T, error)`. The Go name of `joukowski_point` is `JoukowskiPoint`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | `T` | none | Sideways offset of the circle (sets the thickness) | 0 to 0.5 |
| `muy` | `T` | none | Up offset of the circle (sets the camber) | 0 to 0.5 |
| `theta` | `T` | radian | Angle round the circle | Finite |

**Result:** An array of two numbers, x and y. The back edge is at x = 2, so the chord is not 1.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `mux`, `muy` or `theta` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.JoukowskiPoint(0.1, 0.05, 1.0)
	fmt.Printf("%.6f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.907860 0.161858
```

**Method:** It maps a point of a circle with the Joukowski map `z = zeta + 1/zeta`.

### `JoukowskiLift`

**In plain words:** Tells you the exact lift of a Joukowski airfoil at one angle of attack. You need it as a known true answer, for example to test a panel method.

**Call:** `func JoukowskiLift[T Float](mux, muy, alpha T) ([3]T, error)`. The Go name of `joukowski_lift` is `JoukowskiLift`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | `T` | none | Sideways offset of the circle (sets the thickness) | 0 to 0.5 |
| `muy` | `T` | none | Up offset of the circle (sets the camber) | 0 to 0.5 |
| `alpha` | `T` | radian | Angle of attack | Finite |

**Result:** An array of three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `mux`, `muy` or `alpha` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotConvergedError` (matches `aero.ErrNotConverged`) when the search for the front edge does not end. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.JoukowskiLift(0.1, 0.05, 0.05)
	fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
}
```

It prints:

```text
0.653739 4.033401 1.318396
```

**Method:** It uses the Kutta-Joukowski law with the circulation of the circle flow.

### `JoukowskiCp`

**In plain words:** Tells you the exact pressure on the surface of a Joukowski airfoil at one point. You need it to compare with a panel method or to plot the pressure.

**Call:** `func JoukowskiCp[T Float](mux, muy, alpha, theta T) (T, error)`. The Go name of `joukowski_cp` is `JoukowskiCp`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mux` | `T` | none | Sideways offset of the circle (sets the thickness) | 0 to 0.5 |
| `muy` | `T` | none | Up offset of the circle (sets the camber) | 0 to 0.5 |
| `alpha` | `T` | radian | Angle of attack | Finite |
| `theta` | `T` | radian | Angle round the circle. Do not use the back edge angle: the formula has no value there. | Finite |

**Result:** The pressure coefficient (`T`), with no unit. The air speed is 1.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `mux`, `muy`, `alpha` or `theta` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. This happens at the back edge. Fix: use another `theta`. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	c, _ := aerobasic.JoukowskiCp(0.1, 0.05, 0.05, 1.0)
	fmt.Printf("%.6f\n", c)
}
```

It prints:

```text
-0.231269
```

**Method:** It computes `1 - (q / d)^2` from the speed `q` on the circle and the stretch `d` of the map.

### `Naca4Nodes`

**In plain words:** Makes the list of corner points of a NACA 4-digit airfoil for a panel method. You need it before you call `hess_smith`. The points are close together near the front and the back edge, where the shape changes fast.

**Call:** `func Naca4Nodes[T Float](m, p, t T, te TrailingEdge, out [][2]T) error`. The Go name of `naca4_nodes` is `Naca4Nodes`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `m` | `T` | none | Largest camber, fraction of the chord | 0 to 0.5 |
| `p` | `T` | none | Place of the largest camber, fraction of the chord | 0 up to but not including 1; above 0 when `m` is above 0 |
| `t` | `T` | none | Full thickness, fraction of the chord | Above 0, at most 1 |
| `te` | `TrailingEdge` | none | `aero.TrailingEdgeOpen` keeps a small thickness at the back edge. `aero.TrailingEdgeClosed` makes it sharp. | One of the two values |
| `out` | `[][2]T` | none | Your list of points to fill. The number of panels is its length minus 1. | Panels even, from 4 to 100000 |

**Result:** Nothing, only an error value. The function fills `out` with x and y pairs. They run from the back edge along the bottom to the front edge and back along the top.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p` or `t` is out of range, or `out` has a wrong length. Nothing is written in that case. Fix: use an `out` of 5 to 100001 entries with an even number of panels. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	out := make([][2]float64, 9)
	_ = aerobasic.Naca4Nodes(0.0, 0.0, 0.12, aerobasic.TrailingEdgeClosed, out)
	fmt.Printf("%.6f %.6f\n%.6f %.6f\n", out[0][0], out[0][1], out[4][0], out[4][1])
}
```

It prints:

```text
1.000000 0.000000
0.000000 0.000000
```

**Method:** It puts the points at cosine spacing and finds each point with the same rule as `Naca4Surface`.

### `HessSmith`

**In plain words:** Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner points. You need it when the airfoil is not a simple standard shape.

**Call:** `func HessSmith[T Float](nodes [][2]T, alpha T, work, cp []T) ([3]T, error)`. The Go name of `hess_smith` is `HessSmith`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `nodes` | `[][2]T` | one length unit | Corner points as x and y pairs. They run from the back edge along the bottom to the front edge and back along the top. No two next points are the same. | At least 4 points |
| `alpha` | `T` | radian | Angle of attack | Finite |
| `work` | `[]T` | none | Work buffer | At least (n + 1) * (n + 2) entries, with n panels = points - 1 |
| `cp` | `[]T` | none | Your list for the pressure coefficients | Exactly n entries |

**Result:** An array of three numbers with no unit: the lift coefficient from the circulation, the lift coefficient from the pressure and the moment coefficient about the origin. The function also fills `cp` with the pressure on each panel. The air speed is 1.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when there are fewer than 4 points, a coordinate or `alpha` is not finite, a panel has zero length, or `work` or `cp` has a wrong size. Fix: check the points and the sizes. Returns `*aero.SingularError` (matches `aero.ErrSingular`) when the equations have no single answer. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	out := make([][2]float64, 41)
	_ = aerobasic.Naca4Nodes(0.02, 0.4, 0.12, aerobasic.TrailingEdgeClosed, out)
	work := make([]float64, 41*42)
	cp := make([]float64, 40)
	r, _ := aerobasic.HessSmith(out, 0.05, work, cp)
	fmt.Printf("%.4f %.4f %.4f\n", r[0], r[1], r[2])
}
```

It prints:

```text
0.6065 0.5849 -0.1999
```

**Method:** It puts a source and a vortex on each panel and solves the linear equations for the flow, with the Hess-Smith method.

### `LiftingLine`

**In plain words:** Tells you the lift and the induced drag of a straight wing with a taper and a twist. You need it to size a wing for a given lift.

**Call:** `func LiftingLine[T Float](aspectRatio, taper, alphaRoot, washout, a0 T, n int, work []T) ([3]T, error)`. The Go name of `lifting_line` is `LiftingLine`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspectRatio` | `T` | none | Span squared divided by area | Above 0 |
| `taper` | `T` | none | Tip chord divided by root chord | 0 to 10 |
| `alphaRoot` | `T` | radian | Angle of attack at the wing root | Finite |
| `washout` | `T` | radian | Twist that lowers the tip angle. A positive value lowers the tip. | Finite |
| `a0` | `T` | per radian | Lift slope of the wing section. A thin airfoil has about 6.28. | Above 0 |
| `n` | `int` | none | The number of points along the half span | 1 to 500 |
| `work` | `[]T` | none | Work buffer | At least n * (n + 1) entries |

**Result:** An array of three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when an input is out of range or not finite, or `work` is too short. Fix: use the limits of the table. Returns `*aero.SingularError` (matches `aero.ErrSingular`) when the equations have no single answer. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. This happens when the lift is zero, so the efficiency has no value. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	work := make([]float64, 20*21)
	r, _ := aerobasic.LiftingLine(8.0, 0.5, 0.05, 0.02, 6.2832, 20, work)
	fmt.Printf("%.5f %.6f %.5f\n", r[0], r[1], r[2])
}
```

It prints:

```text
0.20538 0.001722 0.97459
```

**Method:** It solves the linear equations of Prandtl lifting-line theory with a Fourier series.

### `EllipticWing`

**In plain words:** Tells you the lift and the induced drag of a wing that has an elliptic lift spread. This is the best case. You need it as a quick estimate or as a check of `lifting_line`.

**Call:** `func EllipticWing[T Float](aspectRatio, a0, alpha T) ([2]T, error)`. The Go name of `elliptic_wing` is `EllipticWing`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `aspectRatio` | `T` | none | Span squared divided by area | Above 0 |
| `a0` | `T` | per radian | Lift slope of the wing section | Above 0 |
| `alpha` | `T` | radian | Angle of attack | Finite |

**Result:** An array of two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `aspectRatio` or `a0` is not a finite number above 0, or `alpha` is not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.EllipticWing(8.0, 6.2832, 0.05)
	fmt.Printf("%.5f %.6f\n", r[0], r[1])
}
```

It prints:

```text
0.25133 0.002513
```

**Method:** It uses the closed form `CL = a0 alpha / (1 + a0 / (pi AR))` and `CDi = CL^2 / (pi AR)`.

### `SolveDense`

**In plain words:** Solves a set of linear equations. You need it when you have your own equations with `n` unknowns and you want the unknowns.

**Call:** `func SolveDense[T Float](a []T, n int) error`. The Go name of `solve_dense` is `SolveDense`. Give the same type for every `T` number.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `a` | `[]T` | none | The equations as one list. Each of the n rows holds the n coefficients and then the right-hand side. | n * (n + 1) finite numbers |
| `n` | `int` | none | The number of unknowns | 1 or more |

**Result:** Nothing, only an error value. On success, the last number of each row holds the answer for that row. The function overwrites the other numbers, so keep a copy if you need them.

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `n` is 0, the length of `a` is not `n * (n + 1)`, or a number is not finite. Fix: check `n` and the length. Returns `*aero.SingularError` (matches `aero.ErrSingular`) when the equations have no single answer. Returns `*aero.NotFiniteError` (matches `aero.ErrNotFinite`) when a result is not finite. Test the kind with `errors.Is` and read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	a := []float64{2, 1, 5, 1, 3, 10}
	_ = aerobasic.SolveDense(a, 2)
	fmt.Printf("%.4f %.4f\n", a[2], a[5])
}
```

It prints:

```text
1.0000 3.0000
```

**Method:** It uses Gaussian elimination with row swaps.

### `LiftingLineGeneral`

**In plain words:** Give the wing angle at points across its span, including unequal left and right angles. This function gives lift, drag from lift, and the turning effect about the length of the aircraft. A positive turning value means more upward lift on the positive side of the span.

**Call:**

```go
r, err := aero.LiftingLineGeneral(8.0, 0.4, []float64{0.06, 0.1, 0.12}, 6.0, make([]float64, 12))
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, a0 | T | none, none, per radian | aspect ratio, tip/root chord ratio, section slope | ar and a0 > 0; taper in [0,10] |
| alpha | []T | radians | full-span station angles | 1..500 finite values |
| work | []T | none | overwritten scratch space | at least n*(n+1) values; tail preserved |

**Result:** `[3]T` holds [CL, CDi, Cl], with no units. Positive roll means more lift on the positive-y half.

**Errors:** Invalid inputs return `InvalidInputError` with the argument name. Nonfinite arithmetic returns `NotFiniteError`. A zero pivot returns `SingularError`.

**Example:** With imports `fmt` and `aero "ricemath.com/aero-basic"`:

```go
r, err := aero.LiftingLineGeneral(8.0, 0.4, []float64{0.06, 0.1, 0.12}, 6.0, make([]float64, 12))
if err != nil { panic(err) }
fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
```

It prints:

```text
0.466521 0.009426 0.020240
```

**Method:** Full-span Fourier collocation with every integer sine order.

Station j is at theta=pi*(j+1)/(n+1), y/b=-cos(theta)/2. Alpha is relative to section zero lift.

### `LiftingLineNonlinear`

**In plain words:** Supply your own rule for how a wing section makes lift at each angle. This function repeats the wing calculation until the section lift and the wing circulation agree. You can give different rules at different span points.

**Call:**

```go
r, err := aero.LiftingLineNonlinear(8.0, 0.4, []float64{0.06, 0.1, 0.12},
    func(_ int, a float64) float64 { return 6*a/(1+a*a) },
    [2]float64{0.1, 1e-10}, 2000, make([]float64, 6))
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, alpha | T, T, []T | none, none, radians | wing and full-span angles | same as the linear call |
| section | func(int,T) T | none | zero-based station and effective angle to section lift | consistent finite curve |
| iteration, maxSteps | [2]T, uint32 | none | damping, residual tolerance, evaluations | 0<damping<=1; tolerance>0; steps>0 |
| work | []T | none | overwritten scratch space | at least 2*n values; tail preserved |

**Result:** `[3]T` holds [CL, CDi, Cl], with no units. Positive roll means more lift on the positive-y half.

**Errors:** Invalid inputs return `InvalidInputError` with the argument name. Nonfinite arithmetic returns `NotFiniteError`. Failure to converge returns `NotConvergedError` with the evaluation count. The native callback does not cross C.

**Example:** With imports `fmt` and `aero "ricemath.com/aero-basic"`:

```go
r, err := aero.LiftingLineNonlinear(8.0, 0.4, []float64{0.06, 0.1, 0.12},
    func(_ int, a float64) float64 { return 6*a/(1+a*a) },
    [2]float64{0.1, 1e-10}, 2000, make([]float64, 6))
if err != nil { panic(err) }
fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
```

It prints:

```text
0.464112 0.009325 0.019985
```

**Method:** Damped fixed-point iteration from zero, checking the undamped station residual before each update.

### `VlmGeneral`

**In plain words:** Like `vlm`, but with options: strips that are narrower near the tips, several rows along the chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with `VlmOptions::plain()` first; add options after.

**Call:**

```go
r, err := aero.VlmGeneral(6.0, 1.0, 0.0, 0.1, 10, 1, aero.VlmOptions[float64]{}, make([]float64, 110))
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| ar, taper, sweep, alpha | T | none, none, radians, radians | wing geometry and incidence | ar>0; taper in [0,10]; absolute sweep<=1.4; finite alpha |
| strips, rows | int | none | span strips and chord rows | even strips in 2..100; rows in 1..8; product<=200 |
| options | VlmOptions[T] | radians and half-span units | spacing, dihedral, slopes, moment reference | see options below |
| work | []T | none | overwritten scratch space | at least N*(N+1); tail preserved |

**Result:** `[3]T` holds [CL, CDi, CM], with no units. Positive roll means more lift on the positive-y half.

**Errors:** Invalid inputs return `InvalidInputError` with the argument name. Nonfinite arithmetic returns `NotFiniteError`. A zero pivot returns `SingularError`.

**Example:** With imports `fmt` and `aero "ricemath.com/aero-basic"`:

```go
r, err := aero.VlmGeneral(6.0, 1.0, 0.0, 0.1, 10, 1, aero.VlmOptions[float64]{}, make([]float64, 110))
if err != nil { panic(err) }
fmt.Printf("%.6f %.6f %.6f\n", r[0], r[1], r[2])
```

It prints:

```text
0.443139 0.009611 -0.110231
```

**Method:** Three-dimensional horseshoe influences, a dense solve and Trefftz-plane induced drag.

The zero options value gives equal spacing and a flat wing. Set `Spacing: aero.Cosine`, `Dihedral` in [-1.2,1.2], `CamberSlope` to N slopes in [-1,1] in strip-major order, and `MomentRef` to finite [x,z] in half-span units. Slopes may be empty. The default moment reference is the root leading edge.

The sections below describe the functions that this package has and that the sections above do not cover. The words after "In plain words" are the same as in [docs/pages/functions.md](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md).

### `Naca5ReflexCamber`

**In plain words:** Gives the height and slope of the mean line of a reflexed NACA 5-digit airfoil (221, 231, 241 or 251) at one place on the chord.

**Call:** `func Naca5ReflexCamber[T Float](designation int, designCl, x T) ([2]T, error)`

**Inputs:** `designation` (221, 231, 241 or 251), `design_cl` (no unit, above 0, at most 2), `x` (fraction of the chord, 0 to 1).

**Result:** two numbers: the height in chord units and the slope.

**Errors:** an input is out of range or not finite. `naca5_reflex_constants` gives `m`, `k1` and `k2/k1`; `naca5_reflex_surface` gives the upper and lower points.

**Example:** the call has the form above.

**Method:** The method is the one of docs/pages/functions.md.

### `Naca6MeanLine`

**In plain words:** Gives the height and slope of a NACA 6-series mean line for a load that is uniform up to the place `a` on the chord.

**Call:** `func Naca6MeanLine[T Float](a, designCl, x T) ([2]T, error)`

**Inputs:** `a` (0 up to but not 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1, fraction of the chord).

**Result:** two numbers: the height in chord units and the slope. `naca6_mean_line_g_h` gives the constants `g` and `h`. The 6-series thickness forms are not available.

**Errors:** an input is out of range or not finite.

**Example:** the call has the form above.

**Method:** The method is the one of docs/pages/functions.md.

### `KpDeltaStarRatio`

**In plain words:** Gives the displacement thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `func KpDeltaStarRatio[T Float](lambda T) (T, error)`

**Inputs:** `lambda`, the pressure-gradient number, from -12 to 12 (no unit).

**Result:** one number, the ratio of the displacement thickness to the layer thickness (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `KpThetaRatio`

**In plain words:** Gives the momentum thickness of the boundary layer as a fraction of the layer thickness, for the Karman-Pohlhausen profile.

**Call:** `func KpThetaRatio[T Float](lambda T) (T, error)`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `KpWallShearParameter`

**In plain words:** Gives the wall shear of the Karman-Pohlhausen profile as a number without unit.

**Call:** `func KpWallShearParameter[T Float](lambda T) (T, error)`

**Inputs:** `lambda`, from -12 to 12 (no unit).

**Result:** one number (no unit).

**Errors:** `lambda` is outside [-12, 12] or not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `LudwiegTillmannCf`

**In plain words:** Gives the skin-friction coefficient of a turbulent boundary layer from its shape factor and its momentum-thickness Reynolds number.

**Call:** `func LudwiegTillmannCf[T Float](h, reTheta T) (T, error)`

**Inputs:** `h`, the shape factor, from 1.2 to 2.8 (no unit); `re_theta`, the Reynolds number from 250 to 10000 (no unit).

**Result:** one number, the skin-friction coefficient (no unit).

**Errors:** an input is out of range or not finite. The field names the bad input.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `ThwaitesLambda`

**In plain words:** Gives the Thwaites pressure-gradient number from the momentum thickness, the viscosity and the change of the edge speed along the wall.

**Call:** `func ThwaitesLambda[T Float](theta, nu, dudx T) (T, error)`

**Inputs:** `theta` in length (not negative), `nu` in length squared per time (above 0), `dudx` in 1 per time.

**Result:** one number (no unit).

**Errors:** an input is not finite, `theta` is negative or `nu` is not above 0.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `ThwaitesTheta`

**In plain words:** Gives the momentum thickness at the last station of a surface from the edge speed at each station.

**Call:** `func ThwaitesTheta[T Float](x, u []T, nu T) (T, error)`

**Inputs:** `x` in length (first value 0, strictly increasing), `u` in length per time (above 0, same count as `x`, at least 2), `nu` in length squared per time (above 0).

**Result:** one number, the thickness at the last station, in length. This function has no measured form because its input is a list.

**Errors:** the lists differ in length or have fewer than 2 stations, `x` does not start at 0 or does not increase, `u` or `nu` is not above 0, or a value is not finite.

**Example:** see the example of the boundary layer group above.

**Method:** The method is the one of docs/pages/functions.md.

### `StandardAtmosphere`

**In plain words:** Tells you the temperature, pressure, density and speed of sound of standard air at one altitude. You need it to get the air density and the speed of sound for an airfoil example.

**Call:** `func StandardAtmosphere[T Float](h T) (Atmosphere[T], error)`

**Inputs:** - `h`: geopotential altitude in metres, from -5000 to 84852.

**Result:** four numbers: temperature in K, pressure in Pa, density in kg/m^3, speed of sound in m/s.

**Errors:** `h` is not a finite number or is outside -5000 to 84852.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the layer equations of the 1976 standard; the base pressures are computed layer by layer.

### `GeopotentialAltitude`

**In plain words:** Turns a height above the sea into the geopotential altitude that the standard atmosphere uses.

**Call:** `func GeopotentialAltitude[T Float](z, r0 T) (T, error)`

**Inputs:** - `z`: geometric altitude in metres, above `-r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geopotential altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `z` is not above `-r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `GeometricAltitude`

**In plain words:** Turns a geopotential altitude back into the height above the sea.

**Call:** `func GeometricAltitude[T Float](h, r0 T) (T, error)`

**Inputs:** - `h`: geopotential altitude in metres, below `r0`. - `r0`: earth radius in metres, above 0.

**Result:** the geometric altitude in metres.

**Errors:** an input is not finite, `r0` is not above 0, or `h` is not below `r0`.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the closed formula.

### `PressureAltitude`

**In plain words:** Tells you at which altitude the standard air has a given pressure. An altimeter works this way.

**Call:** `func PressureAltitude[T Float](p T) (T, error)`

**Inputs:** - `p`: pressure in Pa, from the pressure at 84852 m to the pressure at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `p` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer pressure law.

### `DensityAltitude`

**In plain words:** Tells you at which altitude the standard air has a given density.

**Call:** `func DensityAltitude[T Float](rho T) (T, error)`

**Inputs:** - `rho`: density in kg/m^3, from the density at 84852 m to the density at -5000 m.

**Result:** the geopotential altitude in metres.

**Errors:** `rho` is not finite or is outside the range.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the inverse of the layer density law.

### `PrandtlGlauert`

**In plain words:** Corrects a pressure coefficient or a lift slope from slow flow to a faster flow below the speed of sound.

**Call:** `func PrandtlGlauert[T Float](value, mach T) (T, error)`

**Inputs:** - `value`: a pressure coefficient or a lift slope, no unit. - `mach`: Mach number, at least 0 and below 1.

**Result:** the corrected value, same unit as `value`.

**Errors:** `value` is not finite, or `mach` is not in 0 to below 1.

**Example:** see the example of the atmosphere group above.

**Method:** It uses the Prandtl-Glauert rule.

### `ImpactPressureGamma`

**In plain words:** Gives the impact pressure `qc = Pt - P` for a ratio of specific heats `gamma`.

**Call:** `func ImpactPressureGamma[T Float](mach, staticPressure, gamma T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument; [`Error::NotFinite`] for an overflow.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `ImpactPressure`

**In plain words:** Gives the impact pressure `qc = Pt - P` of air.

**Call:** `func ImpactPressure[T Float](mach, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `MachFromImpactPressureGamma`

**In plain words:** Gives the Mach number from the impact pressure, for a ratio of specific heats `gamma`.

**Call:** `func MachFromImpactPressureGamma[T Float](qc, staticPressure, gamma T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `MachFromImpactPressure`

**In plain words:** Gives the Mach number from the impact pressure of air.

**Call:** `func MachFromImpactPressure[T Float](qc, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `CasFromMach`

**In plain words:** Gives the calibrated airspeed from the Mach number and the static pressure.

**Call:** `func CasFromMach[T Float](mach, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `MachFromCas`

**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.

**Call:** `func MachFromCas[T Float](cas, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TasFromMach`

**In plain words:** Gives the true airspeed `TAS = M sqrt(g R T)`.

**Call:** `func TasFromMach[T Float](mach, temperature T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `MachFromTas`

**In plain words:** Gives the Mach number from the true airspeed.

**Call:** `func MachFromTas[T Float](tas, temperature T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `CasFromTas`

**In plain words:** Gives the calibrated airspeed from the true airspeed.

**Call:** `func CasFromTas[T Float](tas, staticPressure, temperature T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TasFromCas`

**In plain words:** Gives the true airspeed from the calibrated airspeed.

**Call:** `func TasFromCas[T Float](cas, staticPressure, temperature T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `EasFromMach`

**In plain words:** Gives the equivalent airspeed `EAS = a0 M sqrt(P/P0)`.

**Call:** `func EasFromMach[T Float](mach, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `EasFromTas`

**In plain words:** Gives the equivalent airspeed `EAS = TAS sqrt(rho/rho0)`.

**Call:** `func EasFromTas[T Float](tas, density T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TasFromEas`

**In plain words:** Gives the true airspeed from the equivalent airspeed, `TAS = EAS sqrt(rho0/rho)`.

**Call:** `func TasFromEas[T Float](eas, density T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `EasFromCas`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.

**Call:** `func EasFromCas[T Float](cas, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `DynamicPressureGamma`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` for a ratio of specific heats `gamma`.

**Call:** `func DynamicPressureGamma[T Float](mach, staticPressure, gamma T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `DynamicPressure`

**In plain words:** Gives the dynamic pressure `q = (g/2) P M^2` of air.

**Call:** `func DynamicPressure[T Float](mach, staticPressure T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `DynamicPressureFromTas`

**In plain words:** Gives the dynamic pressure `q = rho V^2 / 2`.

**Call:** `func DynamicPressureFromTas[T Float](tas, density T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `CompressibilityRatio`

**In plain words:** Gives the compressibility ratio `qc / q` of air (1 at Mach 0).

**Call:** `func CompressibilityRatio[T Float](mach T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TotalTemperature`

**In plain words:** Gives the total temperature `T (1 + r (g-1)/2 M^2)` of air.

**Call:** `func TotalTemperature[T Float](staticTemperature, mach, recoveryFactor T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `StaticTemperature`

**In plain words:** Gives the static temperature from the total temperature, `T = Tt / (1 + r (g-1)/2 M^2)`.

**Call:** `func StaticTemperature[T Float](totalTemperature, mach, recoveryFactor T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `KnotsToMs`

**In plain words:** Gives metres per second from knots (1852/3600, exact).

**Call:** `func KnotsToMs[T Float](knots T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `knots` is not finite.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `FeetToM`

**In plain words:** Gives metres from feet (0.3048, exact).

**Call:** `func FeetToM[T Float](feet T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] when `feet` is not finite.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `ImpactPressureAtAltitude`

**In plain words:** Gives the impact pressure of air at a standard altitude. See [`impact_pressure`].

**Call:** `func ImpactPressureAtAltitude[T Float](mach, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `CasFromMachAtAltitude`

**In plain words:** Gives the calibrated airspeed of air at a standard altitude. See [`cas_from_mach`].

**Call:** `func CasFromMachAtAltitude[T Float](mach, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range, or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `MachFromCasAtAltitude`

**In plain words:** Gives the Mach number from the calibrated airspeed at a standard altitude.

**Call:** `func MachFromCasAtAltitude[T Float](cas, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TasFromMachAtAltitude`

**In plain words:** Gives the true airspeed from the Mach number at a standard altitude.

**Call:** `func TasFromMachAtAltitude[T Float](mach, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `TasFromCasAtAltitude`

**In plain words:** Gives the true airspeed from the calibrated airspeed at a standard altitude.

**Call:** `func TasFromCasAtAltitude[T Float](cas, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `CasFromTasAtAltitude`

**In plain words:** Gives the calibrated airspeed from the true airspeed at a standard altitude.

**Call:** `func CasFromTasAtAltitude[T Float](tas, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `tas`, an altitude out of range or a result above `10 a0`.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `EasFromCasAtAltitude`

**In plain words:** Gives the equivalent airspeed from the calibrated airspeed at a standard altitude.

**Call:** `func EasFromCasAtAltitude[T Float](cas, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `cas`, an altitude out of range or a Mach number above 10.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `DynamicPressureAtAltitude`

**In plain words:** Gives the dynamic pressure of air at a standard altitude. See [`dynamic_pressure`].

**Call:** `func DynamicPressureAtAltitude[T Float](mach, altitude T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad `mach` or an altitude out of range.

**Example:** the call has the form above.

**Method:** see the module doc of `airspeed` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `SutherlandViscosity`

**In plain words:** Gives the dynamic viscosity from Sutherland's law.

**Call:** `func SutherlandViscosity[T Float](t, muRef, tRef, s T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `KinematicViscosity`

**In plain words:** Gives the kinematic viscosity `nu = mu / rho`.

**Call:** `func KinematicViscosity[T Float](mu, density T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `ReynoldsNumber`

**In plain words:** Gives the Reynolds number `rho V L / mu`.

**Call:** `func ReynoldsNumber[T Float](density, speed, length, mu T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.

### `ReynoldsPerLength`

**In plain words:** Gives the Reynolds number per metre of air, `rho V / mu`, from the Mach number.

**Call:** `func ReynoldsPerLength[T Float](mach, staticPressure, temperature, mu T) (T, error)`

**Inputs:** See the call.

**Result:** see the units above.

**Errors:** [`Error::InvalidInput`] for a bad argument.

**Example:** the call has the form above.

**Method:** see the module doc of `viscosity` and docs/expansion/airspeed-conversions-and-viscosity-rs.md.


## Errors

Every function returns an `error`. It is `nil` when the call works. The package has four kinds of error. Each kind has a sentinel value for `errors.Is` and a type for `errors.As`.

| Sentinel | Type | Cause |
| --- | --- | --- |
| `aerobasic.ErrInvalidInput` | `*aerobasic.InvalidInputError` (fields `Name`, `Reason`) | An input is out of range, not finite, or has a wrong size. `Name` is the input. |
| `aerobasic.ErrNotFinite` | `*aerobasic.NotFiniteError` | A result is not a finite number in the type. |
| `aerobasic.ErrNotConverged` | `*aerobasic.NotConvergedError` (field `Steps`) | A root search did not end. |
| `aerobasic.ErrSingular` | `*aerobasic.SingularError` | A linear system has no single answer. |

## Number types

Each function is generic over `float64` and `float32`. Use `float64` unless you need to save memory. A `float32` call gives about 7 digits. A `float64` call gives about 15 digits. Pass the same type for all numbers of one call. The size inputs `n` of `LiftingLine` and `SolveDense` are `int`. The term number of `ThinNaca4Fourier` is `uint32`.

## Accuracy

The Go package follows the same formulas as the other languages of this library. Its results agree with the Rust results for the same inputs. The examples on this page print 6 digits. The panel method and the lifting-line method are numerical, so more panels or points give a better answer. The closed-form functions are exact to the number type.

## Numbers with an uncertainty

This section is optional. The plain functions above do not change. Each in-scope function has a twin with the suffix `U`, for example `Naca4ThicknessU(t, x, te)`, which takes `Measured` values (use `NewMeasured(value, stdDev)`) in the same order. See the [guide for numbers with an uncertainty](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/numbers-with-an-uncertainty.md).

## Release notes

Version 0.1.1: the Go package has the 17 functions of this page.

## Help

- Read the [function reference](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/functions.md) for the plain words of every function.
- Report a fault on the [issue page](https://github.com/ricemath/ricemath-aero-basic/issues).

## Technical notes

- The package is the pure Go port of the Rust crate. Its source is in the `go/` folder of the repository.
- The functions `vlm` and the batch functions are not in the Go package yet.
- The package has no `unsafe` code and no dependency.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
