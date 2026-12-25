//! The uncertain forms of the NACA 6-series mean line: `naca6_mean_line_g_h_u`,
//! `naca6_mean_line_u` and their `_propagate` forms.

use super::{naca6_mean_line, naca6_mean_line_g_h};
use crate::float::Float;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, Unavailable, UncertainError, assemble, corr_f64,
    std_devs_of,
};

/// The two constants of the mean line, each with its standard deviation.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca6GhU<T> {
    /// The constant `g`.
    pub g: Field<T>,
    /// The constant `h`.
    pub h: Field<T>,
}

/// The height and the slope of the mean line, each with its standard deviation.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Naca6MeanLineU<T> {
    /// The height `yc`.
    pub yc: Field<T>,
    /// The slope `dyc/dx`; unavailable near `x = a`.
    pub slope: Field<T>,
}

/// An output that is unavailable becomes an `Err` field; any other error stays an error.
fn field<T: Float, const N: usize>(
    r: Result<Propagated<T, N>, UncertainError>,
) -> Result<Field<T>, UncertainError> {
    match r {
        Ok(p) => Ok(Ok(p.output)),
        Err(UncertainError::Unavailable(u)) => Ok(Err(u)),
        Err(e) => Err(e),
    }
}

/// `t ln t` with the limit 0.
fn t_ln_t(t: f64) -> f64 {
    if t == 0.0 { 0.0 } else { t * libm::log(t) }
}

/// `t ln |t|` with the limit 0.
fn t_ln_abs(t: f64) -> f64 {
    if t == 0.0 {
        0.0
    } else {
        t * libm::log(libm::fabs(t))
    }
}

/// `ln |t|`, `-infinity` at 0.
fn ln_abs(t: f64) -> f64 {
    if t == 0.0 {
        f64::NEG_INFINITY
    } else {
        libm::log(libm::fabs(t))
    }
}

/// `[g, h]` and their derivatives in `a`.
fn gh_with_slopes(a: f64) -> ([f64; 2], [f64; 2]) {
    let oma = 1.0 - a;
    let ln_a = if a == 0.0 { 0.0 } else { libm::log(a) };
    let t = a * a * (0.5 * ln_a - 0.25);
    let dt = a * ln_a;
    let g = -(t + 0.25) / oma;
    let dg = -dt / oma - (t + 0.25) / (oma * oma);
    let ln_oma = libm::log(oma);
    let h = 0.5 * oma * ln_oma - 0.25 * oma + g;
    let dh = -0.5 * ln_oma - 0.25 + dg;
    ([g, h], [dg, dh])
}

fn range_a() -> Range {
    Range {
        lo: 0.0,
        hi: 1.0,
        lo_open: false,
    }
}

/// The constants `[g, h]` with their standard deviations and the gradient in `a` (a
/// `_propagate` form).
///
/// # Usage
///
/// `values = [a]`, `std_devs = [sd]` as for [`naca6_mean_line_g_h`]; `corr` is the correlation
/// matrix (identity when `None`). A `near_limit` warning names `a` near 0 or near 1.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca6_mean_line_g_h`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::naca6_mean_line_g_h_propagate;
/// let [g, _h] = naca6_mean_line_g_h_propagate(&[0.8_f64], &[0.01], None).unwrap();
/// assert!(g.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca6_mean_line_g_h_u`] for one measured number.
///
/// # See also
///
/// - [`naca6_mean_line_g_h`] — the plain call.
///
/// # References
///
/// Same method as `naca6_mean_line_g_h`.
pub fn naca6_mean_line_g_h_propagate<T: Float>(
    values: &[T; 1],
    std_devs: &[T; 1],
    corr: Option<&[[T; 1]; 1]>,
) -> Result<[Propagated<T, 1>; 2], UncertainError> {
    let names = ["a"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [a] = *values;
    let [g, h] = naca6_mean_line_g_h(a)?;
    let (_, d) = gh_with_slopes(a.to_f64());
    let inp = Inputs {
        names,
        values: [a.to_f64()],
        std_devs: u,
        ranges: [range_a()],
    };
    Ok([
        assemble(g, [d[0]], &inp, &r, true)?,
        assemble(h, [d[1]], &inp, &r, true)?,
    ])
}

/// The constants `[g, h]` of the mean line from a measured `a`.
///
/// # Usage
///
/// One [`Measured`] for `a`. A `near_limit` warning names `a` within 2 standard deviations of
/// 0 or 1.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations are calculated in
/// `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca6_mean_line_g_h`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::naca6_mean_line_g_h_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let r = naca6_mean_line_g_h_u(Measured::new(0.8_f64, 0.01).unwrap()).unwrap();
/// assert!(r.g.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca6_mean_line_g_h_propagate`] gives the gradient.
///
/// # See also
///
/// - [`naca6_mean_line_g_h`] — the plain call.
///
/// # References
///
/// Same method as `naca6_mean_line_g_h`.
pub fn naca6_mean_line_g_h_u<T: Float>(a: Measured<T>) -> Result<Naca6GhU<T>, UncertainError> {
    let [g, h] = naca6_mean_line_g_h_propagate(&[a.value()], &[a.std_dev()], None)?;
    Ok(Naca6GhU {
        g: Ok(g.output),
        h: Ok(h.output),
    })
}

/// The gradients `(yc, slope)` for `[a, design_cl, x]`; entries that are not finite are
/// `+infinity`.
fn mean_line_gradients(a: f64, cl: f64, x: f64) -> ([f64; 3], [f64; 3]) {
    let (gh, dgh) = gh_with_slopes(a);
    let (g, h, dg, dh) = (gh[0], gh[1], dgh[0], dgh[1]);
    let (oma, omx, ax) = (1.0 - a, 1.0 - x, a - x);
    let s = cl / (2.0 * core::f64::consts::PI * (a + 1.0));
    let ds = -s / (a + 1.0);
    let aln = t_ln_abs(ax);
    let oln = t_ln_t(omx);
    let n = 0.5 * ax * aln - 0.5 * omx * oln + 0.25 * omx * omx - 0.25 * ax * ax;
    let y = n / oma - t_ln_t(x) + g - h * x;
    let b = (oln - aln) / oma - libm::log(x) - 1.0 - h;
    let slope = s * b;
    let yc = s * y;
    let dyc_da = ds * y + s * (aln / oma + n / (oma * oma) + dg - dh * x);
    let ln_omx = if omx == 0.0 {
        f64::NEG_INFINITY
    } else {
        libm::log(omx)
    };
    let dsl_wrt_x = s * ((ln_abs(ax) - ln_omx) / oma - 1.0 / x);
    let db_da = -(ln_abs(ax) + 1.0) / oma + (oln - aln) / (oma * oma) - dh;
    let dsl_wrt_a = ds * b + s * db_da;
    (
        crate::dual::clean([dyc_da, yc / cl, slope]),
        crate::dual::clean([dsl_wrt_a, slope / cl, dsl_wrt_x]),
    )
}

/// The mean line `[yc, slope]` with standard deviations and both gradients `[d/da,
/// d/ddesign_cl, d/dx]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [a, design_cl, x]` in the order of [`naca6_mean_line`]. `corr` is the correlation
/// matrix (identity when `None`). The slope has no finite derivative at `x = a`, at `x = 1` in
/// `x`, and no usable linearisation within 2 standard deviations of `x = a`: the function
/// gives `Unavailable` then (for a `_propagate` form, the whole call). A `near_limit` warning
/// names the input near a limit.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca6_mean_line`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::naca6_mean_line_propagate;
/// let [yc, _s] =
///     naca6_mean_line_propagate(&[0.8_f64, 0.4, 0.5], &[0.0, 0.01, 0.01], None).unwrap();
/// assert!(yc.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`naca6_mean_line_u`] for one measured number for each input.
///
/// # See also
///
/// - [`naca6_mean_line`] — the plain call.
///
/// # References
///
/// Same method as `naca6_mean_line`.
pub fn naca6_mean_line_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 2], UncertainError> {
    let [yc, slope] = mean_line_parts(values, std_devs, corr, true)?;
    Ok([yc?, slope?])
}

