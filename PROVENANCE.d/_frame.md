# Provenance

Sources an agent may read for this repository. Add a row here first, after a licence check.

| Source | Version | Licence | May read | Use |
|---|---|---|---|---|
| mpmath | 1.4.1 | BSD-3-Clause | documentation | the oracle (routes O and S), imported by `tools/oracle/formulas.py` |
| numpy | 2.5.5 | BSD-3-Clause | documentation | the float64 and float32 mirror of the methods in the generator (tolerance factors); route X values (float64 formulas, complex arithmetic, `linalg.solve`) |
| scipy (`integrate.quad`, `optimize.brentq`) | 1.18.1 | BSD-3-Clause | documentation | route X values; called only, source not read |
| NACA Reports 460 and 537 (4-digit and 5-digit sections); Abbott and von Doenhoff, Theory of Wing Sections; Katz and Plotkin, Low-Speed Aerodynamics; Anderson, Fundamentals of Aerodynamics; Hess and Smith (panel method); Prandtl (lifting line); Falkner (vortex lattice) | as published | NACA reports: United States government, public domain; books and papers: cite, no text copied | text | the methods; not read for the seed (`read: none`), not on the machine of the seed session |
<!-- parts -->

The Rust code is written new from the mathematics: the NACA 4-digit thickness polynomial and mean line,
the thin-airfoil integrals of the mean-line slope (closed forms derived in the seed session and checked
against `mpmath.quad`), the defining conditions of the 5-digit mean line (zero slope at `p`, the ideal
lift coefficient), the Joukowski map with the Kutta condition, the source and vortex panel influences
(derived from the line integrals and checked against the complex logarithm form), the monoplane equation
of the lifting line, and the Biot-Savart law of straight and semi-infinite vortex segments (checked
against `mpmath.quad`). Each relation was checked by an independent mpmath route before it was written in
a stub (largest difference 2.7e-58 of the scale over 1119 values per fixture file).

The oracle Python environment (mpmath 1.4.1, numpy 2.5.5, scipy 1.18.1) is the owner-approved oracle
environment of 2026-11-30. Its packages were called for values only; their source was not read to write
the Rust code. The other packages of that environment (fluids, ht, gsw, acoustics, miepython) were not
used: none of them has airfoil, panel or vortex-lattice functions (the standard atmosphere of `fluids` is
not in scope, `PLAN.md` adjustment 1). There is no independent aerodynamics package in that environment
(AeroSandbox is not installed): route X is numpy and scipy of the printed formulas only.

AeroSandbox (MIT), XFOIL (GPL), AVL (GPL), XFLR5: no code of them was read or copied for this repository.

Do not read (owner rule, see `AGENTS.md`): Numerical Recipes (any edition, also its code), GSL and any other
GPL or LGPL code (XFOIL and AVL among them). Their existence may be named; their text and code may not be
read or copied.

Statement: the authors did not read, translate or run the source or tests of any LGPL or GPL library, of
Numerical Recipes or of an aerodynamics program while writing this repository. Nothing was downloaded.

## Recorded method attributions

The [specifications](spec/) record these method citations with `read: none` and `locator: missing`.
No source text was read. These are the recorded attributions.

| Source | Method or quantity | Read | Locator |
|---|---|---|---|
| Jacobs, Ward and Pinkerton, NACA Report 460 (1933) | NACA 4-digit sections and panel nodes | none | missing |
| Jacobs and Pinkerton, NACA Report 537 (1935) | NACA 5-digit standard mean lines | none | missing |
| Abbott and von Doenhoff, *Theory of Wing Sections* | NACA geometry and thin-airfoil theory | none | missing |
| Katz and Plotkin, *Low-Speed Aerodynamics* | Joukowski flow, panels and vortex lattice | none | missing |
| Anderson, *Fundamentals of Aerodynamics* | Thin-airfoil and lifting-line theory | none | missing |
| Joukowski, conformal map of a circle to an airfoil | Joukowski airfoil | none | missing |
| Hess and Smith, source panel method | Hess-Smith panels | none | missing |
| Prandtl, lifting-line theory | Finite-wing lift and induced drag | none | missing |
| Falkner, vortex-lattice method | Horseshoe vortex lattice | none | missing |

The specs also record mpmath 1.4.1, numpy 2.5.5 and scipy 1.18.1 (BSD-3-Clause) with `read: none`.
Their locators say "values only, called with source not read".
They supply reference values. They are not library dependencies.
See [PROVENANCE.md](PROVENANCE.md) and [NOTICE](NOTICE) for the source and licence records.

