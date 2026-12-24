// Package aerobasic is a pure Go port of the Rust crate ricemath-aero-basic of
// this repository. It uses the Go standard library only. The units are those
// of src/lib.rs of the crate.
package aerobasic

// Version is the version of the ported crate.
const Version = "0.1.2"

// Float is the set of float types that the functions accept, as the Float
// trait of the Rust crate.
type Float interface{ ~float32 | ~float64 }