type Parts<T> = [Result<Propagated<T, 3>, UncertainError>; 2];

/// Both outputs of a mean-line call; an output can be an `Unavailable` error.
fn mean_line_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T>, UncertainError> {
    let names = ["a", "design_cl", "x"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [a, cl, x] = *values;
    let [yc, slope] = naca6_mean_line(a, cl, x)?;
    let v = [a.to_f64(), cl.to_f64(), x.to_f64()];
    let (g_yc, g_slope) = mean_line_gradients(v[0], v[1], v[2]);
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            range_a(),
            Range {
                lo: 0.0,
                hi: 2.0,
                lo_open: true,
            },
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: true,
            },
        ],
    };
    // The slope has an infinite derivative at x = a: within 2 standard deviations of that
    // place (the worst case of the linked inputs) no correct standard deviation exists.
    let near_seam = (u[0] > 0.0 || u[2] > 0.0) && (v[2] - v[0]).abs() <= 2.0 * (u[0] + u[2]);
    let slope_out = if near_seam {
        Err(UncertainError::Unavailable(Unavailable {
            reason: "no finite slope for input x near x = a",
        }))
    } else {
        assemble(slope, g_slope, &inp, &r, strict)
    };
    Ok([assemble(yc, g_yc, &inp, &r, strict), slope_out])
}

/// The NACA 6-series mean line from measured inputs: `a`, `design_cl` and `x`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`naca6_mean_line`]. The slope is
/// unavailable (with a reason) within 2 standard deviations of `x = a`, or at `x = 1` with `x`
/// uncertain; `yc` stays normal. A `near_limit` warning names the input near a limit.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations are calculated in
/// `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`naca6_mean_line`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::naca6::naca6_mean_line_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = naca6_mean_line_u(m(0.8_f64, 0.0), m(0.4, 0.01), m(0.5, 0.01)).unwrap();
/// assert!(r.yc.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`naca6_mean_line_propagate`] gives the gradients.
///
/// # See also
///
/// - [`naca6_mean_line`] — the plain call.
///
/// # References
///
/// Same method as `naca6_mean_line`.
pub fn naca6_mean_line_u<T: Float>(
    a: Measured<T>,
    design_cl: Measured<T>,
    x: Measured<T>,
) -> Result<Naca6MeanLineU<T>, UncertainError> {
    let v = [a.value(), design_cl.value(), x.value()];
    let s = [a.std_dev(), design_cl.std_dev(), x.std_dev()];
    let [yc, slope] = mean_line_parts(&v, &s, None, false)?;
    let out = Naca6MeanLineU {
        yc: field(yc)?,
        slope: field(slope)?,
    };
    if let (Err(u), Err(_)) = (out.yc, out.slope) {
        return Err(UncertainError::Unavailable(u));
    }
    Ok(out)
}
