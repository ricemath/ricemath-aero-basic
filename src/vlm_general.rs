//! A general horseshoe vortex lattice: equal or cosine strip spacing, several chordwise rows,
//! camber given as slopes at the control points, dihedral, and the pitching moment.
//!
//! Row `VLM-GENERAL`; validation is in `tests/vlm_general.rs`.
//!
//! ```text
//! pub fn vlm_general<T: Float>(aspect_ratio: T, taper: T, sweep: T, alpha: T, strips: usize,
//!     rows: usize, options: &VlmOptions<'_, T>, work: &mut [T]) -> Result<[T; 3], Error>
//! ```
//!
//! # Derivation (read: none; derived here from the Biot-Savart law)
//!
//! Axes: `x` downstream, `y` span, `z` up. Span 2, area `S = 4 / AR`, reference chord
//! `c_ref = S / 2`, root chord `c_r = S / (1 + taper)`, chord `c(y) = c_r (1 - (1 - taper) |y|)`,
//! leading edge `x = |y| tan(sweep)`, and the surface height `z = |y| tan(dihedral)`.
//! Free stream (speed 1) `V = (cos a, 0, sin a)`.
//!
//! Strip edges are `y_k = -1 + 2 k / n` (equal) or `y_k = -cos(pi k / n)` (cosine), `k = 0..=n`.
//! Panel `(k, r)` of strip `k` and chordwise row `r` (`m = rows`) has a horseshoe vortex of
//! circulation `G`. Its bound segment `A -> B` lies on the chord fraction `(r + 1/4) / m` at the
//! strip edges; its two trailing legs run from `+inf` to `A` and from `B` to `+inf` along `x`.
//! The control point is on the chord fraction `(r + 3/4) / m` at the strip centre.
//!
//! A straight filament from `P1` to `P2` (circulation 1) induces, with `r1 = P - P1`,
//! `r2 = P - P2`, `r0 = P2 - P1`:
//! `v = (r1 x r2) / (4 pi |r1 x r2|^2) * r0 . (r1/|r1| - r2/|r2|)`.
//! For a leg from `Q` to `+inf` along `e = (1, 0, 0)` take `P2 -> inf`: `r2 / |r2| -> -e`, which
//! gives `v = (e x r) / (4 pi |e x r|^2) * (1 + r . e / |r|)`, `r = P - Q`. The horseshoe is the
//! sum `-leg(A) + bound(A, B) + leg(B)`.
//!
//! The surface is `z = z0(y) + zc(x)`; its tangents are `(1, 0, s)` and `(0, 1, d)` with the
//! camber slope `s` and `d = sign(y) tan(dihedral)`. Their cross product is the normal
//! `n = (-s, -d, 1)` (not normalised; the condition is homogeneous). Camber enters only through
//! `n` (small camber: the points stay on the flat surface). The condition at each control
//! point is `n . (sum G v) + n . V = 0`.
//!
//! Forces (dynamic pressure 1/2, speed 1): the bound segment with vector `l` carries
//! `F = G (V x l)`. Lift is `F . (-sin a, 0, cos a) = G l_y`, so `CL = 2 sum G l_y / S`.
//! Pitching moment about `(x_ref, z_ref)` (nose up positive): `M = r_z F_x - r_x F_z`, `r` from
//! the reference point to the segment midpoint; `CM = 2 M / (S c_ref)`.
//! Induced drag, Trefftz plane: with the strip circulation `Gs` (the sum over the rows), the
//! legs are line vortices along `x`; at the strip centre they induce `(u_y, u_z)`, and
//! `CDi = (1 / S) sum Gs (u_y dz - u_z dy)` (`dy`, `dz` the cross-plane projection of the
//! leading bound line of the strip). For a flat wing this is the `CDi` of `vlm`.
//! The trailing legs carry no force (wake along `x`).

use crate::error::{Error, check_finite, check_in, check_positive, finite, invalid};
use crate::float::Float;
use crate::linalg::solve_dense;

/// The strip spacing along the span.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Spacing {
    /// Strip edges `y_k = -1 + 2 k / n`.
    Equal,
    /// Strip edges `y_k = -cos(pi k / n)`: narrow strips at the tips.
    Cosine,
}

