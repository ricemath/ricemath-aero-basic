//! Numbers with an uncertainty: the types of the `_u` and `_propagate` calls.
//!
//! A measured number is a value with a standard deviation. The `_u` function beside a plain
//! function takes one [`Measured`] for each real input, in the order of the plain function, and
//! gives the plain value with its standard deviation. The output variance is the sum over `i`
//! and `j` of `g[i] g[j] u[i] u[j] r[i][j]` (`g` the partial derivatives, `u` the standard
//! deviations, `r` the correlation matrix, the identity when none is given). The plain calls do
//! not change.

use core::fmt;

use crate::error::Error;
use crate::float::Float;

/// A measured number: a value and its standard deviation (the unit of the value).
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = Measured::new(0.12_f64, 0.01).unwrap();
/// assert_eq!((m.value(), m.std_dev()), (0.12, 0.01));
/// assert!(Measured::new(1.0_f64, -1.0).is_err());
/// assert_eq!(Measured::exact(2.0_f64).std_dev(), 0.0);
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Measured<T> {
    value: T,
    std_dev: T,
}

impl<T: Float> Measured<T> {
    /// A measured number. The value is not checked here: the function that receives it checks
    /// its range, as the plain call does.
    ///
    /// # Usage
    ///
    /// Give the value and its standard deviation (the unit of the value).
    ///
    /// # Examples
    ///
    /// ```
    /// use ricemath_aero_basic::uncertain::Measured;
    /// assert!(Measured::new(0.12_f64, 0.01).is_ok());
    /// ```
    ///
    /// # See also
    ///
    /// - [`Measured::exact`] — a number with no uncertainty.
    ///
    /// # Errors
    ///
    /// `BadStdDev` when `std_dev` is negative, infinite or NaN.
    pub fn new(value: T, std_dev: T) -> Result<Self, UncertainError> {
        if std_dev.is_nan() || !std_dev.is_finite() || std_dev < T::ZERO {
            return Err(UncertainError::BadStdDev { input: "" });
        }
        Ok(Self { value, std_dev })
    }

    /// An exact number: the standard deviation is 0.
    ///
    /// # Usage
    ///
    /// Use it for an input that has no uncertainty.
    ///
    /// # Examples
    ///
    /// ```
    /// use ricemath_aero_basic::uncertain::Measured;
    /// let m = Measured::exact(2.0_f64);
    /// assert_eq!(m.std_dev(), 0.0);
    /// ```
    ///
    /// # See also
    ///
    /// - [`Measured::new`] — a number with a standard deviation.
    pub fn exact(value: T) -> Self {
        Self {
            value,
            std_dev: T::ZERO,
        }
    }
}

impl<T: Copy> Measured<T> {
    /// The value.
    ///
    /// # Usage
    ///
    /// Reads the value that was given.
    ///
    /// # Examples
    ///
    /// ```
    /// use ricemath_aero_basic::uncertain::Measured;
    /// let m = Measured::exact(2.0_f64);
    /// assert_eq!(m.value(), 2.0);
    /// ```
    ///
    /// # See also
    ///
    /// - [`Measured::std_dev`] — the standard deviation.
    pub fn value(&self) -> T {
        self.value
    }

    /// The standard deviation.
    ///
    /// # Usage
    ///
    /// Reads the standard deviation that was given.
    ///
    /// # Examples
    ///
    /// ```
    /// use ricemath_aero_basic::uncertain::Measured;
    /// let m = Measured::exact(2.0_f64);
    /// assert_eq!(m.std_dev(), 0.0);
    /// ```
    ///
    /// # See also
    ///
    /// - [`Measured::value`] — the value.
    pub fn std_dev(&self) -> T {
        self.std_dev
    }
}

/// The kind of a warning.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum WarningKind {
    /// The nominal value is within 2 standard deviations of a limit of the range.
    NearLimit,
}

/// A warning that names the input that causes it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Warning {
    /// The kind of the warning.
    pub kind: WarningKind,
    /// The name of the input.
    pub input: &'static str,
}

impl fmt::Display for Warning {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self.kind {
            WarningKind::NearLimit => write!(f, "near_limit: {}", self.input),
        }
    }
}

/// A result with its standard deviation and an optional warning.
#[derive(Debug, Clone, Copy, PartialEq)]
#[must_use]
pub struct Uncertain<T> {
    /// The value; it has the bits of the plain result.
    pub value: T,
    /// The standard deviation of the value.
    pub std_dev: T,
    /// The warning, when there is one.
    pub warning: Option<Warning>,
}

