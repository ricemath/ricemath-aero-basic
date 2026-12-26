//! The uncertain forms of the thin-airfoil functions: `thin_naca4_u`, `thin_naca4_fourier_u`
//! and their `_propagate` forms. The gradients come from the exact formulas of the plain
//! functions, evaluated with a private forward-mode type in `f64`.

use super::{check_order, thin_naca4, thin_naca4_fourier};
use crate::dual::{Dual, clean};
use crate::float::Float;
use crate::naca4::check_mp;
use crate::uncertain::{
    Field, Inputs, Measured, Propagated, Range, Unavailable, Uncertain, UncertainError, assemble,
    corr_f64, std_devs_of,
};

type D<const N: usize> = Dual<N>;

/// The four outputs of `thin_naca4`, each with its standard deviation.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ThinNaca4U<T> {
    /// The zero-lift angle.
    pub alpha_l0: Field<T>,
    /// The lift coefficient.
    pub cl: Field<T>,
    /// The leading-edge moment coefficient.
    pub cm_le: Field<T>,
    /// The quarter-chord moment coefficient.
    pub cm_c4: Field<T>,
}

struct F<const N: usize> {
    fore: D<N>,
    aft: D<N>,
    sin_b: D<N>,
    cos_b: D<N>,
    theta: D<N>,
}

fn factors<const N: usize>(m: D<N>, p: D<N>) -> F<N> {
    let one = D::c(1.0);
    let two = D::c(2.0);
    let fore = (m * 2.0) / (p * p);
    let aft = (m * 2.0) / ((one - p) * (one - p));
    let sin_b = two * (p * (one - p)).sqrt();
    let cos_b = one - p * 2.0;
    F {
        fore,
        aft,
        sin_b,
        cos_b,
        theta: sin_b.atan2(cos_b),
    }
}

fn i_0<const N: usize>(s: &F<N>) -> D<N> {
    let fore_part = (s.sin_b - s.cos_b * s.theta) * 0.5;
    let aft_part = -((s.cos_b * (D::c(core::f64::consts::PI) - s.theta) + s.sin_b) * 0.5);
    s.fore * fore_part + s.aft * aft_part
}

fn i_1<const N: usize>(s: &F<N>) -> D<N> {
    let fore_part = (s.theta - s.sin_b * s.cos_b) * 0.25;
    (s.fore - s.aft) * fore_part + s.aft * core::f64::consts::FRAC_PI_4
}

fn i_n<const N: usize>(s: &F<N>, n: u32) -> D<N> {
    let f = f64::from(n);
    let nt = s.theta * f;
    let numer = s.cos_b * nt.sin() * (1.0 / f) - s.sin_b * nt.cos();
    (s.fore - s.aft) * (numer * (1.0 / (2.0 * (f * f - 1.0))))
}

/// The series of the fore gap for a break angle below 1 (as in the plain function).
fn fore_gap_series<const N: usize>(t: D<N>) -> D<N> {
    let t2 = t * t;
    let mut power = t * t2 * t2;
    let mut even = 24.0_f64;
    let mut four = 16.0_f64;
    let mut sign = 1.0_f64;
    let mut sum = D::c(0.0);
    for k in 2_u32..16 {
        let odd = even * f64::from(2 * k + 1);
        let coef = (2.0 + four) / odd - 2.0 / even;
        sum = sum + power * (sign * coef);
        power = power * t2;
        even = odd * f64::from(2 * k + 2);
        four *= 4.0;
        sign = -sign;
    }
    sum * 0.25
}

fn gap<const N: usize>(s: &F<N>) -> D<N> {
    let fore_part = (s.sin_b - s.cos_b * s.theta) * 0.5;
    let shared = (s.theta - s.sin_b * s.cos_b) * 0.25;
    let aft_part = -((s.cos_b * (D::c(core::f64::consts::PI) - s.theta) + s.sin_b) * 0.5);
    let fore_gap = if s.theta.v < 1.0 {
        fore_gap_series(s.theta)
    } else {
        fore_part - shared
    };
    s.fore * fore_gap + s.aft * ((aft_part + shared) - D::c(core::f64::consts::FRAC_PI_4))
}

fn ranges_mp() -> [Range; 2] {
    [
        Range {
            lo: 0.0,
            hi: 0.5,
            lo_open: false,
        },
        Range {
            lo: 0.0,
            hi: 1.0,
            lo_open: true,
        },
    ]
}

