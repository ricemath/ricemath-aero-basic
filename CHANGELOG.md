# Changelog

All notable changes for users of ricemath-aero-basic. Each release has its own header with its date.

## 0.1.2 (2026-12-14, Rust and Python)

- New pages. Each function has a section in plain words with its inputs, its result, its errors and an example: `docs/pages/functions.md`.
- Rust: new batch functions `naca4_thickness_batch`, `naca4_camber_batch` and `elliptic_wing_batch`. Each one computes its function for many inputs in one call. Each result has the same bits as the function for one input, or its error.
- Rust: if a slice has the wrong length, a batch call gives `BatchError` and writes nothing. `batch_kernel` gives the name of the code that the batch functions use.
- Rust: the opt-in feature `simd` lets the batch functions use AVX2 or NEON processor steps. The default build does not use it and has no unsafe code.
- Python: no change to the functions or their results.
- A page `docs/pages/under-construction.md` for the languages that have no package yet.

## 0.1.1 (2026-12-08 on crates.io, Rust)

- Python package `pyrmathaerobasic` 0.1.1, on PyPI since 2026-12-13. It has a native pyo3 module and a
  ctypes layer, and works with Python 3.11 and later (abi3 wheels).
- C library: 39 functions, with a header, and a document `docs/c-api.md` that has a worked example. It is
  in this repository only, in no package registry. Build it from a checkout.
- WebAssembly module of 18 functions with a JavaScript wrapper, and a document `docs/wasm.md` with a
  worked example. The npm package `@ricemath/aero-basic` 0.1.0 is on npm since 2026-12-10.
- The version of the Rust crate is 0.1.1.

## 0.1.0 (2026-12-07)

- First release of the Rust crate `ricemath-aero-basic` on crates.io.
- Airfoil shapes: `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max` and
  `TrailingEdge` for the NACA 4-digit family; `naca5_constants`, `naca5_camber` and `naca5_surface`
  for the NACA 5-digit family; `naca4_nodes` for panel nodes.
- Thin airfoil theory: `thin_naca4` and `thin_naca4_fourier`.
- Joukowski airfoil: `joukowski_point`, `joukowski_lift` and `joukowski_cp`.
- Panel method: `hess_smith`.
- Finite wings: `lifting_line`, `elliptic_wing` and `vlm`.
- Linear equations: `solve_dense`, a dense solver that works in a buffer that you give it.
- Every function works with `f32` and `f64`, and the crate works without the standard library
  (`no_std`).
- Every function returns an `Error` for a wrong input. It never panics.
- A validation report, `docs/validation-report.json`, with the largest error of each function.
