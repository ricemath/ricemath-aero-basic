# ricemath-aero-basic for Go

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/p <<cut 1672 chars by kit>>

This library does basic math for the shape and the lift of wings. A wing, or an airfoil (the shape of a wing seen from the side), makes lift when air flows past it. Lift is the force that holds an aircraft up. A person who designs a model g <<cut 473 chars by kit>>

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

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `t` or `x` is not finite or is out of range. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details w <<cut 16 chars by kit>>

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

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p` or `x` is out of range or not finite, or `p` is 0 while `m` is above 0. Fix: give a finite number inside the limits of the table. Test the kind wit <<cut 52 chars by kit>>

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

**In plain words:** Gives you one point on the top surface and one point on the bottom surface of a NACA 4-digit airfoil. You need it when you draw the outline of a wing section. The thickness is set at a right angle to the curved centre li <<cut 3 chars by kit>>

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

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `m`, `p`, `t` or `x` is out of range or not finite. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the de <<cut 23 chars by kit>>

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

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `t` is out of range or not finite. Fix: give a finite number inside the limits of the table. Test the kind with `errors.Is` and read the details with `error <<cut 6 chars by kit>>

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

**Errors:** Returns `*aero.InvalidInputError` (matches `aero.ErrInvalidInput`) when `designCl` or `p` is out of range or not finite. Fix: give a finite number inside the limits of the table. Returns `*aero.NotFiniteError` (matches `aero.Err <<cut 110 chars by kit>>

**Example:**

```go
package main

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

func main() {
	r, _ := aerobasic.Naca5Constants(0.
KIT NOTE, NOT FILE CONTENT: this output was shortened by the kit; the file on disk is whole; show a part with sed -n A,Bp FILE (kit removed 25720 bytes)
