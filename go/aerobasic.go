package aerobasic

// Version is the version of the ported crate.
const Version = "0.1.2"

// Float is the set of float types that the functions accept, as the Float
// trait of the Rust crate.
type Float interface{ ~float32 | ~float64 }