## Detailed Rust validation results

[The validation report](docs/validation-report.json) covers 18 functions for `f64` and `f32`.
Each type has 1,448 fixture rows: 79 error rows and 1,109 rows with route X values.

- Route O evaluates the stated formulas or discrete equations with mpmath at 60 digits.
- Route S checks them independently with mpmath during fixture generation.
- Route X uses numpy/scipy float64 as a coarse check.
- Route P tests properties such as symmetry, linearity and limit cases in the Rust tests.

The `worst` value of the report is the largest absolute route O error divided by `eps * scale`.
Each fixture row supplies its own bound `k * eps * scale`, as [the replay helper](tests/common/mod.rs) defines.
These checks measure agreement with the mathematical models.
They do not measure agreement with measured airfoil data, and they are not a uniform accuracy guarantee.
[The specifications](spec/) give the routes of each method.

| Function | Returns (units) | Main inputs (units) | Note | Stated range | Worst O error f64 / f32 |
|---|---|---|---|---|---|
| `naca4_thickness` | Half thickness `yt` (chord) | Thickness ratio `t` (1), `x` (chord), trailing edge | NACA 4-digit thickness polynomial; double `yt` for full thickness. | `t` in (0, 1], `x` in [0, 1] | 3.060e0 / 1.185e-1 |
| `naca4_camber` | `[yc, slope]` (chord, 1) | Maximum camber `m`, its position `p`, `x` (chord) | Piecewise NACA 4-digit mean line. | `m` in [0, 0.5], `p` in [0, 1) | 9.375e-1 / 1.229e0 |
| `naca4_surface` | `[xu, yu, xl, yl]` (chord) | `m`, `p`, `t` (1), `x` (chord), trailing edge | Thickness measured normal to the mean line. | `m`, `p`, `t`, `x` as above | 5.000e-1 / 4.157e-1 |
| `naca4_thickness_max` | `[x, yt]` (chord) | `t` (1), trailing edge | Bisection of the thickness derivative; returns half thickness. | `t` in (0, 1] | 1.669e0 / 1.239e0 |
| `solve_dense` | `()`; solution in the matrix's last column (caller units) | Mutable row-major augmented matrix `a` (caller units), dimension `n` (count) | Gaussian elimination with partial pivoting overwrites `a`. | `n >= 1`, finite; zero pivot gives `Singular` | 2.499e1 / 9.397e1 |
| `thin_naca4` | `[alpha_l0, cl, cm_le, cm_c4]` (rad, 1, 1, 1) | `m`, `p` (1), incidence `alpha` (rad) | Thin-airfoil theory; moments about leading edge and quarter chord. | `m`, `p` as the mean line | 3.188e1 / 1.700e2 |
| `thin_naca4_fourier` | Camber-slope coefficient `A_n` (1) | `m`, `p` (1), order `n` (count) | Fourier orders start at 1; independent of incidence. | `n` in 1..=100000 | 3.935e1 / 4.621e-1 |
| `naca5_constants` | `[m, k1]` (1, 1) | Design lift `design_cl` (1), maximum-camber position `p` (chord) | Standard, non-reflexed mean line; constants solved from defining conditions. | `design_cl` in (0, 2], `p` in [0.05, 0.4] | 1.030e2 / 5.616e1 |
| `naca5_camber` | `[yc, slope]` (chord, 1) | `design_cl` (1), `p`, `x` (chord) | Uses computed constants rather than a printed table. | as above | 1.056e2 / 5.561e1 |
| `naca5_surface` | `[xu, yu, xl, yl]` (chord) | `design_cl`, `t` (1), `p`, `x` (chord), trailing edge | Standard 5-digit mean line with 4-digit thickness. | `design_cl`, `p` as above; `t` in (0, 1], `x` in [0, 1] | 2.627e-1 / 4.437e-1 |
| `joukowski_point` | `[x, y]` (map length) | Circle offsets `mux`, `muy` (map length), `theta` (rad) | Maps a circle centred at `(-mux, muy)` through `zeta = 1`. | `mux`, `muy` in [0, 0.5] | 2.000e0 / 1.610e0 |
| `joukowski_lift` | `[cl, chord, gamma]` (1, map length, map length × unit speed) | `mux`, `muy` (map length), `alpha` (rad) | Kutta condition; clockwise circulation `gamma`. | as above | 4.976e0 / 3.568e0 |
| `joukowski_cp` | Surface `cp` (1) | `mux`, `muy` (map length), `alpha`, `theta` (rad) | Exact potential flow; no limiting value at the trailing-edge singularity. | as above | 3.312e1 / 1.760e1 |
| `hess_smith` | `[cl_circulation, cl_pressure, cm_origin]` (1); writes `cp` (1) | Clockwise nodes (chord), `alpha` (rad), mutable `work`, `cp` buffers | Constant sources and one vortex strength; moment about coordinate origin, positive nose up. | 4 or more finite nodes | 2.992e1 / 1.929e1 |
| `naca4_nodes` | `()`; writes `[x, y]` nodes (chord) | `m`, `p`, `t` (1), trailing edge, mutable `out` | Cosine spacing, lower trailing edge to leading edge to upper trailing edge. | `out.len() - 1` even, 4..=100000 | 5.000e-1 / 6.951e-1 |
| `lifting_line` | `[CL, CDi, e]` (1) | Aspect ratio, taper (1), `alpha_root`, washout (rad), section slope `a0` (rad⁻¹), `n`, `work` | Prandtl theory for an unswept symmetric trapezoidal wing; `e` is span efficiency. | taper in [0, 10], `n` in 1..=500 | 2.054e0 / 1.505e0 |
| `elliptic_wing` | `[CL, CDi]` (1) | Aspect ratio (1), `a0` (rad⁻¹), `alpha` (rad) | Closed form for an elliptic wing. | aspect ratio > 0 | 1.194e0 / 7.998e-1 |
| `vlm` | `[CL, CDi]` (1) | Aspect ratio, taper (1), leading-edge sweep, `alpha` (rad), `n`, `work` | Falkner vortex-lattice method: flat wing, one chordwise row, equal-width strips and planar wake. | `\|sweep\| <= 1.4`, `n` even in 2..=500 | 3.327e0 / 6.323e0 |

