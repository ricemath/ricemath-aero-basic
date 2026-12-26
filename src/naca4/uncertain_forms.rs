//! The uncertain forms of `naca4_thickness`: `naca4_thickness_u` and
//! `naca4_thickness_propagate`.

use super::{TrailingEdge, naca4_thickness};
use crate::float::Float;
use crate::uncertain::{
    Inputs, Measured, Propagated, Range, Uncertain, UncertainError, assemble, corr_f64, std_devs_of,
};

/// The gradient `[d/dt, d/dx]` of the half thickness, in f64 (infinite in `x` at `x = 0`).
fn thickness_gradient(t: f64, x: f64, te: TrailingEdge) -> [f64; 2] {
    let a4 = te.a4::<f64>();
    let poly = x * (-0.1260 + x * (-0.3516 + x * (0.2843 + x * a4)));
    let dpoly = -0.1260 + x * (-0.7032 + x * (0.8529 + x * 4.0 * a4));
    let root = x.sqrt();
    let dx = if x > 0.0 {
        5.0 * t * (0.2969 / (2.0 * root) + dpoly)
    } else {
        f64::INFINITY
    };
    [5.0 * (0.2969 * root + poly), dx]
}

/// The pieces of a thickness call: value, gradient, inputs, correlation.
type ThicknessCore<T> = (T, [f64; 2], Inputs<2>, [[f64; 2]; 2]);

/// Shared part of the thickness forms.
fn naca4_thickness_core<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    te: TrailingEdge,
) -> Result<ThicknessCore<T>, UncertainError> {
    let names = ["t", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [t, x] = *values;
    let y = naca4_thickness(t, x, te)?;
    let v = [t.to_f64(), x.to_f64()];
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: true,
            },
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: false,
            },
        ],
    };
    Ok((y, thickness_gradient(v[0], v[1], te), inp, r))
}

/// The half thickness with its standard deviation and the gradient `[d/dt, d/dx]`
/// (a `_propagate` form).
///
/// # Usage
///
/// `values = [t, x]` and `std_devs` in the order of [`naca4_thickness`]; `te` stays exact.
/// `corr` is the correlation matrix (identity when `None`). The gradient is the full partial
/// derivative of both inputs. At `x = 0` the slope in `x` is infinite: the function gives
/// `Unavailable` naming `x`. A `near_limit` warning names `t` or `x` near its limit.
///
/// # Precision
///
/// The value is the plain result, bit for bit. The derivatives are exact formulas in `f64`,
/// rounded once to `T`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_thickness`]; `BadStdDev`; `BadCorrelation`; `Unavailable`
/// at `x = 0`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_thickness_propagate};
/// let r = naca4_thickness_propagate(&[0.12_f64, 0.3], &[0.0, 0.01], None, TrailingEdge::Open)
///     .unwrap();
/// assert!(r.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca4_thickness_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca4_thickness`] — the plain call.
///
/// # References
///
/// Same method as `naca4_thickness`. Not complete: `naca4_thickness` is not complete.
pub fn naca4_thickness_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    te: TrailingEdge,
) -> Result<Propagated<T, 2>, UncertainError> {
    let (y, g, inp, r) = naca4_thickness_core(values, std_devs, corr, te)?;
    assemble(y, g, &inp, &r, true)
}

/// The half thickness from measured inputs: `t` and `x`, each with a standard deviation.
///
/// # Usage
///
/// One [`Measured`] for `t` and one for `x`, in the order of [`naca4_thickness`]; `te` stays
/// exact. Only an input with a standard deviation above 0 can make the result unavailable: at
/// `x = 0` with `x` uncertain the slope is infinite and the function gives an error. A
/// `near_limit` warning names the input within 2 standard deviations of a limit.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the standard deviation is calculated in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca4_thickness`]; `Unavailable` as above.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::{TrailingEdge, naca4::naca4_thickness_u};
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca4_thickness_u(m(0.12_f64, 0.0), m(0.3, 0.01), TrailingEdge::Open).unwrap();
/// assert!(r.std_dev > 0.0 && r.warning.is_none());
/// ```
///
/// # How it fits
///
/// The plain call is [`naca4_thickness`]; [`naca4_thickness_propagate`] gives the gradient.
///
/// # See also
///
/// - [`naca4_thickness`] — the plain call.
///
/// # References
///
/// Same method as `naca4_thickness`. Not complete: `naca4_thickness` is not complete.
pub fn naca4_thickness_u<T: Float>(
    t: Measured<T>,
    x: Measured<T>,
    te: TrailingEdge,
) -> Result<Uncertain<T>, UncertainError> {
    let values = [t.value(), x.value()];
    let sds = [t.std_dev(), x.std_dev()];
    let (y, g, inp, r) = naca4_thickness_core(&values, &sds, None, te)?;
    Ok(assemble(y, g, &inp, &r, false)?.output)
}
