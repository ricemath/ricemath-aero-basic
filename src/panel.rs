//! The Hess-Smith panel method: constant-strength source panels with one constant vortex
//! strength on all panels and the Kutta condition, for a closed airfoil given by its nodes.
//!
//! Row `HESS-SMITH-PANEL`: implemented with replay and property tests in
//! `tests/panel.rs`; the public contract is recorded in `spec/panel.yaml`.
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

use crate::error::{Error, check_finite, check_positive, finite, invalid};
use crate::float::Float;

#[derive(Clone, Copy, Debug)]
struct Panel<T> {
    start: [T; 2],
    end: [T; 2],
    tangent: [T; 2],
    normal: [T; 2],
    mid: [T; 2],
    length: T,
}

impl<T: Float> Panel<T> {
    fn new(pair: &[[T; 2]]) -> Self {
        let [x1, y1] = pair.first().copied().unwrap_or([T::NAN; 2]);
        let [x2, y2] = pair.last().copied().unwrap_or([T::NAN; 2]);
        let dx = x2 - x1;
        let dy = y2 - y1;
        let length = dx.hypot(dy);
        let tangent = [dx / length, dy / length];
        let [tx, ty] = tangent;
        Self {
            start: [x1, y1],
            end: [x2, y2],
            tangent,
            normal: [-ty, tx],
            mid: [(x1 + x2) * T::HALF, (y1 + y2) * T::HALF],
            length,
        }
    }

    fn influence(self, other: Self, same: bool, direction: [T; 2]) -> [T; 2] {
        let [mx, my] = self.mid;
        let [x1, y1] = other.start;
        let [x2, y2] = other.end;
        let (ax, ay, bx, by) = (mx - x1, my - y1, mx - x2, my - y2);
        let (lr, beta) = if same {
            (T::ZERO, T::PI)
        } else {
            (
                (ax.hypot(ay) / bx.hypot(by)).ln(),
                (ax * by - ay * bx).atan2(ax * bx + ay * by),
            )
        };
        let us = lr / (T::PI + T::PI);
        let vs = beta / (T::PI + T::PI);
        let [tx, ty] = other.tangent;
        let [nx, ny] = other.normal;
        [
            dot([us * tx + vs * nx, us * ty + vs * ny], direction),
            dot([vs * tx - us * nx, vs * ty - us * ny], direction),
        ]
    }
}

fn dot<T: Float>([ax, ay]: [T; 2], [bx, by]: [T; 2]) -> T {
    ax * bx + ay * by
}

fn check_nodes<T: Float>(nodes: &[[T; 2]]) -> Result<(), Error> {
    if nodes.len() < 4 {
        return Err(invalid("nodes", "must contain at least four points"));
    }
    for point in nodes {
        for &value in point {
            check_finite("nodes", value)?;
        }
    }
    for pair in nodes.windows(2) {
        check_positive("nodes", Panel::new(pair).length)?;
    }
    Ok(())
}

fn assemble<T: Float>(nodes: &[[T; 2]], u: [T; 2], work: &mut [T]) {
    let n = nodes.len() - 1;
    let w = n + 2;
    for (i, (pair, row)) in nodes.windows(2).zip(work.chunks_exact_mut(w)).enumerate() {
        let p = Panel::new(pair);
        let mut g = T::ZERO;
        for (j, (other, cell)) in nodes.windows(2).zip(row.iter_mut()).enumerate() {
            let [source, vortex] = p.influence(Panel::new(other), i == j, p.normal);
            *cell = source;
            g = g + vortex;
        }
        if let Some(cell) = row.get_mut(n) {
            *cell = g;
        }
        if let Some(cell) = row.get_mut(n + 1) {
            *cell = -dot(u, p.normal);
        }
    }
    let first = Panel::new(nodes.get(..2).unwrap_or(&[]));
    let last = Panel::new(nodes.get(n - 1..).unwrap_or(&[]));
    if let Some(row) = work.get_mut(n * w..) {
        let mut g = T::ZERO;
        for (j, (pair, cell)) in nodes.windows(2).zip(row.iter_mut()).enumerate() {
            let other = Panel::new(pair);
            let [s0, v0] = first.influence(other, j == 0, first.tangent);
            let [s1, v1] = last.influence(other, j == n - 1, last.tangent);
            *cell = s0 + s1;
            g = g + (v0 + v1);
        }
        if let Some(cell) = row.get_mut(n) {
            *cell = g;
        }
        if let Some(cell) = row.get_mut(n + 1) {
            *cell = -(dot(u, first.tangent) + dot(u, last.tangent));
        }
    }
}

fn pressures<T: Float>(nodes: &[[T; 2]], u: [T; 2], work: &[T], cp: &mut [T]) -> Result<T, Error> {
    let n = nodes.len() - 1;
    let w = n + 2;
    let g = work.last().copied().unwrap_or(T::NAN);
    for (i, (pair, value)) in nodes.windows(2).zip(cp).enumerate() {
        let p = Panel::new(pair);
        let mut vt = dot(u, p.tangent);
        for (j, (other, row)) in nodes.windows(2).zip(work.chunks_exact(w)).enumerate() {
            let q = row.last().copied().unwrap_or(T::NAN);
            let [source, vortex] = p.influence(Panel::new(other), i == j, p.tangent);
            vt = vt + (q * source + g * vortex);
        }
        *value = finite(T::ONE - vt * vt)?;
    }
    Ok(g)
}

