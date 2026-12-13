# pyrmathaerobasic

`pyrmathaerobasic` calculates airfoil coordinates, lift, pressure and induced drag in Python.
It uses NACA geometry, thin-airfoil theory, Joukowski flow, Hess-Smith panels, Prandtl lifting-line theory and a horseshoe vortex lattice.
It is for engineers and scientists.
The methods assume incompressible, inviscid flow: no boundary layer and no stall.
Each function calls the Rust core, so Python gets the same bits as the Rust result.

## Install

```sh
pip install pyrmathaerobasic
```

The package needs Python 3.11 or newer.
Each wheel uses the abi3 interface, so one wheel works on all Python versions from 3.11.
Wheels are built for these platforms:

- Linux x86_64 and aarch64 (manylinux)
- macOS x86_64 and arm64 (macOS 11.0 or newer)
- Windows AMD64

The package has no runtime dependency.

See the [install guide](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-install.md), the [wheel notes](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-wheels.md) and the [Python notes](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python-notes.md).

## Example

Calculate the lift of a NACA 2412 section at 4 degrees with 24 panels, and the lift and induced drag of a wing:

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

## What you can calculate

Each function has an f64 form and an `_f32` form, for example `vlm` and `vlm_f32`.

- NACA 4-digit sections: `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max` and the panel nodes `naca4_nodes`.
- NACA 5-digit sections (standard mean line): `naca5_constants`, `naca5_camber` and `naca5_surface`.
- Thin-airfoil theory: `thin_naca4` gives the zero-lift angle, the lift and the moments. `thin_naca4_fourier` gives one Fourier coefficient.
- Joukowski airfoils: `joukowski_point`, `joukowski_lift` and `joukowski_cp`.
- Panel method: `hess_smith` gives the lift, the moment and the pressure on each panel of a section.
- Wings: `lifting_line` (unswept, with twist), `elliptic_wing` (closed form) and `vlm` (swept, flat).
- Linear algebra: `solve_dense` solves a dense linear system.

Angles are in radians. Airfoil lengths are in units of the chord.
The [Python document](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/python.md) lists all functions with their arguments and results.

## Errors and number types

A function returns a `float` or a named tuple, or it raises an exception.
All calculation errors are subclasses of `AeroBasicError`.
`InvalidInputError` is also a `ValueError`. It names the argument (`name`) and the cause (`reason`).
`NotFiniteError`, `NotConvergedError` and `SingularError` are also `ArithmeticError`.
NaN and infinite inputs raise `InvalidInputError`.

The `_f32` forms round the inputs to f32 and calculate in f32.

## Accuracy

The tests replay 1,448 fixture rows for each number type through the package and compare the bits with the Rust core.
The reference values come from mpmath with 60 digits.
The [validation report](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/validation-report.json) gives the largest error of each function.
The values agree with the mathematical models. They are not a comparison with measured airfoil data.

## Rust core

The calculations are in the Rust crate [ricemath-aero-basic](https://crates.io/crates/ricemath-aero-basic).
The source is on [GitHub](https://github.com/ricemath/ricemath-aero-basic).

## Licence

`MIT OR Apache-2.0`, at your choice.
