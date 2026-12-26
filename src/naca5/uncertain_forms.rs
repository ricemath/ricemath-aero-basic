//! The uncertain forms of `naca5_constants`, `naca5_camber` and `naca5_surface`. The place `m`
//! of the junction is the root of `m (1 - sqrt(m / 3)) = p`: its derivative is the implicit
//! derivative of that equation, `dm/dp = 1 / (1 - 1.5 sqrt(m / 3))`, never a derivative of the
//! bisection. The seam `x = m` of the mean line is a corner: the value and the slope are
//! continuous there.

use super::{naca5_camber, naca5_constants, naca5_surface};
use crate::dual::Dual;
use crate::float::Float;
use crate::naca4::{TrailingEdge, surface_d, thick};
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, UncertainError, corr_f64, std_devs_of,
};
use crate::uncertain_multi::{Parts, Seam, Side, all, fields, grads_of, parts, vals_of};

type D<const N: usize> = Dual<N>;

const fn rg(lo: f64, hi: f64, lo_open: bool) -> Range {
    Range { lo, hi, lo_open }
}

/// `[m, k1]` as duals; `m_v` is the plain root.
fn consts_d<const N: usize>(cl: D<N>, p: D<N>, m_v: f64) -> [D<N>; 2] {
    let slope = 1.0 / (1.0 - 1.5 * libm::sqrt(m_v / 3.0));
    let m = D {
        v: m_v,
        g: p.g.map(|g| g * slope),
    };
    let c = D::<N>::c;
    let s1 = (m * (c(1.0) - m)).sqrt() * 2.0;
    let cm = c(1.0) - (m + m);
    let tm = s1.atan2(cm);
    let s2 = tm * 0.5 + s1 * cm * 0.5;
    let s3 = s1 - s1 * s1 * s1 * (1.0 / 3.0);
    let i1 =
        (((c(0.75) - m * 3.0) + m * m * (c(3.0) - m)) * s1 + (m * 3.0 - c(1.5)) * s2 + s3 * 0.75)
            * (1.0 / 6.0)
            + m * m * m * s1 * (1.0 / 6.0);
    [m, cl / (i1 + i1)]
}

/// The mean line on the side `a` (`x < m`) or the other side.
pub(crate) fn line_side<const N: usize>(a: bool, m: D<N>, k1: D<N>, x: D<N>) -> [D<N>; 2] {
    let c = D::<N>::c;
    if a {
        let cc = k1 * (1.0 / 6.0);
        let d = m * m * (c(3.0) - m);
        [
            cc * (x * (x * (x - m * 3.0) + d)),
            cc * ((x * 3.0) * (x - (m + m)) + d),
        ]
    } else {
        let e = k1 * m * m * m * (1.0 / 6.0);
        [e * (c(1.0) - x), -e]
    }
}

/// The two constants of `naca5_constants` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca5ConstantsU<T> {
    /// The place `m` of the junction.
    pub m: Field<T>,
    /// The constant `k1`.
    pub k1: Field<T>,
}

/// The two outputs of `naca5_camber` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca5CamberU<T> {
    /// The height of the camber line.
    pub yc: Field<T>,
    /// The slope of the camber line.
    pub slope: Field<T>,
}

/// The four outputs of `naca5_surface` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca5SurfaceU<T> {
    /// The `x` of the upper point.
    pub xu: Field<T>,
    /// The `y` of the upper point.
    pub yu: Field<T>,
    /// The `x` of the lower point.
    pub xl: Field<T>,
    /// The `y` of the lower point.
    pub yl: Field<T>,
}

fn constants_parts<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    strict: bool,
) -> Result<Parts<T, 2, 2>, UncertainError> {
    let names = ["design_cl", "p"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [cl, p] = *values;
    let y = naca5_constants(cl, p)?;
    let v = [cl.to_f64(), p.to_f64()];
    let d = consts_d(D::<2>::var(v[0], 0), D::var(v[1], 1), y[0].to_f64());
    let side = Side {
        grads: grads_of(&d),
        at_seam: [0.0; 2],
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [rg(0.0, 2.0, true), rg(0.05, 0.4, false)],
    };
    Ok(parts(y, &side, None, &inp, &r, strict))
}

/// The constants `[m, k1]` with standard deviations and the gradients `[d/d design_cl, d/dp]`
/// (a `_propagate` form).
///
/// # Usage
///
/// `values = [design_cl, p]` in the order of [`naca5_constants`]; `corr` is the correlation
/// matrix (identity when `None`). There is no interior seam. A `near_limit` warning names the
/// input within 2 standard deviations of a limit.
///
/// # Precision
///
/// The values are the plain results, bit for bit. `m` is the root of a bisection: its slope is
/// the implicit derivative of the equation `m (1 - sqrt(m / 3)) = p`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_constants`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_constants_propagate;
/// let r = naca5_constants_propagate(&[0.3_f64, 0.15], &[0.0, 0.005], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca5_constants_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca5_constants`] — the plain call.
///
/// # References
///
/// Same method as `naca5_constants`. Not complete: `naca5_constants` is not complete.
pub fn naca5_constants_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
) -> Result<[Propagated<T, 2>; 2], UncertainError> {
    all(constants_parts(values, std_devs, corr, true)?)
}

