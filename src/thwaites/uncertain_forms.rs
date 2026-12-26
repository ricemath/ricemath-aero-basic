//! The uncertain forms of the Thwaites, Kays-Pantankar, Head and Ludwieg-Tillmann
//! correlations: a `_u` and a `_propagate` form beside each plain function.

use super::{
    head_entrainment_f_cb, head_h1_cb, kp_delta_star_ratio, kp_theta_ratio,
    kp_wall_shear_parameter, ludwieg_tillmann_cf, thwaites_h_cb, thwaites_l_cb, thwaites_lambda,
};
use crate::float::Float;
use crate::uncertain::{
    Inputs, Measured, Propagated, Range, Unavailable, Uncertain, UncertainError, Warning,
    WarningKind, assemble, corr_f64, std_devs_of,
};

/// A place where the formula changes: the step `s` of the value and the slopes of both sides.
struct Seam {
    at: f64,
    s: f64,
    g_lo: f64,
    g_hi: f64,
    reason: &'static str,
}

/// The result of a one-input function: the normal result, or the seam rule when the nominal
/// point is within 2 standard deviations of the seam (corner: `u + s`; jump: unavailable).
fn finish1<T: Float>(
    value: T,
    g: f64,
    inp: &Inputs<1>,
    seam: Option<Seam>,
    strict: bool,
) -> Result<Propagated<T, 1>, UncertainError> {
    let sd = inp.std_devs[0];
    if let Some(sm) = seam {
        if sd > 0.0 && (inp.values[0] - sm.at).abs() <= 2.0 * sd {
            let u = sm.g_lo.abs().max(sm.g_hi.abs()) * sd;
            if sm.s > 0.01 * u {
                return Err(UncertainError::Unavailable(Unavailable {
                    reason: sm.reason,
                }));
            }
            let side = if sm.g_lo.abs() >= sm.g_hi.abs() {
                sm.g_lo
            } else {
                sm.g_hi
            };
            let (total, grad) = if u > 0.0 {
                (u + sm.s, side * (u + sm.s) / u)
            } else {
                (sm.s, 0.0)
            };
            return Ok(Propagated {
                output: Uncertain {
                    value,
                    std_dev: T::from_f64(total),
                    warning: Some(Warning {
                        kind: WarningKind::NearLimit,
                        input: inp.names[0],
                    }),
                },
                gradient: [T::from_f64(grad)],
            });
        }
    }
    assemble(value, [g], inp, &[[1.0]], strict)
}

/// The one-input pieces: checks, inputs and correlation.
fn inputs1<T: Float>(
    name: &'static str,
    x: T,
    sd: T,
    corr: Option<&[[T; 1]; 1]>,
    range: Range,
) -> Result<(Inputs<1>, [[f64; 1]; 1]), UncertainError> {
    let names = [name];
    let u = std_devs_of(&names, &[sd])?;
    let r = corr_f64(corr)?;
    Ok((
        Inputs {
            names,
            values: [x.to_f64()],
            std_devs: u,
            ranges: [range],
        },
        r,
    ))
}

