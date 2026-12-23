//! Private helpers of the uncertain forms with more than one output and with a seam: the
//! corner rule (full gradient of the side with the larger standard deviation, plus the step
//! `s`), the jump rule and the conversion of the parts to `Field` records.

use crate::dual::Dual;
use crate::float::Float;
use crate::uncertain::{
    Field, Inputs, Propagated, Unavailable, UncertainError, Warning, WarningKind, assemble,
    std_dev_of_output,
};

/// The parts of a call with `K` outputs and `N` inputs.
pub(crate) type Parts<T, const N: usize, const K: usize> =
    [Result<Propagated<T, N>, UncertainError>; K];

/// The stand-in slope of a square root at 0 (an infinite slope that keeps `0 * slope = 0`).
pub(crate) const BIG: f64 = 1e300;

/// One side of a seam: the gradient of each output and the output values at the seam point.
pub(crate) struct Side<const N: usize, const K: usize> {
    pub(crate) grads: [[f64; N]; K],
    pub(crate) at_seam: [f64; K],
}

/// A seam: the name of the input that is warned, the signed distance of the nominal point to
/// the seam, the gradient of that distance, the reason of a jump and the other side.
pub(crate) struct Seam<const N: usize, const K: usize> {
    pub(crate) input: &'static str,
    pub(crate) dist: f64,
    pub(crate) grad: [f64; N],
    pub(crate) reason: &'static str,
    pub(crate) other: Side<N, K>,
}

/// The gradients of `K` duals, with a stand-in slope turned back to infinity and no sign of
/// negative zero.
pub(crate) fn grads_of<const N: usize, const K: usize>(d: &[Dual<N>; K]) -> [[f64; N]; K] {
    d.map(|x| {
        x.g.map(|g| {
            if g.abs() >= 1e150 {
                f64::INFINITY.copysign(g)
            } else if g == 0.0 {
                0.0
            } else {
                g
            }
        })
    })
}

/// The values of `K` duals.
pub(crate) fn vals_of<const N: usize, const K: usize>(d: &[Dual<N>; K]) -> [f64; K] {
    d.map(|x| x.v)
}

fn unavailable(reason: &'static str) -> UncertainError {
    UncertainError::Unavailable(Unavailable { reason })
}

/// Builds the parts of a call. `values` are the plain results; `nominal` is the side of the
/// nominal point; `seam` is the seam that may be within 2 standard deviations.
pub(crate) fn parts<T: Float, const N: usize, const K: usize>(
    values: [T; K],
    nominal: &Side<N, K>,
    seam: Option<&Seam<N, K>>,
    inp: &Inputs<N>,
    corr: &[[f64; N]; N],
    strict: bool,
) -> Parts<T, N, K> {
    let near = seam.is_some_and(|s| {
        std_dev_of_output(&s.grad, inp, corr, false)
            .is_ok_and(|sd| sd > 0.0 && s.dist.abs() <= 2.0 * sd)
    });
    let mut idx = 0_usize;
    values.map(|value| {
        let k = idx;
        idx += 1;
        let (Some(g), Some(at)) = (nominal.grads.get(k), nominal.at_seam.get(k)) else {
            return Err(unavailable("no output"));
        };
        let (mut gradient, mut warn) = (*g, None);
        if let (true, Some(s)) = (near, seam) {
            let (Some(go), Some(ao)) = (s.other.grads.get(k), s.other.at_seam.get(k)) else {
                return Err(unavailable("no output"));
            };
            let ua = std_dev_of_output(g, inp, corr, false)?;
            let ub = std_dev_of_output(go, inp, corr, false)?;
            let u = ua.max(ub);
            let step = (at - ao).abs();
            if step > 0.01 * u + 1e-12 * at.abs().max(ao.abs()) {
                return Err(unavailable(s.reason));
            }
            if u > 0.0 {
                let pick = if ub > ua { go } else { g };
                gradient = pick.map(|v| v * ((u + step) / u));
            }
            warn = Some(Warning {
                kind: WarningKind::NearLimit,
                input: s.input,
            });
        }
        let mut p = assemble(value, gradient, inp, corr, strict)?;
        if p.output.warning.is_none() {
            p.output.warning = warn;
        }
        Ok(p)
    })
}

/// Turns the parts into fields: an unavailable output keeps its reason; with no output left the
/// call gives an error.
pub(crate) fn fields<T: Float, const N: usize, const K: usize>(
    parts: Parts<T, N, K>,
) -> Result<[Field<T>; K], UncertainError> {
    let mut first = None;
    let mut left = false;
    let mut err = None;
    let out = parts.map(|r| match r {
        Ok(p) => {
            left = true;
            Ok(p.output)
        }
        Err(UncertainError::Unavailable(u)) => {
            first = first.or(Some(u));
            Err(u)
        }
        Err(e) => {
            err = err.or(Some(e));
            Err(Unavailable { reason: "error" })
        }
    });
    if let Some(e) = err {
        return Err(e);
    }
    if left {
        return Ok(out);
    }
    Err(UncertainError::Unavailable(first.unwrap_or(Unavailable {
        reason: "no output",
    })))
}

/// The parts as a plain array of propagated results, or the first error.
pub(crate) fn all<T: Float, const N: usize, const K: usize>(
    parts: Parts<T, N, K>,
) -> Result<[Propagated<T, N>; K], UncertainError> {
    let mut err = None;
    let out = parts.map(|r| match r {
        Ok(p) => Some(p),
        Err(e) => {
            err = err.or(Some(e));
            None
        }
    });
    if let Some(e) = err {
        return Err(e);
    }
    let mut it = out.into_iter();
    let r: Result<[Propagated<T, N>; K], UncertainError> =
        Ok(core::array::from_fn(|_| match it.next() {
            Some(Some(p)) => p,
            _ => unreachable_parts(),
        }));
    r
}

/// Only reached when `all` is wrong; the stand-in keeps the type without a panic path.
fn unreachable_parts<T: Float, const N: usize>() -> Propagated<T, N> {
    Propagated {
        output: crate::uncertain::Uncertain {
            value: T::ZERO,
            std_dev: T::ZERO,
            warning: None,
        },
        gradient: [T::ZERO; N],
    }
}
