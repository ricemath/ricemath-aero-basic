//! The uncertain forms of `joukowski_point`, `joukowski_lift` and `joukowski_cp`. The chord of
//! the lift is `2 - x(theta*)` where `theta*` is the root of `dx/dtheta = 0` (found by
//! bisection): `x` is stationary in `theta` there, so the implicit derivative of that equation
//! leaves only the explicit slopes. The pressure has no slope at the trailing edge
//! `theta = -beta` (the formula is 0/0 there and the slope depends on the direction).

use super::{dx, joukowski_cp, joukowski_lift, joukowski_point};
use crate::dual::Dual;
use crate::float::Float;
use crate::solve::bisect;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, Uncertain, UncertainError, corr_f64, std_devs_of,
};
use crate::uncertain_multi::{Parts, Seam, Side, all, fields, grads_of, parts, vals_of};

type D<const N: usize> = Dual<N>;

const fn rg(lo: f64, hi: f64) -> Range {
    Range {
        lo,
        hi,
        lo_open: false,
    }
}

fn hypot<const N: usize>(a: D<N>, b: D<N>) -> D<N> {
    (a * a + b * b).sqrt()
}

/// `[xi, eta]` of the circle point and the radius.
fn circle_d<const N: usize>(mux: D<N>, muy: D<N>, theta: D<N>) -> ([D<N>; 2], D<N>) {
    let r = hypot(mux + D::c(1.0), muy);
    ([r * theta.cos() - mux, muy + r * theta.sin()], r)
}

fn map_d<const N: usize>(xi: D<N>, eta: D<N>) -> [D<N>; 2] {
    let d = xi * xi + eta * eta;
    [xi + xi / d, eta - eta / d]
}

fn offsets<const N: usize>(names: [&'static str; N]) -> [&'static str; N] {
    names
}

/// The two coordinates of `joukowski_point` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct JoukowskiPointU<T> {
    /// The `x` of the point.
    pub x: Field<T>,
    /// The `y` of the point.
    pub y: Field<T>,
}

/// The three outputs of `joukowski_lift` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct JoukowskiLiftU<T> {
    /// The lift coefficient.
    pub cl: Field<T>,
    /// The chord.
    pub chord: Field<T>,
    /// The circulation.
    pub gamma: Field<T>,
}

fn point_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T, 3, 2>, UncertainError> {
    let names = offsets(["mux", "muy", "theta"]);
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [mux, muy, theta] = *values;
    let y = joukowski_point(mux, muy, theta)?;
    let v = [mux.to_f64(), muy.to_f64(), theta.to_f64()];
    let ([xi, eta], _) = circle_d(D::<3>::var(v[0], 0), D::var(v[1], 1), D::var(v[2], 2));
    let side = Side {
        grads: grads_of(&map_d(xi, eta)),
        at_seam: [0.0; 2],
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 0.5),
            rg(0.0, 0.5),
            rg(f64::NEG_INFINITY, f64::INFINITY),
        ],
    };
    Ok(parts(y, &side, None, &inp, &r, strict))
}

/// The point of the airfoil surface with standard deviations and the gradients
/// `[d/dmux, d/dmuy, d/dtheta]` of each coordinate (a `_propagate` form).
///
/// # Usage
///
/// `values = [mux, muy, theta]` in the order of [`joukowski_point`]; `corr` is the correlation
/// matrix (identity when `None`). There is no seam. A `near_limit` warning names `mux` or `muy`
/// within 2 standard deviations of a limit.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_point`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_point_propagate;
/// let r = joukowski_point_propagate(&[0.1_f64, 0.1, 1.0], &[0.0, 0.0, 0.01], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`joukowski_point_u`] for one measured number for each input.
///
/// # See also
///
/// - [`joukowski_point`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_point`.
pub fn joukowski_point_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 2], UncertainError> {
    all(point_parts(values, std_devs, corr, true)?)
}