macro_rules! one_input {
    (
        $plain:ident, $prop:ident, $u:ident, $name:literal, $range:expr, $grad:expr, $seam:expr,
        $ex:literal, $what:literal
    ) => {
        #[doc = concat!("The ", $what, " with its standard deviation and the gradient `[d/d", $name, "]` (a `_propagate` form).")]
        ///
        /// # Usage
        ///
        #[doc = concat!("`values = [", $name, "]` and `std_devs` in the order of [`", stringify!($plain), "`]. `corr` is the correlation matrix (identity when `None`). The gradient is the exact partial derivative. A `near_limit` warning names `", $name, "` near its limit. Where the formula changes inside 2 standard deviations, a corner gives `u + s` with the warning and a jump gives `Unavailable`.")]
        ///
        /// # Precision
        ///
        /// The value is the plain result, bit for bit. The derivative is an exact formula in
        /// `f64`, rounded once to `T`.
        ///
        /// # Errors
        ///
        #[doc = concat!("`Plain` with the error of [`", stringify!($plain), "`]; `BadStdDev`; `BadCorrelation`; `Unavailable` at a jump.")]
        ///
        /// # Examples
        ///
        /// ```
        #[doc = concat!("use ricemath_aero_basic::thwaites::", stringify!($prop), ";")]
        #[doc = concat!("let r = ", stringify!($prop), "(&[", $ex, "_f64], &[0.001], None).unwrap();")]
        /// assert!(r.output.std_dev >= 0.0);
        /// ```
        ///
        /// # How it fits
        ///
        #[doc = concat!("Use [`", stringify!($u), "`] for one measured number.")]
        ///
        /// # See also
        ///
        #[doc = concat!("- [`", stringify!($plain), "`] — the plain call.")]
        pub fn $prop<T: Float>(
            values: &[T; 1],
            std_devs: &[T; 1],
            corr: Option<&[[T; 1]; 1]>,
        ) -> Result<Propagated<T, 1>, UncertainError> {
            let [x] = *values;
            let y = $plain(x)?;
            let (inp, _r) = inputs1($name, x, std_devs[0], corr, $range)?;
            let xv = inp.values[0];
            let seam_fn: Option<fn(f64) -> Seam> = $seam;
            finish1(y, $grad(xv), &inp, seam_fn.map(|f| f(xv)), true)
        }

        #[doc = concat!("The ", $what, " from a measured input.")]
        ///
        /// # Usage
        ///
        #[doc = concat!("One [`Measured`] for `", $name, "`. A `near_limit` warning names the input within 2 standard deviations of a limit or of a place where the formula changes.")]
        ///
        /// # Precision
        ///
        /// The value is the plain result, bit for bit; the standard deviation is calculated in
        /// `f64`.
        ///
        /// # Errors
        ///
        #[doc = concat!("`Plain` with the error of [`", stringify!($plain), "`]; `Unavailable` at a jump.")]
        ///
        /// # Examples
        ///
        /// ```
        #[doc = concat!("use ricemath_aero_basic::thwaites::", stringify!($u), ";")]
        /// use ricemath_aero_basic::uncertain::Measured;
        #[doc = concat!("let r = ", stringify!($u), "(Measured::new(", $ex, "_f64, 0.001).unwrap()).unwrap();")]
        /// assert!(r.std_dev >= 0.0);
        /// ```
        ///
        /// # How it fits
        ///
        #[doc = concat!("[`", stringify!($prop), "`] gives the gradient.")]
        ///
        /// # See also
        ///
        #[doc = concat!("- [`", stringify!($plain), "`] — the plain call.")]
        pub fn $u<T: Float>(x: Measured<T>) -> Result<Uncertain<T>, UncertainError> {
            Ok($prop(&[x.value()], &[x.std_dev()], None)?.output)
        }
    };
}

fn lcb_seam(x: f64) -> Seam {
    let lo = |l: f64| 0.22 + 1.57 * l - 1.8 * l * l;
    let hi = |l: f64| 0.22 + 1.402 * l + 0.018 * l / (l + 0.107);
    // The gradient of each side at the nominal point; the step at the seam.
    Seam {
        at: 0.0,
        s: (hi(0.0) - lo(0.0)).abs(),
        g_lo: 1.57 - 3.6 * x,
        g_hi: 1.402 + 0.018 * 0.107 / ((x + 0.107) * (x + 0.107)),
        reason: "jump in the output near lambda = 0",
    }
}

fn lcb_grad(l: f64) -> f64 {
    if l >= 0.0 {
        1.402 + 0.018 * 0.107 / ((l + 0.107) * (l + 0.107))
    } else {
        1.57 - 3.6 * l
    }
}

fn hcb_grad(l: f64) -> f64 {
    let z = 0.25 - l;
    let c = [4576.0, -3337.0, 854.0, -83.5, 4.14, 2.0];
    let (mut v, mut d) = (0.0, 0.0);
    for k in c {
        d = d * z + v;
        v = v * z + k;
    }
    -d
}

fn h1_lo_grad(h: f64) -> f64 {
    -1.287 * 0.8234 * libm::pow(h - 1.1, -2.287)
}

fn h1_hi_grad(h: f64) -> f64 {
    -3.064 * 1.5501 * libm::pow(h - 0.6778, -4.064)
}

