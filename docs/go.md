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

Use `go get ricemath.com/aero-basic@v0.1.2`. If the registry does not have this version, build it from the source: use a clone with a `replace` line in your `go.mod`:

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
| `naca6_thickness` | `Naca6Thickness` |
| `naca6_thickness_max` | `Naca6ThicknessMax` |
| `naca6_leading_edge_radius` | `Naca6LeadingEdgeRadius` |
| `naca6_surface` | `Naca6Surface` |
| `Naca6Family` | `Naca6Family`, `Naca6S63` to `Naca6S66` |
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

## NACA 6-series thickness forms

These four functions have the results of the Rust functions of the same name (families 63 to 66). Call one with plain numbers first.

### `Naca6Thickness`

**In plain words:** Gives the half thickness and the slope of a NACA 63, 64, 65 or 66 section at one place on the chord.

**Call:** `func Naca6Thickness[T Float](family Naca6Family, t, x T) ([2]T, error)`

**Inputs:** `family` (`Naca6S63`, `Naca6S64`, `Naca6S65` or `Naca6S66`), `t` (0.06 to 0.21, thickness over chord), `x` (0 to 1, fraction of the chord).

**Result:** `[y, slope]`; `y` is in chord units. At `x = 0` the slope is infinity.

**Errors:** `InvalidInputError` names `family`, `t` or `x`.

**Example:**

```go
v, err := aerobasic.Naca6Thickness(aerobasic.Naca6S64, 0.12, 0.4)
if err != nil {
	fmt.Println(err)
	return
}
fmt.Printf("y=%.4f\n", v[0])
_, err = aerobasic.Naca6Thickness(aerobasic.Naca6S64, 0.5, 0.4)
fmt.Println(err)
```

```text
y=0.0598
invalid input t: is outside its stated range
```

**Method:** The method is the one of docs/pages/functions.md.

### `Naca6ThicknessMax`

**In plain words:** Gives the chord place of the largest thickness of a 6-series family, found at `t = 0.12`.

**Call:** `func Naca6ThicknessMax[T Float](family Naca6Family) (T, error)`

**Inputs:** `family` only.

**Result:** one number, a fraction of the chord.

**Errors:** `InvalidInputError` names `family`.

**Example:** `x, err := aerobasic.Naca6ThicknessMax[float64](aerobasic.Naca6S64)` gives a place between 0.3 and 0.45.

### `Naca6LeadingEdgeRadius`

**In plain words:** Gives the leading edge radius of a 6-series section.

**Call:** `func Naca6LeadingEdgeRadius[T Float](family Naca6Family, t T) (T, error)`

**Inputs:** `family`, `t` (0.06 to 0.21).

**Result:** one number, in chord units.

**Errors:** `InvalidInputError` names `family` or `t`.

### `Naca6Surface`

**In plain words:** Gives the upper and lower surface points of a 6-series section with the mean line of `Naca6MeanLine`.

**Call:** `func Naca6Surface[T Float](family Naca6Family, t, a, designCl, x T) ([4]T, error)`

**Inputs:** `family`, `t` (0.06 to 0.21), `a` (0 to 1), `design_cl` (above 0, at most 2), `x` (above 0, at most 1).

**Result:** `[xu, yu, xl, yl]` in chord units.

**Errors:** `InvalidInputError` names `t`, `a`, `design_cl` or `x`.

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

The package needs cgo, a C compiler and the build tag `ricemath_capi` (`go test -tags ricemath_capi ./cgo/`). Without the tag, or with `CGO_ENABLED=0`, only its package comment is built, so `go build ./...` works in the module alone. It has the 18 functions of `aerobasic` with the same names and arguments for `float64`, and with the suffix `F32` for `float32`. Errors are the types of `aerobasic`, so `errors.As` and `errors.Is` work the same. The test of the package checks on every row of the fixtures that cgo and pure Go give a value or the same error kind, and that the two values are no more than twice the bound of the row apart.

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