/// The constants `[m, k1]` from measured `design_cl` and `p`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca5_constants`].
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_constants`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_constants_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca5_constants_u(m(0.3_f64, 0.0), m(0.15, 0.005)).unwrap();
/// assert!(r.m.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca5_constants_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca5_constants`] — the plain call.
///
/// # References
///
/// Same method as `naca5_constants`. Not complete: `naca5_constants` is not complete.
pub fn naca5_constants_u<T: Float>(
    design_cl: Measured<T>,
    p: Measured<T>,
) -> Result<Naca5ConstantsU<T>, UncertainError> {
    let v = [design_cl.value(), p.value()];
    let s = [design_cl.std_dev(), p.std_dev()];
    let [m, k1] = fields(constants_parts(&v, &s, None, false)?)?;
    Ok(Naca5ConstantsU { m, k1 })
}

fn camber_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T, 3, 2>, UncertainError> {
    let names = ["design_cl", "p", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [cl, p, x] = *values;
    let y = naca5_camber(cl, p, x)?;
    let v = [cl.to_f64(), p.to_f64(), x.to_f64()];
    let m_v = naca5_constants(cl, p)?[0].to_f64();
    let [m, k1] = consts_d(D::<3>::var(v[0], 0), D::var(v[1], 1), m_v);
    let dx = D::<3>::var(v[2], 2);
    let a = v[2] < m_v;
    let side = |s: bool| Side {
        grads: grads_of(&line_side(s, m, k1, dx)),
        at_seam: vals_of(&line_side(s, m, k1, m)),
    };
    let seam = Seam {
        input: "x",
        dist: v[2] - m_v,
        grad: [-m.g[0], -m.g[1], 1.0],
        reason: "jump at the seam x = m",
        other: side(!a),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 2.0, true),
            rg(0.05, 0.4, false),
            rg(0.0, 1.0, false),
        ],
    };
    Ok(parts(y, &side(a), Some(&seam), &inp, &r, strict))
}

/// The camber line with standard deviations and the gradients `[d/d design_cl, d/dp, d/dx]`
/// (a `_propagate` form).
///
/// # Usage
///
/// `values = [design_cl, p, x]` in the order of [`naca5_camber`]. The seam `x = m(p)` is a
/// corner: within 2 standard deviations of it the result has the `near_limit` warning (input
/// `x`) and the full gradient of the side with the larger standard deviation.
///
/// # Precision
///
/// The values are the plain results, bit for bit; `m` has the implicit derivative of its
/// equation.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_camber`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_camber_propagate;
/// let r = naca5_camber_propagate(&[0.3_f64, 0.15, 0.5], &[0.01, 0.0, 0.0], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca5_camber_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca5_camber`] — the plain call.
///
/// # References
///
/// Same method as `naca5_camber`. Not complete: `naca5_camber` is not complete.
pub fn naca5_camber_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 2], UncertainError> {
    all(camber_parts(values, std_devs, corr, true)?)
}

/// The camber line from measured `design_cl`, `p` and `x`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca5_camber`].
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_camber`]; `Unavailable` when no output is left.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5::naca5_camber_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca5_camber_u(m(0.3_f64, 0.01), m(0.15, 0.0), m(0.5, 0.0)).unwrap();
/// assert!(r.yc.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca5_camber_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca5_camber`] — the plain call.
///
/// # References
///
/// Same method as `naca5_camber`. Not complete: `naca5_camber` is not complete.
pub fn naca5_camber_u<T: Float>(
    design_cl: Measured<T>,
    p: Measured<T>,
    x: Measured<T>,
) -> Result<Naca5CamberU<T>, UncertainError> {
    let v = [design_cl.value(), p.value(), x.value()];
    let s = [design_cl.std_dev(), p.std_dev(), x.std_dev()];
    let [yc, slope] = fields(camber_parts(&v, &s, None, false)?)?;
    Ok(Naca5CamberU { yc, slope })
}

