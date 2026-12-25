//! The uncertain forms of `naca4_camber`, `naca4_surface` and `naca4_thickness_max`.
//! The gradients are exact formulas in `f64` (a private forward-mode type). The seam `x = p`
//! of the camber is a corner: the value and the slope of the camber are continuous there.

use super::{TrailingEdge, naca4_camber, naca4_surface, naca4_thickness_max};
use crate::dual::Dual;
use crate::float::Float;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, UncertainError, corr_f64, std_devs_of,
};
use crate::uncertain_multi::{BIG, Parts, Seam, Side, all, fields, grads_of, parts, vals_of};

type D<const N: usize> = Dual<N>;

const fn rg(lo: f64, hi: f64, lo_open: bool) -> Range {
    Range { lo, hi, lo_open }
}

/// The camber on the side `a` (`x < p`) or the other side, as the plain formulas.
fn cam_side<const N: usize>(a: bool, m: D<N>, p: D<N>, x: D<N>) -> [D<N>; 2] {
    let one = D::c(1.0);
    if a {
        let c = m / (p * p);
        [c * (x * ((p + p) - x)), (c + c) * (p - x)]
    } else {
        let q = one - p;
        let c = m / (q * q);
        [c * ((one - x) * (q + (x - p))), (c + c) * (p - x)]
    }
}

/// The half thickness; at `x = 0` the slope in `x` is a very large stand-in (see `BIG`).
pub(crate) fn thick<const N: usize>(t: D<N>, x: D<N>, a4: f64) -> D<N> {
    let c = D::<N>::c;
    let root = if x.v == 0.0 {
        D {
            v: 0.0,
            g: x.g.map(|g| g * BIG),
        }
    } else {
        x.sqrt()
    };
    let poly = x * (c(-0.1260) + x * (c(-0.3516) + x * (c(0.2843) + x * a4)));
    (t * (root * 0.2969 + poly)) * 5.0
}

/// The four surface coordinates from the thickness, the camber and its slope.
pub(crate) fn surface_d<const N: usize>(yt: D<N>, yc: D<N>, slope: D<N>, x: D<N>) -> [D<N>; 4] {
    let h = (D::c(1.0) + slope * slope).sqrt();
    let (aa, bb) = (yt * slope / h, yt / h);
    [x - aa, yc + bb, x + aa, yc - bb]
}

fn surf_side(a: bool, d: [D<4>; 4], a4: f64) -> [D<4>; 4] {
    let [m, p, t, x] = d;
    let [yc, slope] = cam_side(a, m, p, x);
    surface_d(thick(t, x, a4), yc, slope, x)
}

/// The two outputs of `naca4_camber` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca4CamberU<T> {
    /// The height of the camber line.
    pub yc: Field<T>,
    /// The slope of the camber line.
    pub slope: Field<T>,
}

/// The four outputs of `naca4_surface` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca4SurfaceU<T> {
    /// The `x` of the upper point.
    pub xu: Field<T>,
    /// The `y` of the upper point.
    pub yu: Field<T>,
    /// The `x` of the lower point.
    pub xl: Field<T>,
    /// The `y` of the lower point.
    pub yl: Field<T>,
}

/// The two outputs of `naca4_thickness_max` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ThicknessMaxU<T> {
    /// The place of the largest thickness.
    pub x: Field<T>,
    /// The half thickness there.
    pub y: Field<T>,
}

fn camber_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T, 3, 2>, UncertainError> {
    let names = ["m", "p", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [m, p, x] = *values;
    let y = naca4_camber(m, p, x)?;
    let v = [m.to_f64(), p.to_f64(), x.to_f64()];
    let [dm, dp, dx] = [D::<3>::var(v[0], 0), D::var(v[1], 1), D::var(v[2], 2)];
    let a = v[2] < v[1];
    let at = D::<3>::var(v[1], 1);
    let side = |s: bool| Side {
        grads: grads_of(&cam_side(s, dm, dp, dx)),
        at_seam: vals_of(&cam_side(s, dm, dp, at)),
    };
    let seam = Seam {
        input: "x",
        dist: v[2] - v[1],
        grad: [0.0, -1.0, 1.0],
        reason: "jump at the seam x = p",
        other: side(!a),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 0.5, false),
            rg(0.0, 1.0, false),
            rg(0.0, 1.0, false),
        ],
    };
    Ok(parts(y, &side(a), Some(&seam), &inp, &r, strict))
}

