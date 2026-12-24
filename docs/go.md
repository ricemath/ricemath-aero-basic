# Go package

The pure Go package `aerobasic` is in the `go/` folder. It has a Go function for each public function of the Rust crate. The page of every function in plain words is [go/README.md](../go/README.md).

## Status

| Part | Content | State |
|---|---|---|
| 1 | Module, `Float`, errors, fixture reader | done |
| 2 | NACA 4-digit functions | done |
| 3 | NACA 5-digit functions | done |
| 4 | Thin-airfoil and Joukowski functions | done |
| 5 | Nodes, panel method, dense solver | done |
| 6 | Lifting line and elliptic wing | done |
| 7 | Vortex lattice (`Vlm`) | done |
| 8 | This document, the example and the README line | done |
| 9 | cgo package | done |

## Use

The module path is `ricemath.com/aero-basic`. The package is `aerobasic`. It needs Go 1.24 or newer and uses the standard library only.

The package is not published. Use it from a clone with a `replace` line in your `go.mod`:

```text
require ricemath.com/aero-basic v0.0.0
replace ricemath.com/aero-basic => ../ricemath-aero-basic/go
```

## API

Each function is generic over the type set `Float` (`float32` and `float64`). Angles are in radians, lengths are chord fractions, and a result of more than one value is an array. Each function returns an `error` as its last value.

| Rust | Go |
|---|---|
| `naca4_thickness` | `Naca4Thickness` |
| `naca4_camber` | `Naca4Camber` |
| `naca4_surface` | `Naca4Surface` |
| `naca4_thickness_max` | `Naca4ThicknessMax` |
| `naca5_constants` | `Naca5Constants` |
| `naca5_camber` | `Naca5Camber` |
| `naca5_surface` | `Naca5Surface` |
| `naca5_reflex_constants` | `Naca5ReflexConstants` |
| `naca5_reflex_camber` | `Naca5ReflexCamber` |
| `naca5_reflex_surface` | `Naca5ReflexSurface` |
| `naca6_mean_line` | `Naca6MeanLine` |
| `naca6_mean_line_g_h` | `Naca6MeanLineGH` |
| `thin_naca4` | `ThinNaca4` |
| `thin_naca4_fourier` | `ThinNaca4Fourier` |
| `joukowski_point` | `JoukowskiPoint` |
| `joukowski_lift` | `JoukowskiLift` |
| `joukowski_cp` | `JoukowskiCp` |
| `naca4_nodes` | `Naca4Nodes` |
| `hess_smith` | `HessSmith` |
| `lifting_line` | `LiftingLine` |
| `elliptic_wing` | `EllipticWing` |
| `solve_dense` | `SolveDense` |
| `vlm` | `Vlm` |
| `lifting_line_general` | `LiftingLineGeneral` |
| `lifting_line_nonlinear` | `LiftingLineNonlinear` |
| `vlm_general` | `VlmGeneral` |
| `TrailingEdge` | `TrailingEdge` |
| `Error::InvalidInput` | `InvalidInputError`, `ErrInvalidInput` |
| `Error::NotFinite` | `NotFiniteError`, `ErrNotFinite` |
| `Error::NotConverged` | `NotConvergedError`, `ErrNotConverged` |
| `Error::Singular` | `SingularError`, `ErrSingular` |

## Errors

The 4 sentinels are `ErrInvalidInput`, `ErrNotFinite`, `ErrNotConverged` and `ErrSingular`. Each error type matches its sentinel with `errors.Is`. Use `errors.As` to read the fields (`Name` and `Reason`, or `Steps`). The `Error` text is the text of the Rust `Display`.

## Results and bits

The Go functions take the steps of the Rust code. But the transcendental functions of Go's `math` are not the libm algorithms, and Go computes the `float32` ones in `float64`. So a Go result can differ from the Rust result in the last bits. It is not bit-identical to the Rust result. The Go tests hold every result within the tolerance of each fixture row, the same bounds as the Rust tests.

A product that feeds a sum is written `T(x*y) + z`, so no architecture fuses it into an FMA.

## Tests

The Go tests replay the fixture files and port the Rust tests. The Go steps of `tools/gate.sh` are:

- `gofumpt` and `goimports`
- `go vet`
- `staticcheck`
- `golangci-lint` with `go/.golangci.yml`
- `go test -race`
- "Go: the module alone": a copy of `go/` outside the repository, with `go build`, `go vet` and `go test` at `CGO_ENABLED=0`; the step fails when a replay test is skipped

The tests read copies of the fixture and data files in `go/testdata/`. `TestTestdataCopiesMatchOriginals` compares each copy with its original in the repository and names the file that differs; in the module alone it is skipped. Tests of `Cargo.toml`, `docs/go.md` and `src/lib.rs` are skipped in the module alone.
- cross builds for linux/arm64, darwin/arm64, windows/amd64, js/wasm and big-endian linux/s390x

