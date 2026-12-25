//! The uncertain forms of `elliptic_wing`: `elliptic_wing_u` and `elliptic_wing_propagate`.

use super::elliptic_wing;
use crate::float::Float;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, UncertainError, assemble, corr_f64, std_devs_of,
};

/// The two outputs of [`elliptic_wing_u`]: the lift coefficient and the induced drag coefficient.
#[derive(Debug, Clone, Copy, PartialEq)]
#[must_use]
pub struct EllipticWingU<T> {
    /// The lift coefficient.
    pub cl: Field<T>,
    /// The induced drag coefficient.
    pub cdi: Field<T>,
}

/// The gradients `[d/d aspect_ratio, d/d a0, d/d alpha]` of `cl` and `cdi`, in f64.
fn elliptic_gradients(ar: f64, a0: f64, alpha: f64) -> ([f64; 3], [f64; 3]) {
    let pi = core::f64::consts::PI;
    let pa = pi * ar;
    let d = 1.0 + a0 / pa;
    let cl = a0 * alpha / d;
    let cl_r = a0 * a0 * alpha / (pi * ar * ar * d * d);
    let cl_a = alpha / (d * d);
    let cl_al = a0 / d;
    let g_cl = [cl_r, cl_a, cl_al];
    let cdi_of = |dc: f64| 2.0 * cl * dc / pa;
    let g_cdi = [
        cdi_of(cl_r) - cl * cl / (pa * ar),
        cdi_of(cl_a),
        cdi_of(cl_al),
    ];
    (g_cl, g_cdi)
}

/// The two outputs of [`elliptic_wing`] with their standard deviations and gradients (a
/// `_propagate` form).
///
/// # Usage
///
/// `values` and `std_devs` hold the inputs `[aspect_ratio, a0, alpha]` in the order of
/// [`elliptic_wing`]. `corr` is the correlation matrix (identity when `None`); it must be
/// symmetric with unit diagonal and positive semidefinite. Each gradient holds the full partial
/// derivative of every input, also of an exact one (`std_dev` 0). Output order: `[CL, CDi]`.
///
/// # Precision
///
/// The derivatives are exact formulas, calculated in `f64` and rounded once to `T`. The values
/// are those of the plain call, bit for bit.
///
/// # Errors
///
/// `Plain` with the error of [`elliptic_wing`]; `BadStdDev` naming the input; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::elliptic_wing_propagate;
/// let [cl, _cdi] = elliptic_wing_propagate(&[8.0_f64, 6.3, 0.1], &[0.0, 0.0, 0.01], None)
///     .unwrap();
/// assert!(cl.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`elliptic_wing_u`] for the call with one measured number for each input.
///
/// # See also
///
/// - [`elliptic_wing`] — the plain call.
///
/// # References
///
/// Same method as `elliptic_wing`. Not complete: `elliptic_wing` is not complete.
pub fn elliptic_wing_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 2], UncertainError> {
    let names = ["aspect_ratio", "a0", "alpha"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [ar, a0, al] = *values;
    let [cl, cdi] = elliptic_wing(ar, a0, al)?;
    let v = [ar.to_f64(), a0.to_f64(), al.to_f64()];
    let (g_cl, g_cdi) = elliptic_gradients(v[0], v[1], v[2]);
    let inf = f64::INFINITY;
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            Range {
                lo: 0.0,
                hi: inf,
                lo_open: true,
            },
            Range {
                lo: 0.0,
                hi: inf,
                lo_open: true,
            },
            Range {
                lo: -inf,
                hi: inf,
                lo_open: false,
            },
        ],
    };
    Ok([
        assemble(cl, g_cl, &inp, &r, true)?,
        assemble(cdi, g_cdi, &inp, &r, true)?,
    ])
}

/// Gives `[CL, CDi]` of an elliptic wing from measured inputs, each with a standard deviation.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`elliptic_wing`]. Each output is a
/// [`Field`]. A `near_limit` warning names `aspect_ratio` or `a0` when its nominal value is
/// within 2 standard deviations of 0. The function has no seam and no point without a slope.
///
/// # Precision
///
/// The values are those of the plain call, bit for bit; the standard deviation is calculated
/// in `f64` from exact derivatives and rounded once to `T`.
///
/// # Errors
///
/// `Plain` with the error of [`elliptic_wing`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::lifting_line::elliptic_wing_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = elliptic_wing_u(m(8.0_f64, 0.0), m(6.3, 0.0), m(0.1, 0.01)).unwrap();
/// assert!(r.cl.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// The plain call is [`elliptic_wing`]; [`elliptic_wing_propagate`] gives the gradient too.
///
/// # See also
///
/// - [`elliptic_wing`] — the plain call.
///
/// # References
///
/// Same method as `elliptic_wing`. Not complete: `elliptic_wing` is not complete.
pub fn elliptic_wing_u<T: Float>(
    aspect_ratio: Measured<T>,
    a0: Measured<T>,
    alpha: Measured<T>,
) -> Result<EllipticWingU<T>, UncertainError> {
    let values = [aspect_ratio.value(), a0.value(), alpha.value()];
    let sds = [aspect_ratio.std_dev(), a0.std_dev(), alpha.std_dev()];
    let [cl, cdi] = elliptic_wing_propagate(&values, &sds, None)?;
    Ok(EllipticWingU {
        cl: Ok(cl.output),
        cdi: Ok(cdi.output),
    })
}