fn h1_seam(h: f64) -> Seam {
    let lo = 3.3 + 0.8234 * libm::pow(1.6 - 1.1, -1.287);
    let hi = 3.3 + 1.5501 * libm::pow(1.6 - 0.6778, -3.064);
    Seam {
        at: 1.6,
        s: (hi - lo).abs(),
        g_lo: h1_lo_grad(h),
        g_hi: h1_hi_grad(h),
        reason: "jump in the output near h = 1.6",
    }
}

fn h1_grad(h: f64) -> f64 {
    if h <= 1.6 {
        h1_lo_grad(h)
    } else {
        h1_hi_grad(h)
    }
}

const LAMBDA_CB: Range = Range {
    lo: -0.09,
    hi: 0.1,
    lo_open: false,
};
const KP: Range = Range {
    lo: -12.0,
    hi: 12.0,
    lo_open: false,
};

one_input!(
    thwaites_l_cb,
    thwaites_l_cb_propagate,
    thwaites_l_cb_u,
    "lambda",
    LAMBDA_CB,
    lcb_grad,
    Some(lcb_seam),
    "0.02",
    "Thwaites shear function `l(lambda)`"
);
one_input!(
    thwaites_h_cb,
    thwaites_h_cb_propagate,
    thwaites_h_cb_u,
    "lambda",
    LAMBDA_CB,
    hcb_grad,
    None,
    "0.02",
    "Thwaites shape factor `H(lambda)`"
);
one_input!(
    kp_delta_star_ratio,
    kp_delta_star_ratio_propagate,
    kp_delta_star_ratio_u,
    "lambda",
    KP,
    |_l: f64| -1.0 / 120.0,
    None,
    "1.0",
    "displacement thickness ratio"
);
one_input!(
    kp_theta_ratio,
    kp_theta_ratio_propagate,
    kp_theta_ratio_u,
    "lambda",
    KP,
    |l: f64| -1.0 / 945.0 - 2.0 * l / 9072.0,
    None,
    "1.0",
    "momentum thickness ratio"
);
one_input!(
    kp_wall_shear_parameter,
    kp_wall_shear_parameter_propagate,
    kp_wall_shear_parameter_u,
    "lambda",
    KP,
    |_l: f64| 1.0 / 6.0,
    None,
    "1.0",
    "wall shear parameter"
);
one_input!(
    head_h1_cb,
    head_h1_cb_propagate,
    head_h1_cb_u,
    "h",
    Range {
        lo: 1.1,
        hi: f64::INFINITY,
        lo_open: true
    },
    h1_grad,
    Some(h1_seam),
    "2.0",
    "Head entrainment shape factor `H1(H)`"
);
one_input!(
    head_entrainment_f_cb,
    head_entrainment_f_cb_propagate,
    head_entrainment_f_cb_u,
    "h1",
    Range {
        lo: 3.0,
        hi: f64::INFINITY,
        lo_open: true
    },
    |h1: f64| 0.0306 * -0.6169 * libm::pow(h1 - 3.0, -1.6169),
    None,
    "4.0",
    "Head entrainment coefficient `F(H1)`"
);

/// The gradient `[d/dtheta, d/dnu, d/ddudx]` of the Thwaites parameter.
fn lambda_grad(theta: f64, nu: f64, dudx: f64) -> [f64; 3] {
    [
        2.0 * theta * dudx / nu,
        -theta * theta * dudx / (nu * nu),
        theta * theta / nu,
    ]
}

