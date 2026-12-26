# Numbers with an uncertainty

The `Measured` type is shared by the ricemath libraries: it is the type of the `ricemath-core` crate, so one measured value can go into the `_u` functions of each of them with no conversion.

Use this page when your inputs are measured and you want to know how much the answer can move. Every function in the [functions list](../pages/functions.md) works with plain numbers first. This page is for the later step.

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

## When to use it

Use it when you have a measured value and a spread for it, for example a thickness of 0.12 chord that you know to within 0.01. The call gives the answer and a standard deviation of the answer. If you only need the answer, use the plain call and stop here.

`std_dev` is the standard deviation of an input: about two thirds of repeated measurements fall within one `std_dev` of the value. It has the unit of its input. For a temperature it is a difference. A `std_dev` of 0 means the input is exact. A `std_dev` that is negative, infinite or not a number gives an error that names `std_dev`.

## Without uncertainty nothing changes

The plain call keeps its arguments, its types, its error messages and its result bits. It is no slower. It has no new argument. You install nothing more. You can use the whole library and never read the rest of this page.

## Plain and uncertain side by side

The plain call is on the left and the uncertain call is on the right. For each input, give one measured number (value and standard deviation) in the same order as the plain call. Exact choices, such as the trailing edge, stay plain.

| Plain | Uncertain |
|---|---|
| `naca4_thickness(0.12, 0.3, te)` | `naca4_thickness_u(t, x, te)` with `t = Measured::new(0.12, 0.01)` and `x = Measured::new(0.3, 0.0)` |

The Rust example below runs the plain call, the uncertain call and a call near the end of the chord:

```rust
use ricemath_aero_basic::naca4::naca4_thickness_u;
use ricemath_aero_basic::uncertain::Measured;
use ricemath_aero_basic::{TrailingEdge, naca4_thickness};
let plain = naca4_thickness(0.12_f64, 0.3, TrailingEdge::Open).unwrap();
let t = Measured::new(0.12_f64, 0.01).unwrap();
let x = Measured::new(0.3, 0.0).unwrap();
let r = naca4_thickness_u(t, x, TrailingEdge::Open).unwrap();
println!("plain: {plain}");
println!("uncertain: {r}");
println!("same bits: {}", r.value.to_bits() == plain.to_bits());
let edge = Measured::new(0.995, 0.004).unwrap();
let near = naca4_thickness_u(t, edge, TrailingEdge::Open).unwrap();
println!("near the end: {near}");
```

```text
plain: 0.06001726639397028
uncertain: 0.06001726639397028 +/- 0.005001438866164189
same bits: true
near the end: 0.0019593855058543165 +/- 0.000581190889132854 (warning: near_limit: x)
```

The value of the uncertain result has the same bits as the plain result.

The same call in other languages (each language page has the full list of names):

- **Java:** `AeroBasic.naca4Thickness(0.12, 0.3, 0)` and `AeroBasic.naca4Thickness(new Measured(0.12, 0.01), new Measured(0.3, 0.0), 0)`. The uncertainty is in `stdDev()` of the result.
- **JavaScript:** `m.f64.naca4Thickness(0.12, 0.3, 0)` and `m.f64.naca4Thickness({ value: 0.12, stdDev: 0.01 }, 0.3, 0)`. The call treats the inputs as independent.
- **R:** `naca4_thickness(0.12, 0.3)` and `naca4_thickness(t, 0.3)`, where `t` is an `uncertain` object.
- **Perl and MATLAB:** the same function names. The calls treat the inputs as independent.
- **Go:** the same name with the suffix `U`, for example `Naca4ThicknessU(t, x, te)` with `Measured` values. **Excel:** the same name with `_U`, with values and standard deviations from cells. **COBOL:** a second call, `_propagate`, with the tables of values and standard deviations. **Ada and Fortran:** the same name. **Python:** pass objects with `nominal` and `std_dev` attributes.

## A warning

A warning is not a failure. You get the full result and a warning that names the input. A `near_limit` warning says that the value plus or minus two standard deviations of an input leaves its allowed range, as `x` does in the last line of the example. A value that is itself outside the range is an error, as in the plain call. In Rust the warning is the `warning` field of the result. In JavaScript it is an entry in `warnings`. In R it is a condition of class `near_limit`. In Java it is in `warnings()`.

Near a corner, a place where the formula changes, the larger plus or minus is given, together with the `near_limit` warning.

## An output that is unavailable

At a jump, where the answer changes by more than the spread across a formula change, no correct plus or minus exists. That output is unavailable, and the reason is given. The other outputs are normal. A function with one output gives an error. When an output is unavailable, move the nominal value away from the formula change or use the plain call.

## Inputs that are related

If two inputs move together, give the correlation matrix to the `_propagate` form of the function (or the `Propagate` method in Java). The variance is the sum over all pairs of inputs of `g[i] g[j] u[i] u[j] r[i][j]`, where `g` is the slope of the output for each input, `u` is the standard deviation and `r` is the correlation. Without a matrix the inputs are independent.

## The method is first order

The plus or minus uses the slope of the answer at the nominal point. It is exact for a straight line and close when the spread is small. For a large spread, or near a sharp bend, check by calling the plain function at several values.

## Release notes

- **Unreleased:** this page.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