Each function that `docs/uncertainty-scope.md` marks as in scope also has a call that takes numbers with a standard deviation: the Thwaites and head functions, `EllipticWing`, the Joukowski functions, the NACA 4-digit, 5-digit, reflexed 5-digit and 6-series functions, and `ThinNaca4` with `ThinNaca4Fourier`. The name ends in `U`. Each input is a `Measured` value, in the same order as the plain call. An exact choice (trailing edge, designation, Fourier order) stays a plain argument. The result is an `Uncertain` value with `Value` and `StdDev`; a function with more outputs gives a struct of `Field` values (for example `Naca4CamberU` gives `Yc` and `Slope`), and an output that is not available has NaN and an `Err` field with the reason. Use `Exact(x)` for an input with no uncertainty. The name with the ending `Propagate` takes slices and a correlation matrix and also gives the gradient. A test in `go/` fails when a function in scope has no `U` or `Propagate` form. The airspeed functions `MachFromImpactPressureU`, `CasFromMachU`, `TasFromCasU` and `TotalTemperatureU` also take `Measured` values. At Mach 0, `MachFromImpactPressureU` gives an `UnavailableError`, because the slope is not finite.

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

## Airspeed and viscosity

These functions have the same results as the Rust functions of the same name. Call one with plain numbers first: `v, err := aerobasic.ImpactPressure(0.8, 95000.0)`. Each returns the value and an `error`; the error names the input that is out of range.

Not in this language: `impact_pressure_at_altitude`, `cas_from_mach_at_altitude`, `mach_from_cas_at_altitude`, `tas_from_mach_at_altitude`, `tas_from_cas_at_altitude`, `cas_from_tas_at_altitude`, `eas_from_cas_at_altitude` and `dynamic_pressure_at_altitude` (they need the atmosphere module, which this package does not have) and the `_u` forms with measured inputs.

### `ImpactPressure`
**In plain words:** Gives the impact pressure qc, the pressure that a Pitot tube reads above the static pressure.
**Call:** `aerobasic.ImpactPressure(0.8, 95000)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid. **Example:** `ImpactPressure(0.8, 95000)` gives 49812.3009081. **Method:** the Rust function `impact_pressure`, translated.

### `ImpactPressureGamma`
**In plain words:** Gives the impact pressure for a gas with the ratio of specific heats gamma.
**Call:** `aerobasic.ImpactPressureGamma(0.8, 95000, 1.3)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid. **Example:** `ImpactPressureGamma(0.8, 95000, 1.3)` gives 46330.5361833. **Method:** the Rust function `impact_pressure_gamma`, translated.