/// The Thwaites pressure-gradient parameter with its standard deviation and the gradient
/// `[d/dtheta, d/dnu, d/ddudx]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [theta, nu, dudx]` in the order of [`thwaites_lambda`]. `corr` is the correlation
/// matrix (identity when `None`). A `near_limit` warning names `theta` near 0 or `nu` near 0.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the gradient is exact, in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thwaites_lambda`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_lambda_propagate;
/// let r = thwaites_lambda_propagate(&[1e-3_f64, 1e-5, 2.0], &[1e-5, 0.0, 0.1], None).unwrap();
/// assert!(r.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`thwaites_lambda_u`] for one measured number for each input.
///
/// # See also
///
/// - [`thwaites_lambda`] — the plain call.
///
/// # References
///
/// Same method as `thwaites_lambda`.
pub fn thwaites_lambda_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    let names = ["theta", "nu", "dudx"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [theta, nu, dudx] = *values;
    let y = thwaites_lambda(theta, nu, dudx)?;
    let v = [theta.to_f64(), nu.to_f64(), dudx.to_f64()];
    let inf = f64::INFINITY;
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            Range {
                lo: 0.0,
                hi: inf,
                lo_open: false,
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
    assemble(y, lambda_grad(v[0], v[1], v[2]), &inp, &r, true)
}

/// The Thwaites pressure-gradient parameter from measured inputs.
///
/// # Usage
///
/// One [`Measured`] for `theta`, `nu` and `dudx`, in the order of [`thwaites_lambda`]. A
/// `near_limit` warning names the input within 2 standard deviations of a limit.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the standard deviation is calculated in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thwaites_lambda`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::thwaites_lambda_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = thwaites_lambda_u(m(1e-3_f64, 1e-5), m(1e-5, 0.0), m(2.0, 0.1)).unwrap();
/// assert!(r.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`thwaites_lambda_propagate`] gives the gradient.
///
/// # See also
///
/// - [`thwaites_lambda`] — the plain call.
///
/// # References
///
/// Same method as `thwaites_lambda`.
pub fn thwaites_lambda_u<T: Float>(
    theta: Measured<T>,
    nu: Measured<T>,
    dudx: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let v = [theta.value(), nu.value(), dudx.value()];
    let s = [theta.std_dev(), nu.std_dev(), dudx.std_dev()];
    Ok(thwaites_lambda_propagate(&v, &s, None)?.output)
}

/// The Ludwieg-Tillmann skin friction with its standard deviation and the gradient
/// `[d/dh, d/dre_theta]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [h, re_theta]` in the order of [`ludwieg_tillmann_cf`]. `corr` is the correlation
/// matrix (identity when `None`). A `near_limit` warning names `h` near 1 or `re_theta` near 0.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the gradient is exact, in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`ludwieg_tillmann_cf`]; `BadStdDev`; `BadCorrelation`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::ludwieg_tillmann_cf_propagate;
/// let r = ludwieg_tillmann_cf_propagate(&[1.4_f64, 3000.0], &[0.02, 100.0], None).unwrap();
/// assert!(r.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`ludwieg_tillmann_cf_u`] for one measured number for each input.
///
/// # See also
///
/// - [`ludwieg_tillmann_cf`] — the plain call.
///
/// # References
///
/// Same method as `ludwieg_tillmann_cf`. Not complete: `ludwieg_tillmann_cf` is not complete.
pub fn ludwieg_tillmann_cf_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    let names = ["h", "re_theta"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [h, re] = *values;
    let y = ludwieg_tillmann_cf(h, re)?;
    let v = [h.to_f64(), re.to_f64()];
    let cf = 0.246 * libm::pow(10.0, -0.678 * v[0]) * libm::pow(v[1], -0.268);
    let g = [cf * -0.678 * core::f64::consts::LN_10, cf * -0.268 / v[1]];
    let inf = f64::INFINITY;
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            Range {
                lo: 1.0,
                hi: inf,
                lo_open: true,
            },
            Range {
                lo: 0.0,
                hi: inf,
                lo_open: true,
            },
        ],
    };
    assemble(y, g, &inp, &r, true)
}

/// The Ludwieg-Tillmann skin friction from measured inputs.
///
/// # Usage
///
/// One [`Measured`] for `h` and one for `re_theta`, in the order of [`ludwieg_tillmann_cf`]. A
/// `near_limit` warning names the input within 2 standard deviations of a limit.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the standard deviation is calculated in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`ludwieg_tillmann_cf`].
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thwaites::ludwieg_tillmann_cf_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = ludwieg_tillmann_cf_u(m(1.4_f64, 0.02), m(3000.0, 100.0)).unwrap();
/// assert!(r.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`ludwieg_tillmann_cf_propagate`] gives the gradient.
///
/// # See also
///
/// - [`ludwieg_tillmann_cf`] — the plain call.
///
/// # References
///
/// Same method as `ludwieg_tillmann_cf`. Not complete: `ludwieg_tillmann_cf` is not complete.
pub fn ludwieg_tillmann_cf_u<T: Float>(
    h: Measured<T>,
    re_theta: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let v = [h.value(), re_theta.value()];
    let s = [h.std_dev(), re_theta.std_dev()];
    Ok(ludwieg_tillmann_cf_propagate(&v, &s, None)?.output)
}
