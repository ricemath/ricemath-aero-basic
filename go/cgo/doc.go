// Package aerobasiccgo gives the Rust results of ricemath-aero-basic to Go
// through the C library of capi/.
//
// The pure Go package aerobasic is the default: it needs no C compiler and no
// Rust build. Use this package only when a program needs the exact results of
// the Rust code. It needs cgo, a C compiler, and the static library
// target/release/libricemath_aero_basic_capi.a, which
// "cargo build --release -p ricemath-aero-basic-capi" builds. With
// CGO_ENABLED=0 the package has no functions, only this comment.
//
// Every function of package aerobasic has a function here with the same name
// and the same arguments for float64, and with the suffix F32 for float32.
// That is 18 functions, each in two forms. The header has these 18 numeric C
// functions with their _f32 forms, and 3 helper functions that this package
// does not wrap.
// No function of package aerobasic stays without a C function.
// The functions are SolveDense, Naca4Thickness, Naca4Camber, Naca4Surface,
// Naca4ThicknessMax, JoukowskiPoint, JoukowskiLift, JoukowskiCp, LiftingLine,
// EllipticWing, Naca5Constants, Naca5Camber, Naca5Surface, Naca4Nodes,
// HessSmith, ThinNaca4, ThinNaca4Fourier and Vlm.
//
// An error from the C library is mapped to the error types of package
// aerobasic, with the fields of the error record: *aerobasic.InvalidInputError,
// *aerobasic.NotFiniteError, *aerobasic.NotConvergedError and
// *aerobasic.SingularError. A null pointer, a panic or an unknown error gives
// an error that names the status. The types TrailingEdge and its constants
// come from package aerobasic.
package aerobasiccgo
