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
| 9 | cgo package | planned |

## Use

The module path is `github.com/ricemath/ricemath-aero-basic/go`. The package is `aerobasic`. It needs Go 1.24 or newer and uses the standard library only.

The package is not published. Use it from a clone with a `replace` line in your `go.mod`:

```text
require github.com/ricemath/ricemath-aero-basic/go v0.0.0
replace github.com/ricemath/ricemath-aero-basic/go => ../ricemath-aero-basic/go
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
- cross builds for linux/arm64, darwin/arm64, windows/amd64, js/wasm and big-endian linux/s390x

`TestDocsGoHoldsTheExample` keeps the example below equal to `go/example_test.go`.

## Example

```go
a := []float64{2, 1, 5, 1, 3, 10}
_ = aero.SolveDense(a, 2)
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
