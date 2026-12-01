//! The Hess-Smith panel method: constant-strength source panels with one constant vortex
//! strength on all panels and the Kutta condition, for a closed airfoil given by its nodes.
//!
//! Status: planned. Row `HESS-SMITH-PANEL` writes this module and its test file
//! `tests/panel.rs`, and sets `status: implemented` in `spec/panel.yaml`. Nothing else is in
//! this file yet.
//!
//! Item to write (keep the signature exactly; the spec file holds the formula, the input
//! rules, the citations and the routes):
//!
//! ```text
//! pub fn hess_smith<T: Float>(nodes: &[[T; 2]], alpha: T, work: &mut [T], cp: &mut [T])
//!     -> Result<[T; 3], Error>          // [cl_circulation, cl_pressure, cm_origin]
//! ```
//!
//! `nodes` holds `n + 1` points (`n >= 3` panels): from the trailing edge along the lower
//! surface to the leading edge and along the upper surface back to the trailing edge
//! (clockwise; the first and the last node are the trailing edge, equal for a closed edge).
//! Panel `j` runs from node `j` to node `j + 1`: length `l`, tangent `t = (dx, dy) / l`,
//! normal `n = (-t.y, t.x)` (out of the body), control point at the midpoint. Free stream
//! `U = (cos alpha, sin alpha)`, speed 1. Unknowns: the source strengths `q_0..q_n-1` and the
//! vortex strength `g` (clockwise). The influence of panel `j` at the control point of panel
//! `i`: `r1 = mid_i - node_j`, `r2 = mid_i - node_j+1`, `lr = ln(|r1| / |r2|)`,
//! `beta = atan2(r1 x r2, r1 . r2)`; for `i == j`: `lr = 0`, `beta = pi`. Unit source:
//! local `(us, vs) = (lr, beta) / (2 pi)`, global `us * t_j + vs * n_j`; unit vortex: local
//! `(vs, -us)`, global `vs * t_j - us * n_j`. Rows `0..n`: the normal velocity at control
//! point `i` is 0. Row `n` (Kutta): the tangential velocities at the control points of panels
//! `0` and `n - 1` sum to 0. Operation order (the fixtures were measured with it):
//!
//! ```text
//! panel: dx, dy; l = hypot(dx, dy); t = (dx / l, dy / l); n = (-t.y, t.x); mid = ((x1 + x2) * 0.5, (y1 + y2) * 0.5)
//! 2 pi as (pi + pi); us = lr / 2pi; vs = beta / 2pi; V . w as v.x * w.x + v.y * w.y
//! row i < n: [Vs(i,j) . n_i for j]; then g column = sum over j ascending of Vv(i,j) . n_i
//!            (start 0); rhs = -(cos a * n_i.x + sin a * n_i.y)
//! row n:     [Vs(0,j) . t_0 + Vs(n-1,j) . t_n-1]; g column = sum of (Vv(0,j) . t_0 + Vv(n-1,j) . t_n-1);
//!            rhs = -((cos a * t_0.x + sin a * t_0.y) + (cos a * t_n-1.x + sin a * t_n-1.y))
//! solve: crate::solve_dense(&mut work[..(n + 1) * (n + 2)], n + 1)
//! vt_i = (cos a * t_i.x + sin a * t_i.y), then vt_i = vt_i + (q_j * (Vs(i,j) . t_i) + g * (Vv(i,j) . t_i))
//!        for j ascending; cp_i = 1 - vt_i * vt_i
//! chord = largest hypot(node - node_0) over the nodes (start 0); total = sum of l (ascending)
//! for each panel j ascending: px = -cp_j * n_j.x * l_j; py = -cp_j * n_j.y * l_j;
//!     fx += px; fy += py; mz += mid_j.x * py - mid_j.y * px
//! [(g + g) * total / chord, (cos a * fy - sin a * fx) / chord, -mz / (chord * chord)]
//! ```
//!
//! `cl_circulation` is the Kutta-Joukowski lift `2 g total / chord`; `cl_pressure` integrates
//! `cp`; `cm_origin` is the pitching moment about the point (0, 0) of the node coordinates,
//! positive nose up. Inputs, in this order: `nodes` (`InvalidInput` `"nodes"`: at least 4
//! nodes, every value finite, every panel length > 0); `alpha` finite (`"alpha"`); `work`
//! (`"work"`: length at least `(n + 1) * (n + 2)`); `cp` (`"cp"`: length exactly `n`). A
//! singular system gives `Singular`; a result that is not finite gives `NotFinite`.
//!
//! Fixture rows: `hess_smith`; `args` = `alpha`, then the nodes `x0,y0,x1,y1,...` (the nodes
//! of `naca4_nodes` computed in mpmath and rounded to the type, and a 12-gon); `index` 0 to 2
//! are the three results, `index` `3 + i` is `cp[i]`. Scale floor 1.
//!
//! Use the crate-internal helpers `crate::error::{invalid, check_finite, check_positive,
//! check_in, finite}` for the input checks and the result check. Iterate with `chunks_exact`,
//! `zip`, `get` and `get_mut`: no slice indexing in `src/` (the lint `indexing_slicing` is an
//! error). Split the work into private helper functions (the lint `too_many_lines` allows 80
//! lines in a function, `cognitive_complexity` 20).
