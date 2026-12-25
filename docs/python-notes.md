# pyrmathaerobasic: notes for Python users

These notes show where the package acts in a way that is special to Python.
For the full function table, see [the Python document](python.md).

## Results

A function with one result returns a `float`.
A function with more results returns a named tuple. You can read the fields by name or unpack them.
`naca4_nodes` returns a tuple of `Point`. `solve_dense` returns a tuple of `float`.

```python
import pyrmathaerobasic as aero

yc, slope = aero.naca4_camber(0.02, 0.4, 0.3)
print(yc, slope)
print(aero.lifting_line(8, 0.5, 0.05, 0, 6.28, 20).e)
```

## Trailing edge

The argument `te` selects the thickness polynomial.
Use `TrailingEdge.OPEN` (0) or `TrailingEdge.CLOSED` (1), or the number.

## Matrices and nodes

`solve_dense` takes the matrix and the right side as `n` rows of `n + 1` values.
`hess_smith` takes the nodes as x, y pairs in clockwise order: lower trailing edge, leading edge, upper trailing edge.
Both accept a sequence of rows or one flat sequence.
They also accept a buffer, for example `array.array`, `memoryview` or a NumPy array.
A contiguous buffer of type `"d"` (f64 form) or `"f"` (`_f32` form) is the fastest input.
The package does not import NumPy, and it does not change the input.

```python
import array

import pyrmathaerobasic as aero

print(aero.solve_dense([[2, 1, 3], [1, 3, 5]], 2))
print(aero.solve_dense(array.array("d", [2, 1, 3, 1, 3, 5]), 2))
```

## Number types

A function without a suffix calculates in f64. It accepts `float` and `int` arguments.
The `_f32` form rounds each number to f32 and calculates in f32.
It returns Python floats that hold the f32 results exactly.

## Exceptions

All calculation errors are subclasses of `AeroBasicError`.

| Exception | `ErrorKind` | Rust error | Also a subclass of |
|---|---|---|---|
| `InvalidInputError` | `INVALID_INPUT` (1) | `Error::InvalidInput` | `ValueError` |
| `NotFiniteError` | `NOT_FINITE` (2) | `Error::NotFinite` | `ArithmeticError` |
| `NotConvergedError` | `NOT_CONVERGED` (3) | `Error::NotConverged` | `ArithmeticError` |
| `SingularError` | `SINGULAR` (4) | `Error::Singular` | `ArithmeticError` |
| `NullPointerError` | `NULL_POINTER` (5) | none (C pointer check) | |
| `PanicError` | `PANIC` (6) | none (panic in the C library) | |
| `UnknownError` | `UNKNOWN_ERROR` (7) | other errors | |

The fields of an error are `status` (the code of the C library), `kind`, `name` (the argument), `position` (its index in the C function, from 0, or `None`), `reason` and `steps` (only for `NotConvergedError`).
NaN and infinity raise `InvalidInputError`.
For a wrong panel count `n`, `naca4_nodes` gives the name `out`, the output buffer of the C function.

```python
import math

import pyrmathaerobasic as aero

for x in (math.nan, 1.5):
    try:
        aero.naca4_camber(0.02, 0.4, x)
    except aero.InvalidInputError as error:
        print(error.name, "-", error.reason)
```

An argument of a wrong type raises `TypeError`.
A negative count raises `OverflowError`.
A row of a wrong length raises `ValueError`.

## Threads

The package keeps no state, and each call has its own buffers.
Both layers release the GIL while the core calculates, so threads can calculate at the same time.

## Two layers

The package has two layers with the same functions, results and exceptions:

- `"pyo3"`: the compiled module `_native_pyo3`. The package uses it when it is present, as in each wheel.
- `"ctypes"`: the C library through `ctypes`. Set `RICEMATH_AERO_BASIC_BACKEND=ctypes` before the import to select it.

`BACKEND` gives the name of the layer in use.

## Differences from the Rust API

- Rust functions are generic over `f32` and `f64`. Python has two forms of each function.
- Rust functions take work and output buffers. Python makes them, so these arguments do not exist.
- `naca4_nodes` takes the number of panels `n` and returns `n + 1` nodes.
- `solve_dense` returns the solution. The Rust function writes it into the matrix.
- `hess_smith` returns the pressure coefficients in the field `cp`.

## Source package and free-threaded Python

The source package is made by `maturin sdist`. It holds the Rust sources of the core, of `capi/` and of `python/pyo3/`, and it has no built C library: the pyo3 module links the `capi/` crate as a Rust library and keeps every exported C function (`python/pyo3/src/keep.rs`, made by `tools/gen_keep.py`), so the ctypes layer loads the module file as its last choice.
The free-threaded wheel is built with `--no-default-features --features free-threaded`, which turns off the stable ABI (PyO3 has no free-threaded support below Python 3.14) and declares the module with `gil_used = false`.
Both are built by `.github/workflows/wheels.yml` as the artifacts `extra-sdist` and `extra-freethreaded-*`; the job `publish` takes only `wheels-*`.
