//! Measured form of the scalar-input `lifting_line` solver.
use crate::Float;
use crate::numeric_slope::std_devs;
use crate::uncertain::{Measured, Uncertain, UncertainError};

/// First-order independent-input propagation of [`lifting_line`](super::lifting_line).
///
/// The integer panel count is exact. Units and domain match the plain solver.
/// Both work slices need n * (n + 1) entries; neither slice is a measured input.
/// The additional f64 scratch supports slopes without rounding perturbations to f32.
///
/// Precision: checked central differences in f64; the nominal value retains its bits.
///
/// # Errors
/// Errors of the plain solver, insufficient slope scratch, or no finite single slope.
///
/// # Usage
///
/// Supply separate nominal and slope scratch buffers.
///
/// # See also
///
/// The plain solver uses exact inputs and one work buffer.
///
/// # Examples
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// use ricemath_aero_basic::lifting_line::lifting_line_u;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = lifting_line_u(m(8.0, 0.008), m(0.4, 0.0004), m(0.1, 0.0001), m(0.01, 1e-05), m(6.0, 0.006), 4, &mut [0.0; 20], &mut [0.0; 20]).unwrap();
/// assert!(r[0].std_dev >= 0.0);
/// ```
///
/// # References
///
/// Method: `docs/methods/uncertain.md#independent-numeric-propagation`.
///
/// Complete: the method page gives the derivation from stated equations.
pub fn lifting_line_u<T: Float>(
    aspect_ratio: Measured<T>,
    taper: Measured<T>,
    alpha_root: Measured<T>,
    washout: Measured<T>,
    a0: Measured<T>,
    n: usize,
    work: &mut [T],
    slope_work: &mut [f64],
) -> Result<[Uncertain<T>; 3], UncertainError> {
    let value = super::lifting_line(
        aspect_ratio.value(),
        taper.value(),
        alpha_root.value(),
        washout.value(),
        a0.value(),
        n,
        work,
    )?;
    // Validate scratch before the infallible borrow used by the sequential slope evaluations.
    super::lifting_line(
        aspect_ratio.value().to_f64(),
        taper.value().to_f64(),
        alpha_root.value().to_f64(),
        washout.value().to_f64(),
        a0.value().to_f64(),
        n,
        slope_work,
    )?;
    let scratch = core::cell::RefCell::new(slope_work);
    let (spread, warning) = std_devs(
        |[aspect_ratio, taper, alpha_root, washout, a0]: &[f64; 5]| {
            super::lifting_line(
                *aspect_ratio,
                *taper,
                *alpha_root,
                *washout,
                *a0,
                n,
                &mut scratch.borrow_mut(),
            )
            .ok()
        },
        &["aspect_ratio", "taper", "alpha_root", "washout", "a0"],
        &[
            aspect_ratio.value().to_f64(),
            taper.value().to_f64(),
            alpha_root.value().to_f64(),
            washout.value().to_f64(),
            a0.value().to_f64(),
        ],
        &[
            aspect_ratio.std_dev().to_f64(),
            taper.std_dev().to_f64(),
            alpha_root.std_dev().to_f64(),
            washout.std_dev().to_f64(),
            a0.std_dev().to_f64(),
        ],
    )?;
    let mut out = [Uncertain {
        value: T::ZERO,
        std_dev: T::ZERO,
        warning,
    }; 3];
    for ((out, value), sd) in out.iter_mut().zip(value).zip(spread) {
        out.value = value;
        out.std_dev = T::from_f64(sd);
    }
    Ok(out)
}