/// The point of the airfoil surface from measured `mux`, `muy` and `theta`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`joukowski_point`].
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_point`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_point_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = joukowski_point_u(m(0.1_f64, 0.0), m(0.1, 0.0), m(1.0, 0.01)).unwrap();
/// assert!(r.x.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`joukowski_point_propagate`] gives the gradients.
///
/// # See also
///
/// - [`joukowski_point`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_point`.
pub fn joukowski_point_u<T: Float>(
    mux: Measured<T>,
    muy: Measured<T>,
    theta: Measured<T>,
) -> Result<JoukowskiPointU<T>, UncertainError> {
    let v = [mux.value(), muy.value(), theta.value()];
    let s = [mux.std_dev(), muy.std_dev(), theta.std_dev()];
    let [x, y] = fields(point_parts(&v, &s, None, false)?)?;
    Ok(JoukowskiPointU { x, y })
}

fn lift_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T, 3, 3>, UncertainError> {
    let names = offsets(["mux", "muy", "alpha"]);
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [mux, muy, alpha] = *values;
    let y = joukowski_lift(mux, muy, alpha)?;
    let v = [mux.to_f64(), muy.to_f64(), alpha.to_f64()];
    let (dmx, dmy, da) = (D::<3>::var(v[0], 0), D::var(v[1], 1), D::var(v[2], 2));
    let (_, radius) = circle_d(dmx, dmy, D::c(0.0));
    let beta = dmy.atan2(dmx + D::c(1.0));
    let gamma = radius * (da + beta).sin() * (4.0 * core::f64::consts::PI);
    let rv = radius.v;
    let th = bisect(
        |t: f64| dx(v[0], v[1], rv, t),
        core::f64::consts::FRAC_PI_2,
        3.0 * core::f64::consts::FRAC_PI_2,
    )?;
    let ([xi, eta], _) = circle_d(dmx, dmy, D::c(th));
    let chord = D::c(2.0) - map_d(xi, eta)[0];
    let cl = (gamma + gamma) / chord;
    let d = [cl, chord, gamma];
    let side = Side {
        grads: grads_of(&d),
        at_seam: vals_of(&d),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 0.5),
            rg(0.0, 0.5),
            rg(f64::NEG_INFINITY, f64::INFINITY),
        ],
    };
    Ok(parts(y, &side, None, &inp, &r, strict))
}

/// The lift of the airfoil with standard deviations and the gradients
/// `[d/dmux, d/dmuy, d/dalpha]` of each output (a `_propagate` form).
///
/// # Usage
///
/// `values = [mux, muy, alpha]` in the order of [`joukowski_lift`]; `corr` is the correlation
/// matrix (identity when `None`). There is no interior seam.
///
/// # Precision
///
/// The values are the plain results, bit for bit. The place of the front edge is the root of a
/// bisection: the thickness is stationary there, so the implicit derivative of that equation
/// leaves the explicit slopes of the formula.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_lift`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_lift_propagate;
/// let r = joukowski_lift_propagate(&[0.1_f64, 0.1, 0.05], &[0.0, 0.0, 0.01], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`joukowski_lift_u`] for one measured number for each input.
///
/// # See also
///
/// - [`joukowski_lift`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_lift`.
pub fn joukowski_lift_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 3], UncertainError> {
    all(lift_parts(values, std_devs, corr, true)?)
}

/// The lift of the airfoil from measured `mux`, `muy` and `alpha`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`joukowski_lift`].
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_lift`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_lift_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = joukowski_lift_u(m(0.1_f64, 0.0), m(0.1, 0.0), m(0.05, 0.01)).unwrap();
/// assert!(r.cl.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`joukowski_lift_propagate`] gives the gradients.
///
/// # See also
///
/// - [`joukowski_lift`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_lift`.
pub fn joukowski_lift_u<T: Float>(
    mux: Measured<T>,
    muy: Measured<T>,
    alpha: Measured<T>,
) -> Result<JoukowskiLiftU<T>, UncertainError> {
    let v = [mux.value(), muy.value(), alpha.value()];
    let s = [mux.std_dev(), muy.std_dev(), alpha.std_dev()];
    let [cl, chord, gamma] = fields(lift_parts(&v, &s, None, false)?)?;
    Ok(JoukowskiLiftU { cl, chord, gamma })
}

