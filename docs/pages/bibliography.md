# Bibliography

**Languages:** [Rust](https://github.com/ricemath/ricemath-aero-basic/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-aero-basic/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-aero-basic/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-aero-basic/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-aero-basic/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-aero-basic/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-aero-basic/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-aero-basic/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-aero-basic/blob/main/cobol/README.md)

Each public function lists where its method comes from and how it works inside. A gap stays visible until it is closed.

Public functions: 128. Complete: 24. In the gap list: 104. The method of each function is in `docs/methods/`.

## Summary of airfoil data

- Key: `abbott1945`; kind: report; authors: Abbott, I. H., von Doenhoff, A. E., Stivers, L. S.; year: 1945.
- Checked: docs/sources/naca-report-824.pdf was fetched 2026-12-22; no text of it was read.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca6_mean_line`, `naca6_mean_line_g_h`.

## Theory of Wing Sections

- Key: `abbott1949`; kind: book; authors: Abbott, I. H., von Doenhoff, A. E.; year: 1949.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca4_camber`, `naca4_thickness`, `naca5_camber`, `naca5_constants`.

## Fundamentals of Aerodynamics

- Key: `anderson-aero`; kind: book; authors: Anderson, J. D.; year: unknown.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `elliptic_wing`, `lifting_line`.

## NACA Report 460, the NACA 4-digit sections (full title not read)

- Key: `jacobs1933`; kind: report; authors: Jacobs, E. N., Ward, K. E., Pinkerton, R. M.; year: 1933.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `naca4_camber`, `naca4_thickness`.

## Tests of related airfoils with the maximum camber far forward (as named in PROVENANCE.md)

- Key: `jacobs1935`; kind: report; authors: Jacobs, E. N., Pinkerton, R. M.; year: 1935.
- Checked: docs/sources/naca-report-537.pdf, 2026-12-22.
- What was read: The author of the code read this work (see the locator of each function).
- Functions that use it: `naca5_camber`, `naca5_constants`, `naca5_reflex_camber`, `naca5_reflex_constants`.

## the conformal map of a circle to an airfoil (exact title not known)

- Key: `joukowski1910`; kind: paper; authors: Joukowski, N. E.; year: 1910.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `joukowski_cp`, `joukowski_lift`, `joukowski_point`.

## Low-Speed Aerodynamics

- Key: `katz-plotkin`; kind: book; authors: Katz, J., Plotkin, A.; year: unknown.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `joukowski_cp`, `joukowski_lift`, `joukowski_point`.

## Computer program to obtain ordinates for NACA airfoils

- Key: `ladson1996`; kind: report; authors: Ladson, C. L., Brooks, C. W., Hill, A. S., Hicks, R. M.; year: 1996.
- Checked: docs/sources/nasa-tm-4741.pdf, 2026-12-22.
- What was read: The author of the code read this work (see the locator of each function).
- Functions that use it: `naca5_reflex_camber`, `naca5_reflex_constants`, `naca6_mean_line`, `naca6_mean_line_g_h`.

## Tragflügeltheorie

- Key: `prandtl1918`; kind: paper; authors: Prandtl, L.; year: 1918.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: `elliptic_wing`, `lifting_line`, `lifting_line_general`, `lifting_line_nonlinear`.

## The task text that asked for the airspeed and atmosphere functions (it quoted two Wikipedia articles)

- Key: `task-text-2026-12-24`; kind: web; authors: unknown; year: 2026.
- Checked: no.
- What was read: No text of this work was read. The entry only records that the method is attributed to it.
- Functions that use it: none.

## U.S. Standard Atmosphere, 1976

- Key: `ussa1976`; kind: report; authors: NOAA, NASA, USAF; year: 1976.
- Checked: no.
- What was read: Not read itself. It was known only through: unknown (2026). No locator was checked.
- Functions that use it: `density_altitude`, `pressure_altitude`, `standard_atmosphere`.

## Impact pressure; Calibrated airspeed

- Key: `wiki-pitot-2026`; kind: web; authors: Wikipedia contributors; year: 2026.
- Checked: no.
- What was read: Not read itself. It was known only through: unknown (2026). No locator was checked.
- Functions that use it: `cas_from_mach`, `cas_from_tas`, `compressibility_ratio`, `eas_from_cas`, `impact_pressure_gamma`, `mach_from_cas`, `mach_from_impact_pressure_gamma`, `tas_from_cas`.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-aero-basic/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