/// The camber line with standard deviations and the gradients `[d/dm, d/dp, d/dx]` of each
/// output (a `_propagate` form).
///
/// # Usage
///
/// `values = [m, p, x]` and `std_devs` in the order of [`naca4_camber`]; `corr` is the
/// correlation matrix (identity when `None`). The seam `x = p` is a corner: within 2 standard
/// deviations of it the result has the `near_limit` warning (input `x`) and the full gradient
/// of the side with the larger standard deviation.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_camber`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca4::naca4_camber_propagate;
/// let r = naca4_camber_propagate(&[0.02_f64, 0.4, 0.3], &[0.001, 0.0, 0.0], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca4_camber_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca4_camber`] — the plain call.
///
/// # References
///
/// Same method as `naca4_camber`. Not complete: `naca4_camber` is not complete.
pub fn naca4_camber_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 2], UncertainError> {
    all(camber_parts(values, std_devs, corr, true)?)
}

/// The camber line from measured `m`, `p` and `x`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca4_camber`]. An output with no finite
/// slope for an uncertain input is unavailable with a reason. A `near_limit` warning names the
/// input near a limit or near the corner `x = p`.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_camber`]; `Unavailable` when no output is left.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca4::naca4_camber_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca4_camber_u(m(0.02_f64, 0.001), m(0.4, 0.0), m(0.3, 0.0)).unwrap();
/// assert!(r.yc.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca4_camber_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca4_camber`] — the plain call.
///
/// # References
///
/// Same method as `naca4_camber`. Not complete: `naca4_camber` is not complete.
pub fn naca4_camber_u<T: Float>(
    m: Measured<T>,
    p: Measured<T>,
    x: Measured<T>,
) -> Result<Naca4CamberU<T>, UncertainError> {
    let v = [m.value(), p.value(), x.value()];
    let s = [m.std_dev(), p.std_dev(), x.std_dev()];
    let [yc, slope] = fields(camber_parts(&v, &s, None, false)?)?;
    Ok(Naca4CamberU { yc, slope })
}

fn surface_parts<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
    te: TrailingEdge,
    strict: bool,
) -> Result<Parts<T, 4, 4>, UncertainError> {
    let names = ["m", "p", "t", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [m, p, t, x] = *values;
    let y = naca4_surface(m, p, t, x, te)?;
    let v = [m.to_f64(), p.to_f64(), t.to_f64(), x.to_f64()];
    let d = [
        D::<4>::var(v[0], 0),
        D::var(v[1], 1),
        D::var(v[2], 2),
        D::var(v[3], 3),
    ];
    let mut at = d;
    at[3] = D::var(v[1], 1);
    let a4 = te.a4::<f64>();
    let a = v[3] < v[1];
    let side = |s: bool| Side {
        grads: grads_of(&surf_side(s, d, a4)),
        at_seam: vals_of(&surf_side(s, at, a4)),
    };
    let seam = Seam {
        input: "x",
        dist: v[3] - v[1],
        grad: [0.0, -1.0, 0.0, 1.0],
        reason: "jump at the seam x = p",
        other: side(!a),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 0.5, false),
            rg(0.0, 1.0, false),
            rg(0.0, 1.0, true),
            rg(0.0, 1.0, false),
        ],
    };
    Ok(parts(y, &side(a), Some(&seam), &inp, &r, strict))
}

/// The four surface coordinates with standard deviations and the gradients
/// `[d/dm, d/dp, d/dt, d/dx]` of each output (a `_propagate` form).
///
/// # Usage
///
/// `values = [m, p, t, x]` and `std_devs` in the order of [`naca4_surface`]; `te` stays exact.
/// The seam `x = p` is a corner (see [`naca4_camber_propagate`]). At `x = 0` the slope in `x` of
/// the thickness is infinite: an output that has it is unavailable.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_surface`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_surface_propagate};
/// let r = naca4_surface_propagate(
///     &[0.02_f64, 0.4, 0.12, 0.3], &[0.0, 0.0, 0.01, 0.0], None, TrailingEdge::Open,
/// ).unwrap();
/// assert!(r[1].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca4_surface_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca4_surface`] — the plain call.
///
/// # References
///
/// Same method as `naca4_surface`. Not complete: `naca4_surface` is not complete.
pub fn naca4_surface_propagate<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
    te: TrailingEdge,
) -> Result<[Propagated<T, 4>; 4], UncertainError> {
    all(surface_parts(values, std_devs, corr, te, true)?)
}