fn coefficients<T: Float>(nodes: &[[T; 2]], u: [T; 2], g: T, cp: &[T]) -> Result<[T; 3], Error> {
    let [x0, y0] = nodes.first().copied().unwrap_or([T::NAN; 2]);
    let mut chord = T::ZERO;
    for &[x, y] in nodes {
        chord = chord.max((x - x0).hypot(y - y0));
    }
    let (mut total, mut fx, mut fy, mut mz) = (T::ZERO, T::ZERO, T::ZERO, T::ZERO);
    for (pair, &value) in nodes.windows(2).zip(cp) {
        let p = Panel::new(pair);
        total = total + p.length;
        let [nx, ny] = p.normal;
        let [mx, my] = p.mid;
        let px = -value * nx * p.length;
        let py = -value * ny * p.length;
        fx = fx + px;
        fy = fy + py;
        mz = mz + (mx * py - my * px);
    }
    let [cos, sin] = u;
    Ok([
        finite((g + g) * total / chord)?,
        finite((cos * fy - sin * fx) / chord)?,
        finite(-mz / (chord * chord))?,
    ])
}

/// Finds the lift, the moment and the surface pressure of any airfoil that you describe with corner
/// points. You need it when the airfoil is not a simple standard shape.
///
/// Computes `[cl_circulation, cl_pressure, cm_origin]` and fills the panel pressures `cp`.
///
/// # Usage
///
/// Use for section lift, moment about the origin and panel pressures from caller nodes;
/// use `joukowski_lift` for an exact mapped section. Coordinates share length units;
/// there are at least four finite nodes and every consecutive panel has positive length.
/// Nodes run from the trailing edge along the lower surface and back along the upper;
/// do not reverse the order or repeat adjacent nodes. `alpha` is finite, in radians.
/// For `n = nodes.len() - 1`, `work.len() >= (n + 1) * (n + 2)` and `cp.len() = n`.
/// The required work entries and all pressures are overwritten; extra work is untouched.
/// Coefficients use unit free-stream speed; chord is the greatest node distance from node 0.
///
/// # Precision
///
/// Evaluated entirely in `T`: `f32` inputs use `f32` arithmetic and the `f32` `libm` functions,
/// with no promotion to `f64`; constants are rounded once from `f64`. The method is the same for
/// both types. This documentation states no error bound: the measured differences from the
/// reference values are those of the replay tests in `tests/`. Inputs outside the valid range
/// given in Usage return `Error`, and a result that overflows `T` returns `Error::NotFinite`.
///
/// # Errors
///
/// `InvalidInput` names `"nodes"` for fewer than four nodes, nonfinite coordinates or
/// nonpositive panel lengths; `"alpha"` for a nonfinite angle; `"work"` for insufficient
/// capacity or a size overflow; `"cp"` unless its length equals the panel count.
/// These are checked in argument order. `Singular` means a zero pivot in the system;
/// `NotFinite` means a nonfinite influence, pressure or integrated coefficient.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::hess_smith;
/// let nodes = [[1.0_f64, 0.0], [0.5, -0.1], [0.0, 0.0], [0.5, 0.1], [1.0, 0.0]];
/// let mut work = [0.0; 30];
/// let mut cp = [0.0; 4];
/// let lift = hess_smith(&nodes, 0.0, &mut work, &mut cp).unwrap();
/// assert!(lift[0].abs() < 1e-12);
/// ```
///
/// # How it fits
///
/// Build the points with [`naca4_nodes`](crate::naca4_nodes) for a NACA 4-digit airfoil. Check your
/// result against the exact answers of [`joukowski_lift`](crate::joukowski_lift) and
/// [`joukowski_cp`](crate::joukowski_cp). For a quick estimate without any panels use
/// [`thin_naca4`](crate::thin_naca4). Method: see [boundary element
/// method](https://en.wikipedia.org/wiki/Boundary_element_method).
///
/// # See also
///
/// - [`crate::naca4_nodes`] — generates nodes in the required order.
/// - [`crate::joukowski_lift`] — exact section lift.
/// - [`crate::joukowski_cp`] — exact surface pressure.
///
/// # References
///
/// Method: `docs/methods/panel.md#hess_smith`.
///
/// Not complete: the source was not read with a locator (read: none). Hess and others (unknown), missing; read: none; Katz and others (unknown), missing; read: none.
pub fn hess_smith<T: Float>(
    nodes: &[[T; 2]],
    alpha: T,
    work: &mut [T],
    cp: &mut [T],
) -> Result<[T; 3], Error> {
    check_nodes(nodes)?;
    check_finite("alpha", alpha)?;
    let n = nodes.len() - 1;
    let length = (n + 1)
        .checked_mul(n + 2)
        .ok_or_else(|| invalid("work", "length overflow"))?;
    let work = work
        .get_mut(..length)
        .ok_or_else(|| invalid("work", "buffer too short"))?;
    if cp.len() != n {
        return Err(invalid("cp", "length must equal the panel count"));
    }
    let u = [alpha.cos(), alpha.sin()];
    assemble(nodes, u, work);
    for &value in work.iter() {
        finite(value)?;
    }
    crate::solve_dense(work, n + 1)?;
    let g = pressures(nodes, u, work, cp)?;
    coefficients(nodes, u, g, cp)
}

#[rustfmt::skip]
#[path = "generated/panel.rs"]
mod forms;
pub use forms::*;