/// The four outputs of `thin_naca4` with standard deviations and gradients `[d/dm, d/dp,
/// d/dalpha]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [m, p, alpha]` in the order of [`thin_naca4`]. `corr` is the correlation matrix
/// (identity when `None`). At `m = 0` the integrals are 0: the slope in `m` is the one-sided
/// slope of the range edge and a `near_limit` warning names `m`. At `m = 0` with `p = 0` the
/// slope in `m` is infinite: the function gives `Unavailable`.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thin_naca4`]; `BadStdDev`; `BadCorrelation`; `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4_propagate;
/// let r = thin_naca4_propagate(&[0.02_f64, 0.4, 0.05], &[0.001, 0.01, 0.0], None).unwrap();
/// assert!(r[1].output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`thin_naca4_u`] for one measured number for each input.
///
/// # See also
///
/// - [`thin_naca4`] — the plain call.
///
/// # References
///
/// Same method as `thin_naca4`. Not complete: `thin_naca4` is not complete.
pub fn thin_naca4_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<[Propagated<T, 3>; 4], UncertainError> {
    let parts = thin_parts(values, std_devs, corr, true)?;
    let [a, b, c, d] = parts;
    Ok([a?, b?, c?, d?])
}

type Parts<T> = [Result<Propagated<T, 3>, UncertainError>; 4];

fn thin_parts<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Parts<T>, UncertainError> {
    let names = ["m", "p", "alpha"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [m, p, alpha] = *values;
    let out = thin_naca4(m, p, alpha)?;
    let v = [m.to_f64(), p.to_f64(), alpha.to_f64()];
    let (dm, dp) = (D::<3>::var(v[0], 0), D::<3>::var(v[1], 1));
    let pi = core::f64::consts::PI;
    let s = factors(dm, dp);
    let (a_l0, i0, i1, i2) = (gap(&s) * (1.0 / pi), i_0(&s), i_1(&s), i_n(&s, 2));
    let alpha_d = D::<3>::var(v[2], 2);
    let mode0 = alpha_d - i0 * (1.0 / pi);
    let mode1 = i1 * (2.0 / pi);
    let mode2 = i2 * (2.0 / pi);
    let cl = (alpha_d - a_l0) * (2.0 * pi);
    let cm_le = -((mode0 + mode1 - mode2 * 0.5) * (pi / 2.0));
    let cm_c4 = (mode2 - mode1) * (pi / 4.0);
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: [
            ranges_mp().into_iter().next().unwrap_or(Range {
                lo: 0.0,
                hi: 0.5,
                lo_open: false,
            }),
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: true,
            },
            Range {
                lo: f64::NEG_INFINITY,
                hi: f64::INFINITY,
                lo_open: false,
            },
        ],
    };
    let grads = [a_l0, cl, cm_le, cm_c4].map(|d| clean(d.g));
    let mut res = grads
        .iter()
        .zip(out)
        .map(|(g, y)| assemble(y, *g, &inp, &r, strict));
    let (Some(a), Some(b), Some(c), Some(d)) = (res.next(), res.next(), res.next(), res.next())
    else {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "no output",
        }));
    };
    Ok([a, b, c, d])
}

/// The four outputs of `thin_naca4` from measured `m`, `p` and `alpha`.
///
/// # Usage
///
/// One [`Measured`] for each input, in the order of [`thin_naca4`]. An output that has no
/// finite slope for an uncertain input is unavailable with a reason; with no output left the
/// function gives an error. A `near_limit` warning names the input near a limit.
///
/// # Precision
///
/// The values are the plain results, bit for bit; the standard deviations are calculated in
/// `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thin_naca4`]; `Unavailable` when no output is left.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = thin_naca4_u(m(0.02_f64, 0.001), m(0.4, 0.01), m(0.05, 0.0)).unwrap();
/// assert!(r.cl.unwrap().std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`thin_naca4_propagate`] gives the gradients.
///
/// # See also
///
/// - [`thin_naca4`] — the plain call.
///
/// # References
///
/// Same method as `thin_naca4`. Not complete: `thin_naca4` is not complete.
pub fn thin_naca4_u<T: Float>(
    m: Measured<T>,
    p: Measured<T>,
    alpha: Measured<T>,
) -> Result<ThinNaca4U<T>, UncertainError> {
    let v = [m.value(), p.value(), alpha.value()];
    let s = [m.std_dev(), p.std_dev(), alpha.std_dev()];
    let [a, b, c, d] = thin_parts(&v, &s, None, false)?;
    let f = |r: Result<Propagated<T, 3>, UncertainError>| -> Result<Field<T>, UncertainError> {
        match r {
            Ok(p) => Ok(Ok(p.output)),
            Err(UncertainError::Unavailable(u)) => Ok(Err(u)),
            Err(e) => Err(e),
        }
    };
    let out = ThinNaca4U {
        alpha_l0: f(a)?,
        cl: f(b)?,
        cm_le: f(c)?,
        cm_c4: f(d)?,
    };
    if let (Err(u), Err(_), Err(_), Err(_)) = (out.alpha_l0, out.cl, out.cm_le, out.cm_c4) {
        return Err(UncertainError::Unavailable(u));
    }
    Ok(out)
}