fn surface_parts<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
    te: TrailingEdge,
    strict: bool,
) -> Result<Parts<T, 4, 4>, UncertainError> {
    let names = ["design_cl", "p", "t", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [cl, p, t, x] = *values;
    let y = naca5_surface(cl, p, t, x, te)?;
    let v = [cl.to_f64(), p.to_f64(), t.to_f64(), x.to_f64()];
    let m_v = naca5_constants(cl, p)?[0].to_f64();
    let [m, k1] = consts_d(D::<4>::var(v[0], 0), D::var(v[1], 1), m_v);
    let (dt, dx) = (D::<4>::var(v[2], 2), D::<4>::var(v[3], 3));
    let yt = thick(dt, dx, te.a4::<f64>());
    let yt_at = thick(dt, m, te.a4::<f64>());
    let a = v[3] < m_v;
    let side = |s: bool| {
        let [yc, sl] = line_side(s, m, k1, dx);
        let [ya, sa] = line_side(s, m, k1, m);
        Side {
            grads: grads_of(&surface_d(yt, yc, sl, dx)),
            at_seam: vals_of(&surface_d(yt_at, ya, sa, m)),
        }
    };
    let seam = Seam {
        input: "x",
        dist: v[3] - m_v,
        grad: [-m.g[0], -m.g[1], 0.0, 1.0],
        reason: "jump at the seam x = m",
        other: side(!a),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 2.0, true),
            rg(0.05, 0.4, false),
            rg(0.0, 1.0, true),
            rg(0.0, 1.0, false),
        ],
    };
    Ok(parts(y, &side(a), Some(&seam), &inp, &r, strict))
}

/// The four surface coordinates with standard deviations and the gradients
/// `[d/d design_cl, d/dp, d/dt, d/dx]` of each output (a `_propagate` form).
///
/// # Usage
///
/// `values = [design_cl, p, t, x]` in the order of [`naca5_surface`]; `te` stays exact. The seam
/// `x = m(p)` is a corner (see [`naca5_camber_propagate`]). At `x = 0` the slope in `x` of the
/// thickness is infinite: an output that has it is unavailable.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_surface`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca5::naca5_surface_propagate};
/// let r = naca5_surface_propagate(
///     &[0.3_f64, 0.15, 0.12, 0.5], &[0.0, 0.0, 0.01, 0.0], None, TrailingEdge::Open,
/// ).unwrap();
/// assert!(r[1].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca5_surface_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca5_surface`] — the plain call.
///
/// # References
///
/// Same method as `naca5_surface`. Not complete: `naca5_surface` is not complete.
pub fn naca5_surface_propagate<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
    te: TrailingEdge,
) -> Result<[Propagated<T, 4>; 4], UncertainError> {
    all(surface_parts(values, std_devs, corr, te, true)?)
}

/// The four surface coordinates from measured `design_cl`, `p`, `t` and `x`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca5_surface`]; `te` stays exact.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_surface`]; `Unavailable` when no output is left.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca5::naca5_surface_u};
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca5_surface_u(
///     m(0.3_f64, 0.0), m(0.15, 0.0), m(0.12, 0.01), m(0.5, 0.0), TrailingEdge::Open,
/// ).unwrap();
/// assert!(r.yu.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca5_surface_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca5_surface`] — the plain call.
///
/// # References
///
/// Same method as `naca5_surface`. Not complete: `naca5_surface` is not complete.
pub fn naca5_surface_u<T: Float>(
    design_cl: Measured<T>,
    p: Measured<T>,
    t: Measured<T>,
    x: Measured<T>,
    te: TrailingEdge,
) -> Result<Naca5SurfaceU<T>, UncertainError> {
    let v = [design_cl.value(), p.value(), t.value(), x.value()];
    let s = [design_cl.std_dev(), p.std_dev(), t.std_dev(), x.std_dev()];
    let [xu, yu, xl, yl] = fields(surface_parts(&v, &s, None, te, false)?)?;
    Ok(Naca5SurfaceU { xu, yu, xl, yl })
}
