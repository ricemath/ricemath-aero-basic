# Changelog

## Unreleased

- Repository seeded (gate with lint standard v1, rules, licences, plan).
- Shared API: the sealed `Float` trait (f32, f64, libm), `Error`, a private bisection solver, and
  `solve_dense`, a dense linear solve in a caller buffer.
- `naca4_thickness`, `naca4_camber`, `naca4_surface`, `naca4_thickness_max` and `TrailingEdge`: the
  NACA 4-digit geometry, with unit tests and the replay of every fixture row (f64 and f32).
- Stub modules and specs for thin-airfoil theory, the NACA 5-digit mean line, the Joukowski airfoil,
  the Hess-Smith panel method, panel nodes, lifting-line theory and the vortex lattice; fixtures for all
  of them from an mpmath oracle, an independent mpmath route and numpy and scipy values; fixture, spec
  and lint checks in the gate.