impl<T: fmt::Display> fmt::Display for Uncertain<T> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{} +/- {}", self.value, self.std_dev)?;
        match self.warning {
            Some(w) => write!(f, " (warning: {w})"),
            None => Ok(()),
        }
    }
}

/// An output that has no correct standard deviation, with the reason.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Unavailable {
    /// The reason.
    pub reason: &'static str,
}

impl fmt::Display for Unavailable {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "unavailable: {}", self.reason)
    }
}

/// One output of a function with more outputs.
pub type Field<T> = Result<Uncertain<T>, Unavailable>;

/// The error of an uncertain call.
#[derive(Debug, Clone, Copy, PartialEq)]
#[non_exhaustive]
pub enum UncertainError {
    /// A standard deviation is negative, infinite or NaN (`input` is empty for [`Measured::new`]).
    BadStdDev {
        /// The name of the input.
        input: &'static str,
    },
    /// The correlation matrix is not symmetric, has a diagonal other than 1, or is not positive
    /// semidefinite.
    BadCorrelation {
        /// What is wrong.
        reason: &'static str,
    },
    /// The only output is unavailable.
    Unavailable(Unavailable),
    /// The plain call gives this error.
    Plain(Error),
}

impl fmt::Display for UncertainError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BadStdDev { input: "" } => {
                write!(f, "std_dev is negative, infinite or NaN")
            }
            Self::BadStdDev { input } => {
                write!(f, "std_dev of input `{input}` is negative, infinite or NaN")
            }
            Self::BadCorrelation { reason } => write!(f, "correlation matrix {reason}"),
            Self::Unavailable(u) => write!(f, "{u}"),
            Self::Plain(e) => write!(f, "{e}"),
        }
    }
}

impl From<Error> for UncertainError {
    fn from(e: Error) -> Self {
        Self::Plain(e)
    }
}

/// The result of a `_propagate` form with one output: the output and the full gradient.
#[derive(Debug, Clone, Copy, PartialEq)]
#[must_use]
pub struct Propagated<T, const N: usize> {
    /// The output.
    pub output: Uncertain<T>,
    /// The partial derivative of the output for each input, also of an exact input.
    pub gradient: [T; N],
}

/// The range of an input: `lo`, `hi` and whether `lo` is excluded.
pub(crate) struct Range {
    pub(crate) lo: f64,
    pub(crate) hi: f64,
    pub(crate) lo_open: bool,
}

