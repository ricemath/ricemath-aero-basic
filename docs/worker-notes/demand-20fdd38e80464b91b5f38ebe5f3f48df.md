Plan: port src/solve.rs (bisect), naca4.rs, joukowski.rs to go/ with the order of operations of the Rust; port the Rust tests as Go tests.
Read the Rust sources and tests; writing go/solve.go, naca4.go, joukowski.go and their tests next, then run go test and tools/gate.sh.