fn cp_parts<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
    strict: bool,
) -> Result<Parts<T, 4, 1>, UncertainError> {
    let names = offsets(["mux", "muy", "alpha", "theta"]);
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [mux, muy, alpha, theta] = *values;
    let y = joukowski_cp(mux, muy, alpha, theta)?;
    let v = [mux.to_f64(), muy.to_f64(), alpha.to_f64(), theta.to_f64()];
    let (dmx, dmy) = (D::<4>::var(v[0], 0), D::var(v[1], 1));
    let (da, dt) = (D::<4>::var(v[2], 2), D::var(v[3], 3));
    let ([xi, eta], _) = circle_d(dmx, dmy, dt);
    let beta = dmy.atan2(dmx + D::c(1.0));
    let q = ((dt - da).sin() + (da + beta).sin()) * 2.0;
    let (xx, ee) = (xi * xi, eta * eta);
    let dd = hypot((xx - ee) - D::c(1.0), xi * eta * 2.0) / (xx + ee);
    let vel = q / dd;
    let cp = D::c(1.0) - vel * vel;
    let grads = grads_of(&[cp]);
    let side = Side {
        grads,
        at_seam: [0.0],
    };
    // The trailing edge `theta = -beta` (modulo 2 pi): no single slope.
    let two_pi = 2.0 * core::f64::consts::PI;
    let raw = v[3] + beta.v;
    let dist = raw - two_pi * libm::round(raw / two_pi);
    let seam = Seam {
        input: "theta",
        dist,
        grad: [beta.g[0], beta.g[1], 0.0, 1.0],
        reason: "no single slope near the trailing edge theta = -beta",
        other: Side {
            grads,
            at_seam: [f64::INFINITY],
        },
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            rg(0.0, 0.5),
            rg(0.0, 0.5),
            rg(f64::NEG_INFINITY, f64::INFINITY),
            rg(f64::NEG_INFINITY, f64::INFINITY),
        ],
    };
    Ok(parts([y], &side, Some(&seam), &inp, &r, strict))
}

/// The pressure coefficient with its standard deviation and the gradient
/// `[d/dmux, d/dmuy, d/dalpha, d/dtheta]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [mux, muy, alpha, theta]` in the order of [`joukowski_cp`]; `corr` is the
/// correlation matrix (identity when `None`). At the trailing edge `theta = -beta` the formula
/// is 0/0 and the slope depends on the direction: within 2 standard deviations of that point
/// the function gives an error `Unavailable` that names `theta`.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_cp`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_cp_propagate;
/// let r = joukowski_cp_propagate(&[0.1_f64, 0.1, 0.05, 1.0], &[0.0, 0.0, 0.0, 0.01], None)
///     .unwrap();
/// assert!(r.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`joukowski_cp_u`] for one measured number for each input.
///
/// # See also
///
/// - [`joukowski_cp`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_cp`.
pub fn joukowski_cp_propagate<T: Float>(
    values: &[T; 4],
    std_devs: &[T; 4],
    corr: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    let [p] = all(cp_parts(values, std_devs, corr, true)?)?;
    Ok(p)
}

/// The pressure coefficient from measured `mux`, `muy`, `alpha` and `theta`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`joukowski_cp`]. Near the trailing edge
/// (see [`joukowski_cp_propagate`]) the function gives an error.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the standard deviation uses `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`joukowski_cp`]; `Unavailable` near the trailing edge.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::joukowski::joukowski_cp_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = joukowski_cp_u(m(0.1_f64, 0.0), m(0.1, 0.0), m(0.05, 0.0), m(1.0, 0.01)).unwrap();
/// assert!(r.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`joukowski_cp_propagate`] gives the gradient.
///
/// # See also
///
/// - [`joukowski_cp`] — the plain call.
///
/// # References
///
/// Same method as `joukowski_cp`.
pub fn joukowski_cp_u<T: Float>(
    mux: Measured<T>,
    muy: Measured<T>,
    alpha: Measured<T>,
    theta: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let v = [mux.value(), muy.value(), alpha.value(), theta.value()];
    let s = [
        mux.std_dev(),
        muy.std_dev(),
        alpha.std_dev(),
        theta.std_dev(),
    ];
    let [p] = cp_parts(&v, &s, None, false)?;
    Ok(p?.output)
}