fn fourier_core<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    n: u32,
    strict: bool,
) -> Result<Propagated<T, 2>, UncertainError> {
    let names = ["m", "p"];
    let u = std_devs_of(&names, std_devs)?;
    let r = corr_f64(corr)?;
    let [m, p] = *values;
    let y = thin_naca4_fourier(m, p, n)?;
    check_mp(m, p)?;
    check_order(n)?;
    let v = [m.to_f64(), p.to_f64()];
    let s = factors(D::<2>::var(v[0], 0), D::<2>::var(v[1], 1));
    let i = if n == 1 { i_1(&s) } else { i_n(&s, n) };
    let a_n = (i + i) * (1.0 / core::f64::consts::PI);
    let inp = Inputs {
        names,
        values: v,
        std_devs: u,
        ranges: ranges_mp(),
    };
    assemble(y, clean(a_n.g), &inp, &r, strict)
}

/// The Fourier coefficient `a_n` of the thin NACA 4 camber line with its standard deviation
/// and the gradient `[d/dm, d/dp]` (a `_propagate` form).
///
/// # Usage
///
/// `values = [m, p]` in the order of [`thin_naca4_fourier`]; the order `n` stays exact. `corr`
/// is the correlation matrix (identity when `None`). At `m = 0` the slope in `m` is the
/// one-sided slope of the range edge, with a `near_limit` warning.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the derivatives are exact formulas in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thin_naca4_fourier`]; `BadStdDev`; `BadCorrelation`;
/// `Unavailable`.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4_fourier_propagate;
/// let r = thin_naca4_fourier_propagate(&[0.02_f64, 0.4], &[0.001, 0.01], None, 3).unwrap();
/// assert!(r.output.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// Use [`thin_naca4_fourier_u`] for one measured number for each input.
///
/// # See also
///
/// - [`thin_naca4_fourier`] — the plain call.
///
/// # References
///
/// Same method as `thin_naca4_fourier`. Not complete: `thin_naca4_fourier` is not complete.
pub fn thin_naca4_fourier_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
    n: u32,
) -> Result<Propagated<T, 2>, UncertainError> {
    fourier_core(values, std_devs, corr, n, true)
}

/// The Fourier coefficient `a_n` of the thin NACA 4 camber line from measured `m` and `p`.
///
/// # Usage
///
/// One [`Measured`] for `m` and one for `p`, in the order of [`thin_naca4_fourier`]; the order
/// `n` stays plain. A `near_limit` warning names the input near a limit.
///
/// # Precision
///
/// The value is the plain result, bit for bit; the standard deviation is calculated in `f64`.
///
/// # Errors
///
/// `Plain` with the error of [`thin_naca4_fourier`]; `Unavailable` at a point without slope.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::thin_airfoil::thin_naca4_fourier_u;
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v, s| Measured::new(v, s).unwrap();
/// let r = thin_naca4_fourier_u(m(0.02_f64, 0.001), m(0.4, 0.01), 3).unwrap();
/// assert!(r.std_dev > 0.0);
/// ```
///
/// # How it fits
///
/// [`thin_naca4_fourier_propagate`] gives the gradient.
///
/// # See also
///
/// - [`thin_naca4_fourier`] — the plain call.
///
/// # References
///
/// Same method as `thin_naca4_fourier`. Not complete: `thin_naca4_fourier` is not complete.
pub fn thin_naca4_fourier_u<T: Float>(
    m: Measured<T>,
    p: Measured<T>,
    n: u32,
) -> Result<Uncertain<T>, UncertainError> {
    let v = [m.value(), p.value()];
    let s = [m.std_dev(), p.std_dev()];
    Ok(fourier_core(&v, &s, None, n, false)?.output)
}
