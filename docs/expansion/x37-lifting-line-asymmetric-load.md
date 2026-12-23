# X37: lifting line asymmetric loading, sweep, nonlinear section curve

## Built in Rust

Both functions are exported through `ricemath_aero_basic::lifting_line_general`.

The straight, unswept trapezoidal wing now supports arbitrary station angles and all
Fourier terms. Both functions return dimensionless `[CL, CDi, Cl]` (lift, induced drag,
rolling moment). Existing `lifting_line` and `elliptic_wing` are unchanged.

```rust
pub fn lifting_line_general<T: Float>(
    aspect_ratio: T, taper: T, alpha: &[T], a0: T, work: &mut [T],
) -> Result<[T; 3], Error>

pub fn lifting_line_nonlinear<T: Float, F: FnMut(usize, T) -> T>(
    aspect_ratio: T, taper: T, alpha: &[T], section: F,
    iteration: [T; 2], max_steps: u32, work: &mut [T],
) -> Result<[T; 3], Error>
```

`n = alpha.len()` is in `1..=500`. Station `j` (zero based) is at
`theta = pi*(j+1)/(n+1)`, `y/b = -cos(theta)/2`. Angles are in radians.
The section callback takes `(station_index, effective_angle)` and returns dimensionless
section lift, so the caller can supply different curves or zero-lift offsets by station.
Linear `alpha` is relative to section zero lift. Aspect ratio is positive and finite;
tip/root taper is finite in `[0,10]`; linear section slope `a0` is finite and positive
per radian. Every station angle is finite.

Linear work length is at least `n*(n+1)`; nonlinear work length is at least `2*n`.
Only those prefixes are overwritten. Both methods allocate nothing, support `f32` and
`f64`, use the crate's `Float` math and work without `std`.

`iteration = [damping, tolerance]`: finite `0 < damping <= 1` and finite tolerance > 0.
The latter bounds the maximum absolute undamped station residual in `Gamma/(2*b*U)`.
The solver starts at zero. `max_steps > 0` counts residual evaluations, including the
initial state. Failure to meet tolerance gives `NotConverged { steps: max_steps }`.
A nonfinite callback result or intermediate gives `NotFinite`. Arbitrary curves are not
guaranteed to converge; the caller chooses damping and resolution. Convergence is tested
before updating, so tiny damping cannot cause false convergence. A successful zero-loaded
wing returns zeros (there is no undefined efficiency output).

Roll is `integral y dL/(q*S*b) = -pi*AR*A_2/4`: extra upward lift on the positive-y
half-span gives positive roll. Positive lift and induced drag follow the existing conventions.
The module doc derives the equations, including the rolling moment and discrete sine inverse,
without reading a source (method citation read: none, locator: missing).

Independent references: `tools/oracle/gen_lifting_line_general.py` solves the equations
with mpmath at 60 digits using LU and multidimensional Newton, and cross-checks with
numpy/scipy linear solves and roots. It shares no Rust code or fixed-point algorithm.
`tests/lifting_line_general.rs` replays linear and rational nonlinear curves in both types,
checks all bounded arguments, reflection, zero lift, station-dependent curves, work tails,
nonconvergence, and equivalence to the existing symmetric collocation. The existing fixtures
are retained byte for byte and replayed via `common::replay`.

## Left out, with the reason

- Sweep correction: excluded by this task; it requires a different induced-angle kernel.
- C ABI and other language bindings: excluded by this Rust task; later binding tasks can use
  the signatures and station, callback, workspace and error contracts above.
- Section data tables and viscous models: the section curve is entirely caller supplied.

Earlier expansion rows added no bindings because the Rust extension had not yet been built.

## Native and WebAssembly ports (2026-12-22)

Go and Ada now provide all functions of this note as native ports. WebAssembly/JavaScript and the Excel add-in provide `vlm_general` and `lifting_line_general`. The nonlinear section-callback solver is native-only: the import-free wasm ABI and worksheet calls have no callback channel. Existing plain solvers are unchanged. Reference files are replayed in place at the Rust test tolerances.

## C, Java and Python bindings

C, Java and both Python backends now provide `vlm_general`, `lifting_line_general` and `lifting_line_nonlinear` in double and single precision. Python returns a `WingMoment` named tuple; Java returns a `WingMoment` or `WingMomentF` record. Callback exceptions return to the caller after the solver has returned. MATLAB and Octave also provide the two noncallback functions in both precisions; their numeric MEX gateway has no section-function callback channel. The other language bindings remain continuation work.

MATLAB and Octave now also provide `lifting_line_nonlinear`: the section curve is a function handle called from the gateway, and an error in it is reported as `ricemath:aerobasic:callback`. COBOL does not yet have the expanded wing and NACA functions of this note.
