//! The uncertain forms of `naca5_reflex_camber`. The designation stays exact. The seam `x = m`
//! of the mean line is a corner: the value and the slope are continuous there.

use super::{CL_TABLE, constants_of, naca5_reflex_camber};
use crate::dual::Dual;
use crate::float::Float;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, UncertainError, corr_f64, std_devs_of,
};
use crate::uncertain_multi::{Parts, Seam, Side, all, fields, grads_of, parts, vals_of};

type D = Dual<2>;

/// The mean line on the side `a` (`x < m`) or the other side.
fn side_d(a: bool, k1s: D, x: D, m: f64, ratio: f64) -> [D; 2] {
    let om = 1.0 - m;
    let common = ratio * om * om * om + m * m * m;
    let aa = x - D::c(m);
    let (cube, sq) = if a {
        (aa * aa * aa, aa * aa)
    } else {
        (aa * aa * aa * ratio, aa * aa * ratio)
    };
    let k = k1s * (1.0 / 6.0);
    [
        k * (cube - x * common + D::c(m * m * m)),
        k * (sq * 3.0 - D::c(common)),
    ]
}

/// The two outputs of `naca5_reflex_camber` with standard deviations.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca5ReflexCamberU<T> {
    /// The height of the camber line.
    pub yc: Field<T>,
    /// The slope of the camber line.
    pub slope: Field<T>,
}

fn reflex_parts<T: Float>(
    designation: u16,
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    strict: bool,
) -> Result<Parts<T, 2, 2>, UncertainError> {
    let names = ["design_cl", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [cl, x] = *values;
    let y = naca5_reflex_camber(designation, cl, x)?;
    let [m, k1, ratio] = constants_of::<f64>(designation)?;
    let v = [cl.to_f64(), x.to_f64()];
    let k1s = D::var(v[0], 0) * (k1 / CL_TABLE);
    let dx = D::var(v[1], 1);
    let a = v[1] < m;
    let side = |s: bool| Side {
        grads: grads_of(&side_d(s, k1s, dx, m, ratio)),
        at_seam: vals_of(&side_d(s, k1s, D::c(m), m, ratio)),
    };
    let seam = Seam {
        input: "x",
        dist: v[1] - m,
        grad: [0.0, 1.0],
        reason: "jump at the seam x = m",
        other: side(!a),
    };
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            Range {
                lo: 0.0,
                hi: 2.0,
                lo_open: true,
            },
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: false,
            },
        ],
    };
    Ok(parts(y, &side(a), Some(&seam), &inp, &r, strict))
}

/// The reflexed camber line with standard deviations and the gradients `[d/d design_cl, d/dx]`
/// (a `_propagate` form).
///
/// # Usage
///
/// `values = [design_cl, x]` in the order of [`naca5_reflex_camber`] after the exact
/// `designation`. The seam `x = m` is a corner: within 2 standard deviations of it the result
/// has the `near_limit` warning (input `x`) and the full gradient of the side with the larger
/// standard deviation.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_reflex_camber`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5_reflexed::naca5_reflex_camber_propagate;
/// let r = naca5_reflex_camber_propagate(231, &[0.3_f64, 0.5], &[0.01, 0.0], None).unwrap();
/// assert!(r[0].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca5_reflex_camber_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca5_reflex_camber`] — the plain call.
pub fn naca5_reflex_camber_propagate<T: Float>(
    designation: u16,
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
) -> Result<[Propagated<T, 2>; 2], UncertainError> {
    all(reflex_parts(designation, values, std_devs, corr, true)?)
}

/// The reflexed camber line from measured `design_cl` and `x`.
///
/// # Usage
///
/// The exact `designation`, then one [`Measured`] for `design_cl` and one for `x`.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations use `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca5_reflex_camber`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca5_reflexed::naca5_reflex_camber_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca5_reflex_camber_u(231, m(0.3_f64, 0.01), m(0.5, 0.0)).unwrap();
/// assert!(r.yc.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca5_reflex_camber_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca5_reflex_camber`] — the plain call.
pub fn naca5_reflex_camber_u<T: Float>(
    designation: u16,
    design_cl: Measured<T>,
    x: Measured<T>,
) -> Result<Naca5ReflexCamberU<T>, UncertainError> {
    let v = [design_cl.value(), x.value()];
    let s = [design_cl.std_dev(), x.std_dev()];
    let [yc, slope] = fields(reflex_parts(designation, &v, &s, None, false)?)?;
    Ok(Naca5ReflexCamberU { yc, slope })
}