| Microsoft Excel C API reference (public documentation on Microsoft Learn) | Used for interoperability facts only (XLOPER12 type layout, xltype* and xlf*/xlc* constants, Excel12/Excel12v and xlAutoOpen/xlAutoClose/xlAutoFree12 signatures, calling convention). No documentation text, SDK header (xlcall.h) or sample code is copied; the Excel XLL SDK files are not used. Owner-approved 2026-12-04. | read: none |

## x38 boundary-layer oracle (PROPOSED for owner approval; not approved by this entry)

Generator: `tools/oracle/x38_boundary_layer.py` (mpmath, 50 digits; it does not import or call the Rust
crate). Fixture: `tests/fixtures/x38_boundary_layer.tsv`, sha256
`1bc502832515daef9f5786aaecce3269a52d3f1c065b9dd1a3f71ef6c71598dd`. Each value is computed from the
published fit named below. The sources were not read in this session (offline), so no table or equation
number is written: each locator is `missing, not read` and the owner must supply or approve it.

| Function | Source (author, year, title) | Table or equation |
|---|---|---|
| `thwaites_l_cb` | Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers (fit of Thwaites (1949) l(lambda)) | missing, not read |
| `head_h1_cb` | Cebeci and Bradshaw (1977), Momentum Transfer in Boundary Layers (fit of Head (1958), ARC R&M 3152) | missing, not read |
| `head_entrainment_f_cb` | Head (1958), Entrainment in the turbulent boundary layer, ARC R&M 3152 | missing, not read |
| `ludwieg_tillmann_cf` | Ludwieg and Tillmann (1949), Untersuchungen ueber die Wandschubspannung in turbulenten Reibungsschichten, Ing.-Arch. 17, 288-299 (NACA TM 1285) | missing, not read |

Thwaites (1949) tabulated l(lambda) values are not used: the table was not available.
| https://raw.githubusercontent.com/ricemath/ricemath-roots/15fc77b485c44db343662499f8178473234f911f/docs/ci-template.md | 2026-12-22 | fd27fba2d1f377fa133f9e04ce338f3efc3375f7e29fa2ee2d6e354e838ae625 | docs/sources/ci-template/ci-template.md |

## Full-span lifting-line extension

`lifting_line_general` and `lifting_line_nonlinear`: method is Fourier lifting-line collocation
and a damped fixed point; source is the derivation in `src/lifting_line_general.rs`;
locator: missing; read: none. No external text, aerodynamic code, fitted constants or data tables
were used. The factors 2 and 4 follow from the circulation normalization, dynamic pressure
and sine orthogonality, as shown in the module doc. Iteration controls are caller inputs.

