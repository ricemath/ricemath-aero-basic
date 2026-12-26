# Standard atmosphere and Prandtl-Glauert (module `atmosphere`)

Task AERO-STANDARD-ATMOSPHERE-RS. Later tasks for other languages read the signatures here.

## Signatures (Rust, `T` is `f32` or `f64`)

```rust
pub fn standard_atmosphere<T: Float>(h: T) -> Result<[T; 4], Error>;   // [T K, P Pa, rho kg/m^3, a m/s]
pub fn geopotential_altitude<T: Float>(z: T, r0: T) -> Result<T, Error>;
pub fn geometric_altitude<T: Float>(h: T, r0: T) -> Result<T, Error>;   // inverse of the line above
pub fn pressure_altitude<T: Float>(p: T) -> Result<T, Error>;
pub fn density_altitude<T: Float>(rho: T) -> Result<T, Error>;
pub fn prandtl_glauert<T: Float>(value: T, mach: T) -> Result<T, Error>;
```

Units: m, K, Pa, kg/m^3, m/s; Mach and coefficients have no unit. Range of `h`: -5000 m to 84852 m
(geopotential); other altitudes are an `Error::InvalidInput`. `r0` is an argument (the standard uses
6356766 m; no copy of the report is in `docs/sources/`, so this number was not checked there).
`R = 8.31432 J/(mol K)` is the value of the 1976 standard, not the present CODATA value.
The layer constants (`H_b`, `L_b`) are in the module; the base pressures are computed, not typed.
Prandtl-Glauert is a linear theory for thin bodies below the critical Mach number; it does not hold near M = 1.

## Measured accuracy

All work is done in `f64` through `libm`; `f32` results are the rounded `f64` results.
Against the mpmath values (50 digits, `tools/oracle/gen_atmosphere.py`) in `tests/atmosphere.rs`:
`standard_atmosphere` agrees to a relative 1e-12 (bound of the test); the altitude inverses agree to
1e-7 m; `prandtl_glauert` and the altitude maps to a relative 1e-14. The seven check pressures of the
standard agree to their printed digits.

## Left out, with the reason

- `_u` and `_propagate` forms of the six functions: not written in this task. The first-order rule
  exists (for example `d(prandtl_glauert)/d(mach) = value M / (1 - M^2)^(3/2)`), but the uncertain
  machinery has a seam and warning rule for each function that did not fit the size of this task. A
  later task can add them.
- `_f32` variants: the generic `T: Float` form already serves `f32`.
- The geopotential-to-geometric radius check against the report: no copy in `docs/sources/`.
- Layers above 84852 m, humidity, and non-standard temperature offsets: outside the 1976 model of this task.

## Languages that have the six functions now

Task AERO-STANDARD-ATMOSPHERE-C-BINDINGS. Each function has a `double` and a `float` (`_f32`) export in
`capi/include/ricemath_aerobasic.h`. The plain call exists in these languages: C, C#, Java, Python (ctypes and
pyo3), Perl, MATLAB and Octave, R, and Fortran (`double` wrappers; tested here; the `_f32` C functions are public too).
Each test replays `tests/fixtures/atmosphere.tsv` with the bound of `tests/atmosphere.rs` and tests one invalid input.

Task AERO-STANDARD-ATMOSPHERE-NATIVE-PORTS: Go (`go/atmosphere.go`, a native port; `StandardAtmosphere` returns an
`Atmosphere` struct) and WebAssembly with JavaScript (function numbers 35 to 40; `wasm/tests/atmosphere.mjs`) have the
six functions now. Go replays `tests/fixtures/atmosphere.tsv` in place and tests one invalid input. The Excel add-in
(`excel/`) has them too (`STANDARD_ATMOSPHERE` and five more; the replay of `excel/tests/replay.test.ts` covers them through the
wasm results). Ada (`ada/`) does not have them yet: a dependent continuation task must add them.

The Excel XLL (`excel-xll/`) has the six functions now: `harness.c` replays `tests/fixtures/atmosphere.tsv` through them.

Not done yet, with the reason: COBOL (`cobol/`). Its tables and tests
did not fit in the time of the run; a dependent continuation task must add them. The tests of R, MATLAB,
Octave and Fortran were written but not run in this run; the gate runs them where the tools exist.
The six functions have no uncertain form in any language.
