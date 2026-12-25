# Airspeed conversions and viscosity (modules `airspeed` and `viscosity`)

Task AERO-AIRSPEED-CONVERSIONS-AND-VISCOSITY-RS. Later tasks for other languages read the signatures here.

## Signatures (Rust, `T` is `f32` or `f64`; every function gives `Result<T, Error>` unless noted)

Module `airspeed`:

```rust
pub fn impact_pressure(mach, static_pressure)                 // qc, Pa; both branches
pub fn impact_pressure_gamma(mach, static_pressure, gamma)
pub fn mach_from_impact_pressure(qc, static_pressure)         // closed form to qc/P = 0.8929291587378538, else bisection on [1, 10]
pub fn mach_from_impact_pressure_gamma(qc, static_pressure, gamma)
pub fn cas_from_mach(mach, static_pressure)                   // m/s
pub fn mach_from_cas(cas, static_pressure)
pub fn tas_from_mach(mach, temperature)                       // M sqrt(g R T)
pub fn mach_from_tas(tas, temperature)
pub fn cas_from_tas(tas, static_pressure, temperature)
pub fn tas_from_cas(cas, static_pressure, temperature)
pub fn eas_from_mach(mach, static_pressure)                   // a0 M sqrt(P/P0)
pub fn eas_from_tas(tas, density)
pub fn tas_from_eas(eas, density)
pub fn eas_from_cas(cas, static_pressure)
pub fn dynamic_pressure(mach, static_pressure)                // (g/2) P M^2
pub fn dynamic_pressure_gamma(mach, static_pressure, gamma)
pub fn dynamic_pressure_from_tas(tas, density)                // rho V^2 / 2
pub fn compressibility_ratio(mach)                            // qc/q, 1 at Mach 0
pub fn total_temperature(static_temperature, mach, recovery_factor)
pub fn static_temperature(total_temperature, mach, recovery_factor)
pub fn knots_to_ms(knots)                                     // 1852/3600
pub fn feet_to_m(feet)                                        // 0.3048
pub fn impact_pressure_at_altitude(mach, altitude)            // and cas_from_mach_, mach_from_cas_, tas_from_mach_,
                                                              // tas_from_cas_, cas_from_tas_, eas_from_cas_,
                                                              // dynamic_pressure_ + _at_altitude
pub fn mach_from_impact_pressure_u(qc: Measured<T>, static_pressure: Measured<T>) -> Result<Uncertain<T>, UncertainError>
pub fn cas_from_mach_u(mach, static_pressure)                 // Measured inputs
pub fn tas_from_cas_u(cas, static_pressure, temperature)
pub fn total_temperature_u(static_temperature, mach, recovery_factor)
```

Module `viscosity`: `sutherland_viscosity(t, mu_ref, t_ref, s)`, `kinematic_viscosity(mu, density)`,
`reynolds_number(density, speed, length, mu)`, `reynolds_per_length(mach, static_pressure, temperature, mu)`.

Units: Pa, K, m/s, kg/m^3, m, Pa s; Mach and ratios have no unit. Errors: pressure, temperature, density,
length, viscosity <= 0; Mach, qc, speeds < 0; gamma <= 1; recovery factor outside 0 to 1; a Mach number
above 10 in the inverse of the impact pressure (`InvalidInput` naming `qc`, `cas` or `mach`).
The constants `P0`, `T0`, `g` and `R` are the ones of `atmosphere` (made `pub(crate)`; no value was changed):
`a0 = sqrt(g R T0)` with `R = 8.31432/0.0289644`.

## Notes on the task text

- Draft specs of `docs/sverif/proposed/` name none of these functions; no draft was moved.
- The check CAS = 146.984325607764 m/s of the task text uses `R = 287.05287`; the atmosphere constants give
  `R = 287.05307...` and `a0 = 340.29411`, so a speed in m/s differs by a relative 3.5e-7. The speed ratios agree to 1e-12
  (`tests/airspeed.rs` checks the ratios to 1e-12 and the speeds to 1e-6). No constant was defined a second time.
- Qualification: the task text says an implicit CAS form above `a0`. The code uses the equivalent definition
  (the Mach number that gives the same `qc` at `P0`), which holds on both sides of `a0`; at Mach 2 it gives CAS = 2 a0.
- The derivative of M with respect to qc is continuous at M = 1 (tested through `mach_from_impact_pressure_u`).

## Measured accuracy

All work is done in `f64` through `libm`; `f32` results are the rounded `f64` results. Against the mpmath
values (50 digits, `tools/oracle/gen_airspeed.py`, 80 cases, about 1360 rows) every function agrees to a
relative 1e-12 (bound of `tests/airspeed.rs`). The round trips Mach to CAS to Mach and TAS to CAS to TAS agree to 1e-12.

## Left out, with the reason

- `air_viscosity(t)` with fixed constants: the atmosphere task left no cited source for the constants in
  `docs/sources/` or in its spec; the constants are not written from memory. Use `sutherland_viscosity`
  with constants of your source.
- `_gamma` forms of `tas_from_mach`, `total_temperature` and the CAS functions: CAS is defined with air at
  sea level; the others have `g` as one factor and are left to a later task.
- `_propagate` forms (gradient output) and `_f32` names: the generic `T: Float` serves `f32`; the four `_u`
  forms have analytic slopes, the other functions have a first-order rule that is a one-line product
  (for example `d(TAS)/d(M) = sqrt(g R T)`) and were left for a later task.
- `capi/` and the language folders: task AERO-AIRSPEED-AND-VISCOSITY-C-BINDINGS did C, C# and MATLAB/Octave (see below);
  the other languages are separate tasks.

## Languages

Task AERO-AIRSPEED-AND-VISCOSITY-C-BINDINGS. These languages have every function of the list above now:
Rust, C (`capi/`, `rm_aerobasic_` names, `double` and `_f32`), C# (`csharp/`, class `Aero`), Go (`go/`, generic functions such as `ImpactPressure`; described in `docs/go.md`), Ada (`ada/`, generic packages `Airspeed` and `Viscosity`; described in `docs/ada.md`) and MATLAB and Octave
(`matlab/`, package `ricemath.aerobasic`). The `_u` forms with `Measured` inputs are Rust only, as in the
other modules. Go and Ada do not have the `_at_altitude` forms and the `_u` forms. JavaScript (`wasm/`, function numbers 41 to 74; described in `wasm/js/README.md`) and the Excel add-in (`excel/`, with an optional unit text `kt`, `m/s`, `km/h` or `mph` for speeds; described in `docs/excel.md`) have every listed function except the `_u` forms. Go, Ada, JavaScript and Excel have the functions now. These languages do not have the functions yet: Java, Python, Perl, R, Fortran and COBOL. The Excel XLL (`excel-xll/`) has the 40 plain functions that the C header lists (`harness.c` replays `tests/fixtures/airspeed.tsv`); it has no `_U` form for them, because the C library has none.
Each has its own later task. The C, C# and MATLAB/Octave tests replay `tests/fixtures/airspeed.tsv`.
