// Package aerobasic provides airfoil geometry and classical potential-flow
// methods for incompressible, inviscid aerodynamics. It ports the Rust crate
// ricemath-aero-basic in this repository. Lengths use chord units for airfoils
// or span units for wings; angles are radians and coefficients dimensionless.
package aerobasic

// Version is the library version shared with the Rust crate.
const Version = "0.1.1"

// Float permits either floating-point precision, including named types.
type Float interface{ ~float32 | ~float64 }