`tools/oracle/gen_lifting_line_general.py` uses the already listed BSD-3-Clause mpmath,
numpy and scipy packages for reference values only (their source is not read). It solves
at 60 digits with LU / multidimensional Newton and checks with numpy / scipy roots.
Generated references and their generator/data hashes are under `tests/data/`.
| https://ntrs.nasa.gov/api/citations/19930091610/downloads/19930091610.pdf | 2026-12-22 | 7c2cf31a0923bcca36527eecdcb5a29928a1a3eb93399c0418b04b287396c1df | docs/sources/naca-report-537.pdf |
| https://ntrs.nasa.gov/api/citations/19970008124/downloads/19970008124.pdf | 2026-12-22 | e54cefc611505a3821898b49e941b3631f24f605f5b0359e08b972599d8e585a | docs/sources/nasa-tm-4741.pdf |
| https://ntrs.nasa.gov/api/citations/19930090976/downloads/19930090976.pdf | 2026-12-22 | 9f27283b704821192fc9dba4ed625f62002903b5127bc869cd04ac0a5cc54efd | docs/sources/naca-report-824.pdf |

Read 2026-12-26 (AERO-BIBLIOGRAPHY-PLACES-FROM-THE-DOCUMENT): docs/sources/naca-report-537.pdf, address https://ntrs.nasa.gov/api/citations/19930091610/downloads/19930091610.pdf, sha256 7c2cf31a0923bcca36527eecdcb5a29928a1a3eb93399c0418b04b287396c1df (checked with sha256sum). Text read with pdftotext: p. 521 simple mean line equations (used for naca5_camber, same as the code); p. 522 Table I of m and k1 (its OCR was not clean, so naca5_constants stays a gap). The PDF is not in git (task AERO-LAST-POINTS-OF-THE-LIBRARY-RULES); the link and the sha256 in this register identify it.

### Sources of AERO-NACA-FAMILIES-RS (read 2026-12-22)

| Title | Address | Date | sha256 | Terms | What is used |
|---|---|---|---|---|---|
| NACA Report 537, Jacobs and Pinkerton, tests of related airfoils with the maximum camber far forward | https://ntrs.nasa.gov/api/citations/19930091610/downloads/19930091610.pdf (docs/sources/naca-report-537.pdf) | 2026-12-22 | 7c2cf31a0923bcca36527eecdcb5a29928a1a3eb93399c0418b04b287396c1df | NASA record: work of the US Government, public use permitted | reflexed mean line equations, the ratio k2/k1 and Table I (m, k1) for 221 to 251; `read: direct` |
| NASA TM 4741, Ladson, Brooks, Hill and Hicks, computer program to obtain ordinates for NACA airfoils | https://ntrs.nasa.gov/api/citations/19970008124/downloads/19970008124.pdf (docs/sources/nasa-tm-4741.pdf) | 2026-12-22 | e54cefc611505a3821898b49e941b3631f24f605f5b0359e08b972599d8e585a | NASA record: work of the US Government, public use permitted | 3-digit reflex equations and constants table (check of Report 537), 6-series mean line equation with g and h; `read: direct` |
| NACA Report 824, Abbott, von Doenhoff and Stivers, summary of airfoil data | https://ntrs.nasa.gov/api/citations/19930090976/downloads/19930090976.pdf (docs/sources/naca-report-824.pdf) | 2026-12-22 | 9f27283b704821192fc9dba4ed625f62002903b5127bc869cd04ac0a5cc54efd | NASA record: work of the US Government, public use permitted | not used for a constant; 6-series thickness forms are left out (tables) |

The three PDFs are not in the published package (`Cargo.toml` `include` has no `docs/sources`).

## Standard atmosphere (module `atmosphere`)

Layer table and constants: the Wikipedia article "U.S. Standard Atmosphere" (read 2026-12-24), as given in the text of the task AERO-STANDARD-ATMOSPHERE-RS (`read: via`). The report itself (NOAA, 1976) was not read. The oracle `tools/oracle/gen_atmosphere.py` uses mpmath only and shares no code with the crate. No code of another library was read.

## Airspeed and viscosity (modules `airspeed` and `viscosity`)

Impact pressure, calibrated airspeed and the Rayleigh pitot formula: the Wikipedia articles "Impact pressure" and "Calibrated airspeed", and the law of Sutherland: the article "Temperature dependence of viscosity" (all read 2026-12-24), as given in the text of the task AERO-AIRSPEED-CONVERSIONS-AND-VISCOSITY-RS (`read: via`). The NASA and NACA primary reports were not read. Equivalent airspeed, dynamic pressure and total temperature are derived in the task text (`read: none`). The oracle `tools/oracle/gen_airspeed.py` uses mpmath only (values computed, source not read). No code of another library was read.
