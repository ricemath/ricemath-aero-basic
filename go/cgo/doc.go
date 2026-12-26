// Package aerobasiccgo gives the Rust results of ricemath-aero-basic to Go
// through the C library of capi/. The pure Go package aerobasic is the default;
// use this package only when a program needs the exact Rust results.
//
// It needs cgo, a C compiler, the build tag ricemath_capi (go build -tags
// ricemath_capi, go test -tags ricemath_capi) and the static library
// target/release/libricemath_aero_basic_capi.a, which
// "cargo build --release -p ricemath-aero-basic-capi" builds in the repository,
// together with its header capi/include/ricemath_aerobasic.h. Without the tag, or
// with CGO_ENABLED=0, the package has only this comment, so go build ./... works
// in a copy of the go folder alone.
//
// All 18 functions of package aerobasic are here under the same name for
// float64 and with the suffix F32 for float32; no function stays pure Go only.
// An error of the C library maps to the error types of package aerobasic with
// the fields of the error record; a null pointer, a panic or an unknown error
// gives an error that names the status. TrailingEdge comes from package aerobasic.
package aerobasiccgo