/// The options of `vlm_general`.
#[derive(Clone, Copy, Debug)]
pub struct VlmOptions<'a, T> {
    /// Strip spacing.
    pub spacing: Spacing,
    /// Dihedral angle in radians, `|dihedral| <= 1.2` (V-shaped for positive).
    pub dihedral: T,
    /// Slope `dz/dx` of the camber line at each control point, panel `k * rows + r`
    /// (strip `k` from the left tip, row `r` from the leading edge); empty for no camber,
    /// else `strips * rows` finite values with `|slope| <= 1`.
    pub camber_slope: &'a [T],
    /// The moment reference point `[x, z]` in the length unit of the wing (span 2), finite.
    pub moment_ref: [T; 2],
}

impl<T: Float> VlmOptions<'_, T> {
    /// The plain options: equal strips, no dihedral, no camber, moment about the origin
    /// (the root leading edge).
    ///
    /// # Usage
    ///
    /// All fields use dimensionless values except `dihedral` (radians) and `moment_ref`
    /// (wing length units). This constructor has no inputs and cannot fail.
    /// Set individual fields after constructing the plain options.
    ///
    /// # Examples
    ///
    /// ```
    /// use ricemath_aero_basic::vlm_general::VlmOptions;
    /// let options = VlmOptions::<f64>::plain();
    /// assert_eq!(options.dihedral, 0.0);
    /// assert!(options.camber_slope.is_empty());
    /// ```
    ///
    /// # See also
    ///
    /// - [`vlm_general()`] applies the options to a lattice.
    #[must_use]
    pub fn plain() -> Self {
        VlmOptions {
            spacing: Spacing::Equal,
            dihedral: T::ZERO,
            camber_slope: &[],
            moment_ref: [T::ZERO, T::ZERO],
        }
    }
}

/// The wing geometry.
struct Wing<T> {
    /// Root chord.
    cr: T,
    /// Taper ratio.
    taper: T,
    /// Tangent of the sweep.
    tl: T,
    /// Tangent of the dihedral.
    td: T,
}

impl<T: Float> Wing<T> {
    /// The point at span position `y` and chord fraction `f`.
    fn point(&self, y: T, f: T) -> [T; 3] {
        let chord = self.cr * (T::ONE - (T::ONE - self.taper) * y.abs());
        [y.abs() * self.tl + chord * f, y, y.abs() * self.td]
    }
}

/// The count `k` as a `T`.
fn count<T: Float>(k: usize) -> Result<T, Error> {
    u32::try_from(k)
        .map(T::from_u32)
        .map_err(|_| invalid("strips", "is too large"))
}