/// The four surface coordinates from measured `m`, `p`, `t` and `x`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca4_surface`]; `te` stays exact. An
/// output with no finite slope for an uncertain input (the `x = 0` end) is unavailable with a
/// reason; the others are normal.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_surface`]; `Unavailable` when no output is left.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_surface_u};
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca4_surface_u(
///     m(0.02_f64, 0.0), m(0.4, 0.0), m(0.12, 0.01), m(0.3, 0.0), TrailingEdge::Open,
/// ).unwrap();
/// assert!(r.yu.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca4_surface_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca4_surface`] — the plain call.
///
/// # References
///
/// Same method as `naca4_surface`. Not complete: `naca4_surface` is not complete.
pub fn naca4_surface_u<T: Float>(
    m: Measured<T>,
    p: Measured<T>,
    t: Measured<T>,
    x: Measured<T>,
    te: TrailingEdge,
) -> Result<Naca4SurfaceU<T>, UncertainError> {
    let v = [m.value(), p.value(), t.value(), x.value()];
    let s = [m.std_dev(), p.std_dev(), t.std_dev(), x.std_dev()];
    let [xu, yu, xl, yl] = fields(surface_parts(&v, &s, None, te, false)?)?;
    Ok(Naca4SurfaceU { xu, yu, xl, yl })
}

fn max_parts<T: Float>(
    values: &[T; 1],
    std_devs: &[T; 1],
    te: TrailingEdge,
    strict: bool,
) -> Result<Parts<T, 1, 2>, UncertainError> {
    let names = ["t"];
    let u = std_devs_of(&names, std_devs)?;
    let [t] = *values;
    let y = naca4_thickness_max(t, te)?;
    let tv = t.to_f64();
    let x_star = y[0].to_f64();
    // The place is the root of an equation without `t`; the thickness is stationary there in
    // `x` (the equation), so only the explicit slope in `t` is left.
    let dy_dt = thick(D::<1>::var(tv, 0), D::c(x_star), te.a4::<f64>()).g;
    let side = Side {
        grads: [[0.0], dy_dt],
        at_seam: [0.0; 2],
    };
    let inp = Inputs {
        names,
        values: [tv],
        std_devs: u,
        ranges: [rg(0.0, 1.0, true)],
    };
    Ok(parts(y, &side, None, &inp, &[[1.0]], strict))
}

/// The place and the value of the largest thickness with standard deviations and the gradient
/// `[d/dt]` of each output (a `_propagate` form).
///
/// # Usage
///
/// `values = [t]`; `te` stays exact. The place does not depend on `t`, so its standard
/// deviation is 0; the thickness is linear in `t`. There is no interior seam.
///
/// # Precision
///
/// The values are the plain results, bit for bit. The root of the bisection has no derivative of
/// the loop: the implicit derivative of its equation gives 0 for `t`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_thickness_max`]; `BadStdDev`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_thickness_max_propagate};
/// let r = naca4_thickness_max_propagate(&[0.12_f64], &[0.01], TrailingEdge::Open).unwrap();
/// assert!(r[1].output.std_dev > 0.0 && r[0].output.std_dev == 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca4_thickness_max_u`] for one measured number.
///
/// # See also
///
/// - [`naca4_thickness_max`] — the plain call.
///
/// # References
///
/// Same method as `naca4_thickness_max`. Not complete: `naca4_thickness_max` is not complete.
pub fn naca4_thickness_max_propagate<T: Float>(
    values: &[T; 1],
    std_devs: &[T; 1],
    te: TrailingEdge,
) -> Result<[Propagated<T, 1>; 2], UncertainError> {
    all(max_parts(values, std_devs, te, true)?)
}

/// The place and the value of the largest thickness from a measured `t`.
///
/// # Usage
///
/// One [`Measured`] for `t`; `te` stays exact. A `near_limit` warning names `t` near 0 or 1.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_thickness_max`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_thickness_max_u};
/// use ricemath_aero_basic::uncertain::Measured;
/// let r = naca4_thickness_max_u(Measured::new(0.12_f64, 0.01).unwrap(), TrailingEdge::Open)
///     .unwrap();
/// assert!(r.y.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca4_thickness_max_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca4_thickness_max`] — the plain call.
///
/// # References
///
/// Same method as `naca4_thickness_max`. Not complete: `naca4_thickness_max` is not complete.
pub fn naca4_thickness_max_u<T: Float>(
    t: Measured<T>,
    te: TrailingEdge,
) -> Result<ThicknessMaxU<T>, UncertainError> {
    let [x, y] = fields(max_parts(&[t.value()], &[t.std_dev()], te, false)?)?;
    Ok(ThicknessMaxU { x, y })
}