### `MachFromImpactPressure`
**In plain words:** Gives the Mach number from the impact pressure qc and the static pressure.
**Call:** `aerobasic.MachFromImpactPressure(12000, 95000)` **Inputs:** qc in Pa (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `MachFromImpactPressure(12000, 95000)` gives 0.41575474349. **Method:** the Rust function `mach_from_impact_pressure`, translated.

### `MachFromImpactPressureGamma`
**In plain words:** Gives the Mach number from qc and the static pressure for a gas with gamma.
**Call:** `aerobasic.MachFromImpactPressureGamma(12000, 95000, 1.3)` **Inputs:** qc in Pa (0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `MachFromImpactPressureGamma(12000, 95000, 1.3)` gives 0.430741091158. **Method:** the Rust function `mach_from_impact_pressure_gamma`, translated.

### `CasFromMach`
**In plain words:** Gives the calibrated airspeed (CAS) from the Mach number and the static pressure.
**Call:** `aerobasic.CasFromMach(0.8, 95000)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `CasFromMach(0.8, 95000)` gives 264.71525605. **Method:** the Rust function `cas_from_mach`, translated.

### `MachFromCas`
**In plain words:** Gives the Mach number from the calibrated airspeed and the static pressure.
**Call:** `aerobasic.MachFromCas(200, 95000)` **Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `MachFromCas(200, 95000)` gives 0.605407628991. **Method:** the Rust function `mach_from_cas`, translated.

### `TasFromMach`
**In plain words:** Gives the true airspeed (TAS) from the Mach number and the static temperature.
**Call:** `aerobasic.TasFromMach(0.8, 260)` **Inputs:** Mach number (no unit, 0 or more); temperature in K (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `TasFromMach(0.8, 260)` gives 258.595985398. **Method:** the Rust function `tas_from_mach`, translated.

### `MachFromTas`
**In plain words:** Gives the Mach number from the true airspeed and the static temperature.
**Call:** `aerobasic.MachFromTas(250, 260)` **Inputs:** tas in m/s (0 or more); temperature in K (above 0). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `MachFromTas(250, 260)` gives 0.773407211608. **Method:** the Rust function `mach_from_tas`, translated.

### `CasFromTas`
**In plain words:** Gives the calibrated airspeed from the true airspeed, the static pressure and the static temperature.
**Call:** `aerobasic.CasFromTas(250, 95000, 260)` **Inputs:** tas in m/s (0 or more); static_pressure in Pa (above 0); temperature in K (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `CasFromTas(250, 95000, 260)` gives 255.855865275. **Method:** the Rust function `cas_from_tas`, translated.

### `TasFromCas`
**In plain words:** Gives the true airspeed from the calibrated airspeed, the static pressure and the static temperature.
**Call:** `aerobasic.TasFromCas(200, 95000, 260)` **Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0); temperature in K (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `TasFromCas(200, 95000, 260)` gives 195.694977983. **Method:** the Rust function `tas_from_cas`, translated.

### `EasFromMach`
**In plain words:** Gives the equivalent airspeed (EAS) from the Mach number and the static pressure.
**Call:** `aerobasic.EasFromMach(0.8, 95000)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `EasFromMach(0.8, 95000)` gives 263.601521555. **Method:** the Rust function `eas_from_mach`, translated.

### `EasFromTas`
**In plain words:** Gives the equivalent airspeed from the true airspeed and the air density.
**Call:** `aerobasic.EasFromTas(250, 1)` **Inputs:** tas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `EasFromTas(250, 1)` gives 225.877053549. **Method:** the Rust function `eas_from_tas`, translated.

### `TasFromEas`
**In plain words:** Gives the true airspeed from the equivalent airspeed and the air density.
**Call:** `aerobasic.TasFromEas(200, 1)` **Inputs:** eas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `TasFromEas(200, 1)` gives 221.359359946. **Method:** the Rust function `tas_from_eas`, translated.

### `EasFromCas`
**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and the static pressure.
**Call:** `aerobasic.EasFromCas(200, 95000)` **Inputs:** cas in m/s (0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `EasFromCas(200, 95000)` gives 199.482965204. **Method:** the Rust function `eas_from_cas`, translated.

### `DynamicPressure`
**In plain words:** Gives the dynamic pressure from the Mach number and the static pressure.
**Call:** `aerobasic.DynamicPressure(0.8, 95000)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid. **Example:** `DynamicPressure(0.8, 95000)` gives 42560. **Method:** the Rust function `dynamic_pressure`, translated.

### `DynamicPressureGamma`
**In plain words:** Gives the dynamic pressure from the Mach number, the static pressure and gamma.
**Call:** `aerobasic.DynamicPressureGamma(0.8, 95000, 1.3)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); gamma, no unit (above 1). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid. **Example:** `DynamicPressureGamma(0.8, 95000, 1.3)` gives 39520. **Method:** the Rust function `dynamic_pressure_gamma`, translated.

### `DynamicPressureFromTas`
**In plain words:** Gives the dynamic pressure from the true airspeed and the air density.
**Call:** `aerobasic.DynamicPressureFromTas(250, 1)` **Inputs:** tas in m/s (0 or more); density in kg/m^3 (above 0). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid. **Example:** `DynamicPressureFromTas(250, 1)` gives 31250. **Method:** the Rust function `dynamic_pressure_from_tas`, translated.

### `CompressibilityRatio`
**In plain words:** Gives the ratio of the impact pressure to the dynamic pressure; it is 1 at Mach 0.
**Call:** `aerobasic.CompressibilityRatio(0.8)` **Inputs:** Mach number (no unit, 0 or more). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `CompressibilityRatio(0.8)` gives 1.17040180705. **Method:** the Rust function `compressibility_ratio`, translated.

### `TotalTemperature`
**In plain words:** Gives the total temperature from the static temperature, the Mach number and the recovery factor.
**Call:** `aerobasic.TotalTemperature(260, 0.8, 0.9)` **Inputs:** static_temperature in K (above 0); Mach number (no unit, 0 or more); recovery_factor, no unit (0 to 1). All inputs must be finite numbers. **Result:** one number in K. **Errors:** the error names the input that is not valid. **Example:** `TotalTemperature(260, 0.8, 0.9)` gives 289.952. **Method:** the Rust function `total_temperature`, translated.

### `StaticTemperature`
**In plain words:** Gives the static temperature from the total temperature, the Mach number and the recovery factor.
**Call:** `aerobasic.StaticTemperature(280, 0.8, 0.9)` **Inputs:** total_temperature in K (above 0); Mach number (no unit, 0 or more); recovery_factor, no unit (0 to 1). All inputs must be finite numbers. **Result:** one number in K. **Errors:** the error names the input that is not valid. **Example:** `StaticTemperature(280, 0.8, 0.9)` gives 251.076040172. **Method:** the Rust function `static_temperature`, translated.

### `KnotsToMs`
**In plain words:** Changes a speed in knots to metres per second (1852/3600).
**Call:** `aerobasic.KnotsToMs(250)` **Inputs:** knots. All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid. **Example:** `KnotsToMs(250)` gives 128.611111111. **Method:** the Rust function `knots_to_ms`, translated.

### `FeetToM`
**In plain words:** Changes a length in feet to metres (0.3048).
**Call:** `aerobasic.FeetToM(30000)` **Inputs:** feet. All inputs must be finite numbers. **Result:** one number in m. **Errors:** the error names the input that is not valid. **Example:** `FeetToM(30000)` gives 9144. **Method:** the Rust function `feet_to_m`, translated.

### `SutherlandViscosity`
**In plain words:** Gives the dynamic viscosity of a gas with the law of Sutherland.
**Call:** `aerobasic.SutherlandViscosity(288.15, 1.716e-05, 273.15, 110.4)` **Inputs:** t in K (above 0); mu_ref in Pa s (above 0); t_ref in K (above 0); s in K (above 0). All inputs must be finite numbers. **Result:** one number in Pa s. **Errors:** the error names the input that is not valid. **Example:** `SutherlandViscosity(288.15, 1.716e-05, 273.15, 110.4)` gives 1.78929762604e-05. **Method:** the Rust function `sutherland_viscosity`, translated.

### `KinematicViscosity`
**In plain words:** Gives the kinematic viscosity: the dynamic viscosity divided by the density.
**Call:** `aerobasic.KinematicViscosity(1.8e-05, 1.2)` **Inputs:** mu in Pa s (above 0); density in kg/m^3 (above 0). All inputs must be finite numbers. **Result:** one number in m^2/s. **Errors:** the error names the input that is not valid. **Example:** `KinematicViscosity(1.8e-05, 1.2)` gives 1.5e-05. **Method:** the Rust function `kinematic_viscosity`, translated.

### `ReynoldsNumber`
**In plain words:** Gives the Reynolds number from the density, the speed, a length and the dynamic viscosity.
**Call:** `aerobasic.ReynoldsNumber(1.2, 50, 2, 1.8e-05)` **Inputs:** density in kg/m^3 (above 0); speed in m/s (0 or more); length in m (above 0); mu in Pa s (above 0). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid. **Example:** `ReynoldsNumber(1.2, 50, 2, 1.8e-05)` gives 6666666.66667. **Method:** the Rust function `reynolds_number`, translated.

### `ReynoldsPerLength`
**In plain words:** Gives the Reynolds number for one metre of length from the Mach number, the static pressure, the static temperature and the dynamic viscosity.
**Call:** `aerobasic.ReynoldsPerLength(0.8, 95000, 260, 1.8e-05)` **Inputs:** Mach number (no unit, 0 or more); static_pressure in Pa (above 0); temperature in K (above 0); mu in Pa s (above 0). All inputs must be finite numbers. **Result:** one number in 1/m. **Errors:** the error names the input that is not valid. **Example:** `ReynoldsPerLength(0.8, 95000, 260, 1.8e-05)` gives 18286783.8478. **Method:** the Rust function `reynolds_per_length`, translated.


## Airspeed at a standard altitude

These functions take a geopotential altitude in m (-5000 to 84852) and read the pressure and temperature from `StandardAtmosphere`. Each function also accepts `float32`.

### `ImpactPressureAtAltitude`
**In plain words:** Gives the impact pressure from the Mach number and a standard altitude.
**Call:** `aerobasic.ImpactPressureAtAltitude(0.8, 5000)` **Inputs:** Mach number (no unit, 0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `ImpactPressureAtAltitude(0.8, 5000)` gives 28324.8012288. **Method:** the Rust function `impact_pressure_at_altitude`, translated.

### `CasFromMachAtAltitude`
**In plain words:** Gives the calibrated airspeed from the Mach number and a standard altitude.
**Call:** `aerobasic.CasFromMachAtAltitude(0.8, 5000)` **Inputs:** Mach number (no unit, 0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `CasFromMachAtAltitude(0.8, 5000)` gives 205.545941247. **Method:** the Rust function `cas_from_mach_at_altitude`, translated.

### `MachFromCasAtAltitude`
**In plain words:** Gives the Mach number from the calibrated airspeed and a standard altitude.
**Call:** `aerobasic.MachFromCasAtAltitude(200, 5000)` **Inputs:** cas in m/s (0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in no unit. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `MachFromCasAtAltitude(200, 5000)` gives 0.779594017561. **Method:** the Rust function `mach_from_cas_at_altitude`, translated.

### `TasFromMachAtAltitude`
**In plain words:** Gives the true airspeed from the Mach number and a standard altitude.
**Call:** `aerobasic.TasFromMachAtAltitude(0.8, 5000)` **Inputs:** Mach number (no unit, 0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `TasFromMachAtAltitude(0.8, 5000)` gives 256.423605798. **Method:** the Rust function `tas_from_mach_at_altitude`, translated.

### `TasFromCasAtAltitude`
**In plain words:** Gives the true airspeed from the calibrated airspeed and a standard altitude.
**Call:** `aerobasic.TasFromCasAtAltitude(200, 5000)` **Inputs:** cas in m/s (0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `TasFromCasAtAltitude(200, 5000)` gives 249.882886302. **Method:** the Rust function `tas_from_cas_at_altitude`, translated.

### `CasFromTasAtAltitude`
**In plain words:** Gives the calibrated airspeed from the true airspeed and a standard altitude.
**Call:** `aerobasic.CasFromTasAtAltitude(250, 5000)` **Inputs:** tas in m/s (0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `CasFromTasAtAltitude(250, 5000)` gives 200.099119369. **Method:** the Rust function `cas_from_tas_at_altitude`, translated.

### `EasFromCasAtAltitude`
**In plain words:** Gives the equivalent airspeed from the calibrated airspeed and a standard altitude.
**Call:** `aerobasic.EasFromCasAtAltitude(200, 5000)` **Inputs:** cas in m/s (0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in m/s. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `EasFromCasAtAltitude(200, 5000)` gives 193.705324005. **Method:** the Rust function `eas_from_cas_at_altitude`, translated.

### `DynamicPressureAtAltitude`
**In plain words:** Gives the dynamic pressure from the Mach number and a standard altitude.
**Call:** `aerobasic.DynamicPressureAtAltitude(0.8, 5000)` **Inputs:** Mach number (no unit, 0 or more); altitude in m (-5000 to 84852). All inputs must be finite numbers. **Result:** one number in Pa. **Errors:** the error names the input that is not valid; an altitude out of range is named `h`. **Example:** `DynamicPressureAtAltitude(0.8, 5000)` gives 24200.9206225. **Method:** the Rust function `dynamic_pressure_at_altitude`, translated.