/// The difference `a - b`.
fn sub<T: Float>(a: [T; 3], b: [T; 3]) -> [T; 3] {
    [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
}

/// The cross product.
fn cross<T: Float>(a: [T; 3], b: [T; 3]) -> [T; 3] {
    [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]
}

/// The dot product.
fn dot<T: Float>(a: [T; 3], b: [T; 3]) -> T {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

/// The unit vector of `a`.
fn unit<T: Float>(a: [T; 3]) -> [T; 3] {
    let n = dot(a, a).sqrt();
    [a[0] / n, a[1] / n, a[2] / n]
}

/// The velocity of a unit leg from the start with `r = p - start` to `+inf` along `x`.
fn leg<T: Float>(r: [T; 3], fp: T) -> [T; 3] {
    let e = [T::ONE, T::ZERO, T::ZERO];
    let c = cross(e, r);
    let k = (T::ONE + dot(unit(r), e)) / (fp * dot(c, c));
    [c[0] * k, c[1] * k, c[2] * k]
}

/// The velocity at `p` of the unit horseshoe with the bound segment `a -> b`.
fn horseshoe<T: Float>(p: [T; 3], a: [T; 3], b: [T; 3]) -> [T; 3] {
    let fp = T::from_u32(4) * T::PI;
    let (r1, r2) = (sub(p, a), sub(p, b));
    let (u1, u2) = (unit(r1), unit(r2));
    let c = cross(r1, r2);
    let d = dot(sub(b, a), sub(u1, u2));
    let k = d / (fp * dot(c, c));
    let (la, lb) = (leg(r1, fp), leg(r2, fp));
    [
        c[0] * k - la[0] + lb[0],
        c[1] * k - la[1] + lb[1],
        c[2] * k - la[2] + lb[2],
    ]
}

/// Checks the inputs in the order of the arguments.
fn check<T: Float>(
    ar: T,
    taper: T,
    sweep: T,
    alpha: T,
    n: usize,
    rows: usize,
    o: &VlmOptions<'_, T>,
    work: usize,
) -> Result<(), Error> {
    check_positive("aspect_ratio", ar)?;
    check_in("taper", taper, T::ZERO, T::from_u32(10))?;
    check_in("sweep", sweep, T::from_f64(-1.4), T::from_f64(1.4))?;
    check_finite("alpha", alpha)?;
    if n % 2 != 0 || !(2..=100).contains(&n) {
        return Err(invalid("strips", "must be even and in 2..=100"));
    }
    if !(1..=8).contains(&rows) || n * rows > 200 {
        return Err(invalid(
            "rows",
            "must be in 1..=8 with strips * rows <= 200",
        ));
    }
    check_in("dihedral", o.dihedral, T::from_f64(-1.2), T::from_f64(1.2))?;
    if !o.camber_slope.is_empty() && o.camber_slope.len() != n * rows {
        return Err(invalid(
            "camber_slope",
            "must be empty or strips * rows long",
        ));
    }
    for s in o.camber_slope {
        check_in("camber_slope", *s, -T::ONE, T::ONE)?;
    }
    check_finite("moment_ref", o.moment_ref[0])?;
    check_finite("moment_ref", o.moment_ref[1])?;
    if work < n * rows * (n * rows + 1) {
        return Err(invalid(
            "work",
            "is shorter than N * (N + 1), N = strips * rows",
        ));
    }
    Ok(())
}

/// The geometry, spacing and counts of the lattice.
struct Lattice<T> {
    /// The wing.
    wing: Wing<T>,
    /// The spacing.
    spacing: Spacing,
    /// The number of strips.
    n: usize,
    /// The number of chordwise rows.
    rows: usize,
}

impl<T: Float> Lattice<T> {
    /// The strip edge `k`.
    fn edge(&self, k: usize) -> Result<T, Error> {
        let (kk, nn) = (count::<T>(k)?, count::<T>(self.n)?);
        Ok(match self.spacing {
            Spacing::Equal => -T::ONE + T::TWO * kk / nn,
            Spacing::Cosine => -(T::PI * kk / nn).cos(),
        })
    }

    /// The chord fraction `(r + offset) / rows`.
    fn fraction(&self, r: usize, offset: f64) -> Result<T, Error> {
        Ok((count::<T>(r)? + T::from_f64(offset)) / count::<T>(self.rows)?)
    }

    /// The bound segment ends of row `r` of strip `k`.
    fn bound(&self, k: usize, r: usize) -> Result<[[T; 3]; 2], Error> {
        let f = self.fraction(r, 0.25)?;
        Ok([
            self.wing.point(self.edge(k)?, f),
            self.wing.point(self.edge(k + 1)?, f),
        ])
    }

    /// The span position of the centre of strip `k`.
    fn centre(&self, k: usize) -> Result<T, Error> {
        Ok((self.edge(k)? + self.edge(k + 1)?) / T::TWO)
    }

    /// The circulation of panel `j` in the solved system.
    fn gamma(&self, sys: &[T], j: usize) -> T {
        sys.chunks_exact(self.n * self.rows + 1)
            .nth(j)
            .and_then(|row| row.last().copied())
            .unwrap_or(T::ZERO)
    }

    /// The circulation of strip `k` (sum over the rows).
    fn strip_gamma(&self, sys: &[T], k: usize) -> T {
        (0..self.rows).fold(T::ZERO, |acc, r| acc + self.gamma(sys, k * self.rows + r))
    }
}

/// Fills the system rows: influence of every panel on the normal velocity, then the right side.
fn fill<T: Float>(
    lat: &Lattice<T>,
    o: &VlmOptions<'_, T>,
    alpha: T,
    sys: &mut [T],
) -> Result<(), Error> {
    let nn = lat.n * lat.rows;
    let v = [alpha.cos(), T::ZERO, alpha.sin()];
    for (i, row) in sys.chunks_exact_mut(nn + 1).enumerate() {
        let (k, r) = (i / lat.rows, i % lat.rows);
        let yc = lat.centre(k)?;
        let p = lat.wing.point(yc, lat.fraction(r, 0.75)?);
        let s = o.camber_slope.get(i).copied().unwrap_or(T::ZERO);
        let d = if yc < T::ZERO {
            -lat.wing.td
        } else {
            lat.wing.td
        };
        let normal = [-s, -d, T::ONE];
        for (j, cell) in row.iter_mut().take(nn).enumerate() {
            let [a, b] = lat.bound(j / lat.rows, j % lat.rows)?;
            *cell = dot(normal, horseshoe(p, a, b));
        }
        if let Some(rhs) = row.last_mut() {
            *rhs = -dot(normal, v);
        }
    }
    Ok(())
}

/// The velocity `(u_y, u_z)` at `(y, z)` of a unit line vortex along `x` at `(ya, za)`.
fn line<T: Float>(y: T, z: T, ya: T, za: T) -> [T; 2] {
    let (ry, rz) = (y - ya, z - za);
    let k = T::ONE / (T::TWO * T::PI * (ry * ry + rz * rz));
    [-rz * k, ry * k]
}

/// The Trefftz-plane drag sum `sum Gs (u_y dz - u_z dy)`.
fn trefftz<T: Float>(sys: &[T], lat: &Lattice<T>) -> Result<T, Error> {
    let mut cdi = T::ZERO;
    for i in 0..lat.n {
        let p = lat.wing.point(lat.centre(i)?, T::ZERO);
        let [a, b] = lat.bound(i, 0)?;
        let mut u = [T::ZERO, T::ZERO];
        for m in 0..lat.n {
            let gm = lat.strip_gamma(sys, m);
            let [ma, mb] = lat.bound(m, 0)?;
            let la = line(p[1], p[2], ma[1], ma[2]);
            let lb = line(p[1], p[2], mb[1], mb[2]);
            u = [u[0] + gm * (lb[0] - la[0]), u[1] + gm * (lb[1] - la[1])];
        }
        cdi = cdi + lat.strip_gamma(sys, i) * (u[0] * (b[2] - a[2]) - u[1] * (b[1] - a[1]));
    }
    Ok(cdi)
}

/// The sums `[sum G l_y, M_y]` of the bound segments (lift sum and moment about the point).
fn forces<T: Float>(
    sys: &[T],
    lat: &Lattice<T>,
    o: &VlmOptions<'_, T>,
    alpha: T,
) -> Result<[T; 2], Error> {
    let (sa, ca) = (alpha.sin(), alpha.cos());
    let (mut lift, mut my) = (T::ZERO, T::ZERO);
    for j in 0..lat.n * lat.rows {
        let g = lat.gamma(sys, j);
        let [a, b] = lat.bound(j / lat.rows, j % lat.rows)?;
        let l = sub(b, a);
        let fv = cross([ca, T::ZERO, sa], l);
        let rx = (a[0] + b[0]) / T::TWO - o.moment_ref[0];
        let rz = (a[2] + b[2]) / T::TWO - o.moment_ref[1];
        lift = lift + g * l[1];
        my = my + g * (rz * fv[0] - rx * fv[2]);
    }
    Ok([lift, my])
}

/// Like `vlm`, but with options: strips that are narrower near the tips, several rows along the
/// chord, a bent (cambered) wing section, dihedral, and the pitching moment. Call it with
/// `VlmOptions::plain()` first; add options after.
///
/// A horseshoe vortex lattice with options: `[CL, CDi, CM]`.
///
/// # Usage
///
/// The plain call is a flat wing with equal strips and the moment about the root leading edge:
/// `vlm_general(ar, taper, sweep, alpha, strips, rows, &VlmOptions::plain(), &mut work)`.
/// With one row it equals `vlm` (`CL`, `CDi`) to rounding. Units: lengths in the unit of the
/// wing (span 2, area `4 / aspect_ratio`), angles in radians, coefficients dimensionless
/// (`CM` uses the reference chord `S / 2`, nose up positive).
/// Valid range: `aspect_ratio > 0`; `taper` in `[0, 10]`; `|sweep| <= 1.4`; `alpha` finite;
/// `strips` even in `2..=100`; `rows` in `1..=8`, `strips * rows <= 200`; the options as in
/// [`VlmOptions`]. `work` needs `N * (N + 1)` entries with `N = strips * rows`.
/// The options: `spacing: Spacing::Cosine`, `dihedral`, `camber_slope` (slopes of the camber
/// line at the control points; the points stay on the flat surface), `moment_ref`.
///
/// # Precision
///
/// Evaluated in `T`; constants are rounded once from `f64`. No error bound is stated: the
/// differences from the reference values are those of the tests in `tests/vlm_general.rs`.
///
/// # Errors
///
/// `InvalidInput` names the first argument outside its range (`"aspect_ratio"`, `"taper"`,
/// `"sweep"`, `"alpha"`, `"strips"`, `"rows"`, `"dihedral"`, `"camber_slope"`, `"moment_ref"`,
/// `"work"`). `Singular` and `NotFinite` come from the solve and the result check.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::vlm_general::{Spacing, VlmOptions, vlm_general};
/// let mut work = [0.0_f64; 16 * 17];
/// let plain = vlm_general(6.0, 1.0, 0.0, 0.05, 8, 2, &VlmOptions::plain(), &mut work).unwrap();
/// assert!(plain[0] > 0.0 && plain[1] > 0.0 && plain[2] < 0.0);
/// let options = VlmOptions { spacing: Spacing::Cosine, dihedral: 0.1, ..VlmOptions::plain() };
/// let more = vlm_general(6.0, 1.0, 0.0, 0.05, 8, 2, &options, &mut work).unwrap();
/// assert!(more[0] < plain[0] * 1.05);
/// ```
///
/// # How it fits
///
/// Start with `VlmOptions::plain()`, which gives the same kind of answer as [`vlm`](crate::vlm()),
/// and add options one at a time. It calls [`solve_dense`]. This function is available in Rust.
/// Method: see [horseshoe vortex](https://en.wikipedia.org/wiki/Horseshoe_vortex).
///
/// # See also
///
/// - [`crate::vlm()`] — the one-row lattice with equal strips.
///
/// # References
///
/// Method: `docs/methods/vlm.md#vlm_general`.
///
/// Not complete: the source was not read with a locator (read: none). Katz and others (unknown), missing; read: none.
pub fn vlm_general<T: Float>(
    aspect_ratio: T,
    taper: T,
    sweep: T,
    alpha: T,
    strips: usize,
    rows: usize,
    options: &VlmOptions<'_, T>,
    work: &mut [T],
) -> Result<[T; 3], Error> {
    check(
        aspect_ratio,
        taper,
        sweep,
        alpha,
        strips,
        rows,
        options,
        work.len(),
    )?;
    let area = T::from_u32(4) / aspect_ratio;
    let lat = Lattice {
        wing: Wing {
            cr: area / (T::ONE + taper),
            taper,
            tl: sweep.tan(),
            td: options.dihedral.tan(),
        },
        spacing: options.spacing,
        n: strips,
        rows,
    };
    let nn = strips * rows;
    let sys = work
        .get_mut(..nn * (nn + 1))
        .ok_or_else(|| invalid("work", "is shorter than N * (N + 1)"))?;
    fill(&lat, options, alpha, sys)?;
    solve_dense(sys, nn)?;
    let [lift, my] = forces(sys, &lat, options, alpha)?;
    let cdi = trefftz(sys, &lat)?;
    let cref = area / T::TWO;
    Ok([
        finite(T::TWO * lift / area)?,
        finite(cdi / area)?,
        finite(T::TWO * my / (area * cref))?,
    ])
}

#[rustfmt::skip]
#[path = "generated/vlm_general.rs"]
mod forms;
pub use forms::*;
