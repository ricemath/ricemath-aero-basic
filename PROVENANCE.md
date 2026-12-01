# Provenance

Sources an agent may read for this repository. Add a row here first, after a licence check.

| Source | Version | Licence | May read | Use |
|---|---|---|---|---|
| mpmath | 1.4.1 | BSD-3-Clause | documentation | the oracle (routes O and S), imported by `tools/oracle/formulas.py` |
| numpy | 2.5.5 | BSD-3-Clause | documentation | the float64 and float32 mirror of the methods in the generator (tolerance factors); route X values (float64 formulas, complex arithmetic, `linalg.solve`) |
| scipy (`integrate.quad`, `optimize.brentq`) | 1.18.1 | BSD-3-Clause | documentation | route X values; called only, source not read |
| NACA Reports 460 and 537 (4-digit and 5-digit sections); Abbott and von Doenhoff, Theory of Wing Sections; Katz and Plotkin, Low-Speed Aerodynamics; Anderson, Fundamentals of Aerodynamics; Hess and Smith (panel method); Prandtl (lifting line); Falkner (vortex lattice) | as published | NACA reports: United States government, public domain; books and papers: cite, no text copied | text | the methods; not read for the seed (`read: none`), not on the machine of the seed session |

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