`TestDocsGoHoldsTheExample` keeps the example below equal to `go/example_test.go`.

## Example

```go
a := []float64{2, 1, 5, 1, 3, 10}
if err := aero.SolveDense(a, 2); err != nil {
	fmt.Println(err)
	return
}
fmt.Printf("%.4f %.4f\n", a[2], a[5])
```

```go
_, err := aero.Naca4Thickness(1.5, 0.3, aero.TrailingEdgeOpen)
fmt.Println(errors.Is(err, aero.ErrInvalidInput))
var bad *aero.InvalidInputError
if errors.As(err, &bad) {
	fmt.Println(bad.Name)
}
fmt.Println(err)
```

<!-- expected output of go/example_test.go -->

```text
1.0000 3.0000
true
t
invalid input t: must be at most 1
```

## cgo package

The package `ricemath.com/aero-basic/cgo` (package name `aerobasiccgo`) is optional. It calls the Rust code itself through the C library of `capi/`, so a Go program that needs the exact Rust results can have them. The pure Go package `aerobasic` stays the default.

Build the static library first, from the repository root:

```sh
cargo build --release -p ricemath-aero-basic-capi
```

The package needs cgo and a C compiler. With `CGO_ENABLED=0` only its package comment is built. It has the 18 functions of `aerobasic` with the same names and arguments for `float64`, and with the suffix `F32` for `float32`. Errors are the types of `aerobasic`, so `errors.As` and `errors.Is` work the same. The test of the package checks on every row of the fixtures that cgo and pure Go give a value or the same error kind, and that the two values are no more than twice the bound of the row apart.

One run of `go test -bench . -benchtime 20000x ./cgo/` on a CPU of the model 11th Gen Intel(R) Core(TM) i7-11850H gave:

| Benchmark | ns/op |
| --- | --- |
| `BenchmarkSolveDenseGo` | 358 |
| `BenchmarkSolveDenseCgo` | 2726 |
| `BenchmarkVlmGo` | 22588 |
| `BenchmarkVlmCgo` | 8817 |

Each call over cgo pays a fixed cost, so a small function such as `SolveDense` is slower over cgo. A large function such as `Vlm` is faster, because the Rust code does more work for each call. Choose the pure Go package unless you need the Rust bits or your calls are large. Numbers of one run on one machine are only a guide.

## Expanded wing calls

### `LiftingLineGeneral`

**In plain words:** Finds lift, induced drag and roll for a straight wing with a different angle at each span station.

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

**In plain words:** Finds lift, induced drag and roll using a section lift curve supplied by the caller.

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

**In plain words:** Finds lift, induced drag and pitch for a wing with several chord rows, camber slopes and dihedral.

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

The optional cgo package does not expose these three calls because the C header has no expanded wing functions. Use the native Go package.

## Calls with uncertainty

Each function that `docs/uncertainty-scope.md` marks as in scope also has a call that takes numbers with a standard deviation: the Thwaites and head functions, `EllipticWing`, the Joukowski functions, the NACA 4-digit, 5-digit, reflexed 5-digit and 6-series functions, and `ThinNaca4` with `ThinNaca4Fourier`. The name ends in `U`. Each input is a `Measured` value, in the same order as the plain call. An exact choice (trailing edge, designation, Fourier order) stays a plain argument. The result is an `Uncertain` value with `Value` and `StdDev`; a function with more outputs gives a struct of `Field` values (for example `Naca4CamberU` gives `Yc` and `Slope`), and an output that is not available has NaN and an `Err` field with the reason. Use `Exact(x)` for an input with no uncertainty. The name with the ending `Propagate` takes slices and a correlation matrix and also gives the gradient. A test in `go/` fails when a function in scope has no `U` or `Propagate` form.

The plain call and the `U` call side by side, for `ThwaitesLambda`:

```go
lambda, err := aero.ThwaitesLambda(0.002, 1.5e-5, 2.0)
if err != nil { panic(err) }
u, err := aero.ThwaitesLambdaU(
    aero.Measured[float64]{Value: 0.002, StdDev: 0.0001},
    aero.Measured[float64]{Value: 1.5e-5},
    aero.Measured[float64]{Value: 2.0, StdDev: 0.1})
if err != nil { panic(err) }
fmt.Printf("%.6f\n%.6f %.6f\n", lambda, u.Value, u.StdDev)
```

It prints:

```text
0.533333
0.533333 0.059628
```

The `Value` of the `U` call has the same bits as the plain result. Plain calls do not change: their signatures and results are the same as before, and they never read a standard deviation.