/// The inputs of one call: names, values, standard deviations, ranges.
pub(crate) struct Inputs<const N: usize> {
    pub(crate) names: [&'static str; N],
    pub(crate) values: [f64; N],
    pub(crate) std_devs: [f64; N],
    pub(crate) ranges: [Range; N],
}

/// Reads the standard deviations of an array and checks them.
pub(crate) fn std_devs_of<T: Float, const N: usize>(
    names: &[&'static str; N],
    std_devs: &[T; N],
) -> Result<[f64; N], UncertainError> {
    let mut out = [0.0; N];
    for ((o, s), n) in out.iter_mut().zip(std_devs).zip(names) {
        if s.is_nan() || !s.is_finite() || *s < T::ZERO {
            return Err(UncertainError::BadStdDev { input: n });
        }
        *o = s.to_f64();
    }
    Ok(out)
}

/// The element `(i, j)` of a square matrix, NaN outside.
fn at<const N: usize>(m: &[[f64; N]; N], i: usize, j: usize) -> f64 {
    m.get(i).and_then(|r| r.get(j)).copied().unwrap_or(f64::NAN)
}

/// Checks the correlation matrix and gives it in `f64`: symmetric, unit diagonal, positive
/// semidefinite (Cholesky with a small tolerance).
pub(crate) fn corr_f64<T: Float, const N: usize>(
    r: Option<&[[T; N]; N]>,
) -> Result<[[f64; N]; N], UncertainError> {
    let mut m = [[0.0; N]; N];
    for (i, row) in m.iter_mut().enumerate() {
        if let Some(c) = row.get_mut(i) {
            *c = 1.0;
        }
    }
    let Some(r) = r else { return Ok(m) };
    for (mrow, rrow) in m.iter_mut().zip(r) {
        for (a, b) in mrow.iter_mut().zip(rrow) {
            *a = b.to_f64();
        }
    }
    for i in 0..N {
        if (at(&m, i, i) - 1.0).abs() > 1e-12 {
            return Err(UncertainError::BadCorrelation {
                reason: "has a diagonal other than 1",
            });
        }
        for j in 0..i {
            let (a, b) = (at(&m, i, j), at(&m, j, i));
            if a.is_nan() || b.is_nan() || (a - b).abs() > 1e-12 || a.abs() > 1.0 + 1e-12 {
                return Err(UncertainError::BadCorrelation {
                    reason: "is not symmetric",
                });
            }
        }
    }
    // Cholesky; a negative pivot below the tolerance means the matrix is not semidefinite.
    let bad = UncertainError::BadCorrelation {
        reason: "is not positive semidefinite",
    };
    let mut l = [[0.0_f64; N]; N];
    for i in 0..N {
        for j in 0..=i {
            let mut s = at(&m, i, j);
            for k in 0..j {
                s -= at(&l, i, k) * at(&l, j, k);
            }
            let v = if i == j {
                if s < -1e-10 {
                    return Err(bad);
                }
                if s > 0.0 { Float::sqrt(s) } else { 0.0 }
            } else {
                let d = at(&l, j, j);
                if d > 1e-12 {
                    s / d
                } else if s.abs() > 1e-10 {
                    return Err(bad);
                } else {
                    0.0
                }
            };
            if let Some(c) = l.get_mut(i).and_then(|row| row.get_mut(j)) {
                *c = v;
            }
        }
    }
    Ok(m)
}

/// The reason for an input that has no finite single slope.
fn no_slope_reason(name: &str) -> &'static str {
    match name {
        "t" => "no finite slope for input t",
        "x" => "no finite slope for input x",
        "m" => "no finite slope for input m",
        "p" => "no finite slope for input p",
        "aspect_ratio" => "no finite slope for input aspect_ratio",
        "a0" => "no finite slope for input a0",
        "alpha" => "no finite slope for input alpha",
        "mux" => "no finite slope for input mux",
        "muy" => "no finite slope for input muy",
        "theta" => "no finite slope for input theta",
        "design_cl" => "no finite slope for input design_cl",
        _ => "no finite slope for an input",
    }
}

/// The reason for a standard deviation that is not finite.
const NOT_FINITE: UncertainError = UncertainError::Unavailable(Unavailable {
    reason: "standard deviation is not finite",
});

/// The standard deviation of one output from its gradient, or an error.
///
/// `strict` (the `_propagate` forms) gives an error for any gradient entry that is not finite;
/// otherwise only an input with a standard deviation above 0 does.
pub(crate) fn std_dev_of_output<const N: usize>(
    gradient: &[f64; N],
    inp: &Inputs<N>,
    corr: &[[f64; N]; N],
    strict: bool,
) -> Result<f64, UncertainError> {
    for ((g, u), n) in gradient.iter().zip(&inp.std_devs).zip(&inp.names) {
        if !g.is_finite() && (strict || *u > 0.0) {
            return Err(UncertainError::Unavailable(Unavailable {
                reason: no_slope_reason(n),
            }));
        }
    }
    let mut var = 0.0;
    for (i, (gi, ui)) in gradient.iter().zip(&inp.std_devs).enumerate() {
        for (j, (gj, uj)) in gradient.iter().zip(&inp.std_devs).enumerate() {
            if *ui > 0.0 && *uj > 0.0 {
                var += gi * gj * ui * uj * at(corr, i, j);
            }
        }
    }
    let sd = if var > 0.0 { Float::sqrt(var) } else { 0.0 };
    if sd.is_finite() {
        Ok(sd)
    } else {
        Err(NOT_FINITE)
    }
}

/// The warning for the first input whose nominal value is within 2 standard deviations of a
/// limit of its range.
pub(crate) fn near_limit<const N: usize>(inp: &Inputs<N>) -> Option<Warning> {
    let it = inp
        .values
        .iter()
        .zip(&inp.std_devs)
        .zip(&inp.names)
        .zip(&inp.ranges);
    for (((v, u), n), r) in it {
        let (a, b) = (v - 2.0 * u, v + 2.0 * u);
        if *u > 0.0 && (a < r.lo || (r.lo_open && a <= r.lo) || b > r.hi) {
            return Some(Warning {
                kind: WarningKind::NearLimit,
                input: n,
            });
        }
    }
    None
}

/// Builds the one-output result of a `_propagate` form: the value, the standard deviation, the
/// warning and the gradient rounded once to `T`.
pub(crate) fn assemble<T: Float, const N: usize>(
    value: T,
    gradient: [f64; N],
    inp: &Inputs<N>,
    corr: &[[f64; N]; N],
    strict: bool,
) -> Result<Propagated<T, N>, UncertainError> {
    let sd = std_dev_of_output(&gradient, inp, corr, strict)?;
    let mut g_out = [T::ZERO; N];
    for (o, g) in g_out.iter_mut().zip(&gradient) {
        *o = T::from_f64(*g);
    }
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev: T::from_f64(sd),
            warning: near_limit(inp),
        },
        gradient: g_out,
    })
}
