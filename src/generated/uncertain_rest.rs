// Written by tools/gen_uncertain_rest.py from tools/uncertain_rest.tsv. Do not edit.
//! Generated forms for independent measured inputs.
use crate::Float;
use crate::naca6_thickness::Naca6Family;
use crate::numeric_slope::std_devs;
use crate::uncertain::UncertainError;
use num_core::measured::{Measured, Uncertain};

/// [`impact_pressure_gamma`](crate::airspeed::impact_pressure_gamma) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::impact_pressure_gamma_u(m(0.8, 0.0008), m(26_436.0, 26.436), m(1.4, 0.0014)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn impact_pressure_gamma_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
    gamma: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::impact_pressure_gamma(
        mach.value(),
        static_pressure.value(),
        gamma.value(),
    )?;
    let (spread, warning) = std_devs(
        |[mach, static_pressure, gamma]: &[f64; 3]| {
            crate::airspeed::impact_pressure_gamma::<f64>(*mach, *static_pressure, *gamma)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure", "gamma"],
        &[
            mach.value().to_f64(),
            static_pressure.value().to_f64(),
            gamma.value().to_f64(),
        ],
        &[
            mach.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            gamma.std_dev().to_f64(),
        ],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`impact_pressure`](crate::airspeed::impact_pressure) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::impact_pressure_u(m(0.8, 0.0008), m(26_436.0, 26.436)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn impact_pressure_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::impact_pressure(mach.value(), static_pressure.value())?;
    let (spread, warning) = std_devs(
        |[mach, static_pressure]: &[f64; 2]| {
            crate::airspeed::impact_pressure::<f64>(*mach, *static_pressure)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure"],
        &[mach.value().to_f64(), static_pressure.value().to_f64()],
        &[mach.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`mach_from_impact_pressure_gamma`](crate::airspeed::mach_from_impact_pressure_gamma) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::mach_from_impact_pressure_gamma_u(m(14_000.0, 14.0), m(26_436.0, 26.436), m(1.4, 0.0014)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn mach_from_impact_pressure_gamma_u<T: Float>(
    qc: Measured<T>,
    static_pressure: Measured<T>,
    gamma: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::mach_from_impact_pressure_gamma(
        qc.value(),
        static_pressure.value(),
        gamma.value(),
    )?;
    let (spread, warning) = std_devs(
        |[qc, static_pressure, gamma]: &[f64; 3]| {
            crate::airspeed::mach_from_impact_pressure_gamma::<f64>(*qc, *static_pressure, *gamma)
                .ok()
                .map(|r| [r])
        },
        &["qc", "static_pressure", "gamma"],
        &[
            qc.value().to_f64(),
            static_pressure.value().to_f64(),
            gamma.value().to_f64(),
        ],
        &[
            qc.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            gamma.std_dev().to_f64(),
        ],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`mach_from_cas`](crate::airspeed::mach_from_cas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::mach_from_cas_u(m(150.0, 0.15), m(26_436.0, 26.436)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn mach_from_cas_u<T: Float>(
    cas: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::mach_from_cas(cas.value(), static_pressure.value())?;
    let (spread, warning) = std_devs(
        |[cas, static_pressure]: &[f64; 2]| {
            crate::airspeed::mach_from_cas::<f64>(*cas, *static_pressure)
                .ok()
                .map(|r| [r])
        },
        &["cas", "static_pressure"],
        &[cas.value().to_f64(), static_pressure.value().to_f64()],
        &[cas.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`tas_from_mach`](crate::airspeed::tas_from_mach) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::tas_from_mach_u(m(0.7, 0.0007), m(260.0, 0.26)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn tas_from_mach_u<T: Float>(
    mach: Measured<T>,
    temperature: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::tas_from_mach(mach.value(), temperature.value())?;
    let (numeric_spread, warning) = std_devs(
        |[mach, temperature]: &[f64; 2]| {
            crate::airspeed::tas_from_mach::<f64>(*mach, *temperature)
                .ok()
                .map(|r| [r])
        },
        &["mach", "temperature"],
        &[mach.value().to_f64(), temperature.value().to_f64()],
        &[mach.std_dev().to_f64(), temperature.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [mach.value().to_f64(), temperature.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::airspeed::tas_from_mach(1.0_f64, b)?,
            crate::airspeed::tas_from_mach(a, b)? / (2.0 * b),
        ],
        &["mach", "temperature"],
        &[a, b],
        &[mach.std_dev().to_f64(), temperature.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`mach_from_tas`](crate::airspeed::mach_from_tas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::mach_from_tas_u(m(100.0, 0.1), m(288.15, 0.288_15)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn mach_from_tas_u<T: Float>(
    tas: Measured<T>,
    temperature: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::mach_from_tas(tas.value(), temperature.value())?;
    let (numeric_spread, warning) = std_devs(
        |[tas, temperature]: &[f64; 2]| {
            crate::airspeed::mach_from_tas::<f64>(*tas, *temperature)
                .ok()
                .map(|r| [r])
        },
        &["tas", "temperature"],
        &[tas.value().to_f64(), temperature.value().to_f64()],
        &[tas.std_dev().to_f64(), temperature.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [tas.value().to_f64(), temperature.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::airspeed::mach_from_tas(1.0_f64, b)?,
            -crate::airspeed::mach_from_tas(a, b)? / (2.0 * b),
        ],
        &["tas", "temperature"],
        &[a, b],
        &[tas.std_dev().to_f64(), temperature.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`cas_from_tas`](crate::airspeed::cas_from_tas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::cas_from_tas_u(m(150.0, 0.15), m(26_436.0, 26.436), m(223.15, 0.223_15)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn cas_from_tas_u<T: Float>(
    tas: Measured<T>,
    static_pressure: Measured<T>,
    temperature: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result =
        crate::airspeed::cas_from_tas(tas.value(), static_pressure.value(), temperature.value())?;
    let (spread, warning) = std_devs(
        |[tas, static_pressure, temperature]: &[f64; 3]| {
            crate::airspeed::cas_from_tas::<f64>(*tas, *static_pressure, *temperature)
                .ok()
                .map(|r| [r])
        },
        &["tas", "static_pressure", "temperature"],
        &[
            tas.value().to_f64(),
            static_pressure.value().to_f64(),
            temperature.value().to_f64(),
        ],
        &[
            tas.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            temperature.std_dev().to_f64(),
        ],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`eas_from_mach`](crate::airspeed::eas_from_mach) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::eas_from_mach_u(m(0.8, 0.0008), m(26_436.0, 26.436)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn eas_from_mach_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::eas_from_mach(mach.value(), static_pressure.value())?;
    let (numeric_spread, warning) = std_devs(
        |[mach, static_pressure]: &[f64; 2]| {
            crate::airspeed::eas_from_mach::<f64>(*mach, *static_pressure)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure"],
        &[mach.value().to_f64(), static_pressure.value().to_f64()],
        &[mach.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [mach.value().to_f64(), static_pressure.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::airspeed::eas_from_mach(1.0_f64, b)?,
            crate::airspeed::eas_from_mach(a, b)? / (2.0 * b),
        ],
        &["mach", "static_pressure"],
        &[a, b],
        &[mach.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`eas_from_tas`](crate::airspeed::eas_from_tas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::eas_from_tas_u(m(100.0, 0.1), m(1.225 / 4.0, 0.000_306_25)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn eas_from_tas_u<T: Float>(
    tas: Measured<T>,
    density: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::eas_from_tas(tas.value(), density.value())?;
    let (numeric_spread, warning) = std_devs(
        |[tas, density]: &[f64; 2]| {
            crate::airspeed::eas_from_tas::<f64>(*tas, *density)
                .ok()
                .map(|r| [r])
        },
        &["tas", "density"],
        &[tas.value().to_f64(), density.value().to_f64()],
        &[tas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [tas.value().to_f64(), density.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::airspeed::eas_from_tas(1.0_f64, b)?,
            crate::airspeed::eas_from_tas(a, b)? / (2.0 * b),
        ],
        &["tas", "density"],
        &[a, b],
        &[tas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`tas_from_eas`](crate::airspeed::tas_from_eas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::tas_from_eas_u(m(100.0, 0.1), m(1.225, 0.001_225)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn tas_from_eas_u<T: Float>(
    eas: Measured<T>,
    density: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::tas_from_eas(eas.value(), density.value())?;
    let (numeric_spread, warning) = std_devs(
        |[eas, density]: &[f64; 2]| {
            crate::airspeed::tas_from_eas::<f64>(*eas, *density)
                .ok()
                .map(|r| [r])
        },
        &["eas", "density"],
        &[eas.value().to_f64(), density.value().to_f64()],
        &[eas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [eas.value().to_f64(), density.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::airspeed::tas_from_eas(1.0_f64, b)?,
            -crate::airspeed::tas_from_eas(a, b)? / (2.0 * b),
        ],
        &["eas", "density"],
        &[a, b],
        &[eas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`eas_from_cas`](crate::airspeed::eas_from_cas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::eas_from_cas_u(m(100.0, 0.1), m(101_325.0, 101.325)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn eas_from_cas_u<T: Float>(
    cas: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::eas_from_cas(cas.value(), static_pressure.value())?;
    let (spread, warning) = std_devs(
        |[cas, static_pressure]: &[f64; 2]| {
            crate::airspeed::eas_from_cas::<f64>(*cas, *static_pressure)
                .ok()
                .map(|r| [r])
        },
        &["cas", "static_pressure"],
        &[cas.value().to_f64(), static_pressure.value().to_f64()],
        &[cas.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`dynamic_pressure_gamma`](crate::airspeed::dynamic_pressure_gamma) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_gamma_u(m(0.8, 0.0008), m(26_436.0, 26.436), m(1.4, 0.0014)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn dynamic_pressure_gamma_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
    gamma: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::dynamic_pressure_gamma(
        mach.value(),
        static_pressure.value(),
        gamma.value(),
    )?;
    let (numeric_spread, warning) = std_devs(
        |[mach, static_pressure, gamma]: &[f64; 3]| {
            crate::airspeed::dynamic_pressure_gamma::<f64>(*mach, *static_pressure, *gamma)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure", "gamma"],
        &[
            mach.value().to_f64(),
            static_pressure.value().to_f64(),
            gamma.value().to_f64(),
        ],
        &[
            mach.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            gamma.std_dev().to_f64(),
        ],
    )?;

    let _ = numeric_spread;
    let [a, b, c] = [
        mach.value().to_f64(),
        static_pressure.value().to_f64(),
        gamma.value().to_f64(),
    ];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[c * b * a, c * a * a / 2.0, b * a * a / 2.0],
        &["mach", "static_pressure", "gamma"],
        &[a, b, c],
        &[
            mach.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            gamma.std_dev().to_f64(),
        ],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`dynamic_pressure`](crate::airspeed::dynamic_pressure) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_u(m(0.8, 0.0008), m(26_436.0, 26.436)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn dynamic_pressure_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::dynamic_pressure(mach.value(), static_pressure.value())?;
    let (numeric_spread, warning) = std_devs(
        |[mach, static_pressure]: &[f64; 2]| {
            crate::airspeed::dynamic_pressure::<f64>(*mach, *static_pressure)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure"],
        &[mach.value().to_f64(), static_pressure.value().to_f64()],
        &[mach.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [mach.value().to_f64(), static_pressure.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[(7.0 / 5.0) * b * a, (7.0 / 10.0) * a * a],
        &["mach", "static_pressure"],
        &[a, b],
        &[mach.std_dev().to_f64(), static_pressure.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`dynamic_pressure_from_tas`](crate::airspeed::dynamic_pressure_from_tas) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_from_tas_u(m(10.0, 0.01), m(1.2, 0.0012)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn dynamic_pressure_from_tas_u<T: Float>(
    tas: Measured<T>,
    density: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::dynamic_pressure_from_tas(tas.value(), density.value())?;
    let (numeric_spread, warning) = std_devs(
        |[tas, density]: &[f64; 2]| {
            crate::airspeed::dynamic_pressure_from_tas::<f64>(*tas, *density)
                .ok()
                .map(|r| [r])
        },
        &["tas", "density"],
        &[tas.value().to_f64(), density.value().to_f64()],
        &[tas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [tas.value().to_f64(), density.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[b * a, a * a / 2.0],
        &["tas", "density"],
        &[a, b],
        &[tas.std_dev().to_f64(), density.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`compressibility_ratio`](crate::airspeed::compressibility_ratio) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::compressibility_ratio_u(m(0.8, 0.0008)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn compressibility_ratio_u<T: Float>(
    mach: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::compressibility_ratio(mach.value())?;
    let (spread, warning) = std_devs(
        |[mach]: &[f64; 1]| {
            crate::airspeed::compressibility_ratio::<f64>(*mach)
                .ok()
                .map(|r| [r])
        },
        &["mach"],
        &[mach.value().to_f64()],
        &[mach.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`static_temperature`](crate::airspeed::static_temperature) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::static_temperature_u(m(250.0, 0.25), m(0.7, 0.0007), m(0.8, 0.0008)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn static_temperature_u<T: Float>(
    total_temperature: Measured<T>,
    mach: Measured<T>,
    recovery_factor: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::static_temperature(
        total_temperature.value(),
        mach.value(),
        recovery_factor.value(),
    )?;
    let (numeric_spread, warning) = std_devs(
        |[total_temperature, mach, recovery_factor]: &[f64; 3]| {
            crate::airspeed::static_temperature::<f64>(*total_temperature, *mach, *recovery_factor)
                .ok()
                .map(|r| [r])
        },
        &["total_temperature", "mach", "recovery_factor"],
        &[
            total_temperature.value().to_f64(),
            mach.value().to_f64(),
            recovery_factor.value().to_f64(),
        ],
        &[
            total_temperature.std_dev().to_f64(),
            mach.std_dev().to_f64(),
            recovery_factor.std_dev().to_f64(),
        ],
    )?;

    let _ = numeric_spread;
    let [a, b, c] = [
        total_temperature.value().to_f64(),
        mach.value().to_f64(),
        recovery_factor.value().to_f64(),
    ];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            1.0 / (1.0 + c * b * b / 5.0),
            -a * 2.0 * c * b / (5.0 * ((1.0 + c * b * b / 5.0) * (1.0 + c * b * b / 5.0))),
            -a * b * b / (5.0 * ((1.0 + c * b * b / 5.0) * (1.0 + c * b * b / 5.0))),
        ],
        &["total_temperature", "mach", "recovery_factor"],
        &[a, b, c],
        &[
            total_temperature.std_dev().to_f64(),
            mach.std_dev().to_f64(),
            recovery_factor.std_dev().to_f64(),
        ],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`knots_to_ms`](crate::airspeed::knots_to_ms) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::knots_to_ms_u(m(3600.0, 3.6)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn knots_to_ms_u<T: Float>(knots: Measured<T>) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::knots_to_ms(knots.value())?;
    let (numeric_spread, warning) = std_devs(
        |[knots]: &[f64; 1]| {
            crate::airspeed::knots_to_ms::<f64>(*knots)
                .ok()
                .map(|r| [r])
        },
        &["knots"],
        &[knots.value().to_f64()],
        &[knots.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a] = [knots.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[1852.0 / 3600.0],
        &["knots"],
        &[a],
        &[knots.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`feet_to_m`](crate::airspeed::feet_to_m) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::feet_to_m_u(m(1000.0, 1.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn feet_to_m_u<T: Float>(feet: Measured<T>) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::feet_to_m(feet.value())?;
    let (numeric_spread, warning) = std_devs(
        |[feet]: &[f64; 1]| crate::airspeed::feet_to_m::<f64>(*feet).ok().map(|r| [r]),
        &["feet"],
        &[feet.value().to_f64()],
        &[feet.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a] = [feet.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[3048.0 / 10000.0],
        &["feet"],
        &[a],
        &[feet.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`impact_pressure_at_altitude`](crate::airspeed::impact_pressure_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::impact_pressure_at_altitude_u(m(0.7, 0.0007), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn impact_pressure_at_altitude_u<T: Float>(
    mach: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result =
        crate::airspeed::impact_pressure_at_altitude(mach.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[mach, altitude]: &[f64; 2]| {
            crate::airspeed::impact_pressure_at_altitude::<f64>(*mach, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["mach", "altitude"],
        &[mach.value().to_f64(), altitude.value().to_f64()],
        &[mach.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`cas_from_mach_at_altitude`](crate::airspeed::cas_from_mach_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::cas_from_mach_at_altitude_u(m(0.7, 0.0007), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn cas_from_mach_at_altitude_u<T: Float>(
    mach: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::cas_from_mach_at_altitude(mach.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[mach, altitude]: &[f64; 2]| {
            crate::airspeed::cas_from_mach_at_altitude::<f64>(*mach, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["mach", "altitude"],
        &[mach.value().to_f64(), altitude.value().to_f64()],
        &[mach.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`mach_from_cas_at_altitude`](crate::airspeed::mach_from_cas_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::mach_from_cas_at_altitude_u(m(150.0, 0.15), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn mach_from_cas_at_altitude_u<T: Float>(
    cas: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::mach_from_cas_at_altitude(cas.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[cas, altitude]: &[f64; 2]| {
            crate::airspeed::mach_from_cas_at_altitude::<f64>(*cas, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["cas", "altitude"],
        &[cas.value().to_f64(), altitude.value().to_f64()],
        &[cas.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`tas_from_mach_at_altitude`](crate::airspeed::tas_from_mach_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::tas_from_mach_at_altitude_u(m(0.7, 0.0007), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn tas_from_mach_at_altitude_u<T: Float>(
    mach: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::tas_from_mach_at_altitude(mach.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[mach, altitude]: &[f64; 2]| {
            crate::airspeed::tas_from_mach_at_altitude::<f64>(*mach, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["mach", "altitude"],
        &[mach.value().to_f64(), altitude.value().to_f64()],
        &[mach.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`tas_from_cas_at_altitude`](crate::airspeed::tas_from_cas_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::tas_from_cas_at_altitude_u(m(150.0, 0.15), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn tas_from_cas_at_altitude_u<T: Float>(
    cas: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::tas_from_cas_at_altitude(cas.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[cas, altitude]: &[f64; 2]| {
            crate::airspeed::tas_from_cas_at_altitude::<f64>(*cas, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["cas", "altitude"],
        &[cas.value().to_f64(), altitude.value().to_f64()],
        &[cas.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`cas_from_tas_at_altitude`](crate::airspeed::cas_from_tas_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::cas_from_tas_at_altitude_u(m(150.0, 0.15), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn cas_from_tas_at_altitude_u<T: Float>(
    tas: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::cas_from_tas_at_altitude(tas.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[tas, altitude]: &[f64; 2]| {
            crate::airspeed::cas_from_tas_at_altitude::<f64>(*tas, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["tas", "altitude"],
        &[tas.value().to_f64(), altitude.value().to_f64()],
        &[tas.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`eas_from_cas_at_altitude`](crate::airspeed::eas_from_cas_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::eas_from_cas_at_altitude_u(m(150.0, 0.15), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn eas_from_cas_at_altitude_u<T: Float>(
    cas: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::airspeed::eas_from_cas_at_altitude(cas.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[cas, altitude]: &[f64; 2]| {
            crate::airspeed::eas_from_cas_at_altitude::<f64>(*cas, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["cas", "altitude"],
        &[cas.value().to_f64(), altitude.value().to_f64()],
        &[cas.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`dynamic_pressure_at_altitude`](crate::airspeed::dynamic_pressure_at_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::dynamic_pressure_at_altitude_u(m(0.7, 0.0007), m(5000.0, 5.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn dynamic_pressure_at_altitude_u<T: Float>(
    mach: Measured<T>,
    altitude: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result =
        crate::airspeed::dynamic_pressure_at_altitude(mach.value(), altitude.value())?;
    let (spread, warning) = std_devs(
        |[mach, altitude]: &[f64; 2]| {
            crate::airspeed::dynamic_pressure_at_altitude::<f64>(*mach, *altitude)
                .ok()
                .map(|r| [r])
        },
        &["mach", "altitude"],
        &[mach.value().to_f64(), altitude.value().to_f64()],
        &[mach.std_dev().to_f64(), altitude.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`standard_atmosphere`](crate::atmosphere::standard_atmosphere) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::standard_atmosphere_u(m(5000.0, 5.0)).unwrap();
/// assert!(r[0].std_dev >= 0.0);
/// ```
pub fn standard_atmosphere_u<T: Float>(
    h: Measured<T>,
) -> Result<[Uncertain<T>; 4], UncertainError> {
    let plain_result = crate::atmosphere::standard_atmosphere(h.value())?;
    let (spread, warning) = std_devs(
        |[h]: &[f64; 1]| crate::atmosphere::standard_atmosphere::<f64>(*h).ok(),
        &["h"],
        &[h.value().to_f64()],
        &[h.std_dev().to_f64()],
    )?;
    let mut out = [Uncertain {
        value: T::ZERO,
        std_dev: T::ZERO,
        warning,
    }; 4];
    for ((o, value), sd) in out.iter_mut().zip(plain_result).zip(spread) {
        o.value = value;
        o.std_dev = T::from_f64(sd);
    }
    Ok(out)
}

/// [`geopotential_altitude`](crate::atmosphere::geopotential_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::geopotential_altitude_u(m(10_000.0, 10.0), m(6_356_766.0, 6356.766)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn geopotential_altitude_u<T: Float>(
    z: Measured<T>,
    r0: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::atmosphere::geopotential_altitude(z.value(), r0.value())?;
    let (numeric_spread, warning) = std_devs(
        |[z, r0]: &[f64; 2]| {
            crate::atmosphere::geopotential_altitude::<f64>(*z, *r0)
                .ok()
                .map(|r| [r])
        },
        &["z", "r0"],
        &[z.value().to_f64(), r0.value().to_f64()],
        &[z.std_dev().to_f64(), r0.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [z.value().to_f64(), r0.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[b * b / ((b + a) * (b + a)), a * a / ((b + a) * (b + a))],
        &["z", "r0"],
        &[a, b],
        &[z.std_dev().to_f64(), r0.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`geometric_altitude`](crate::atmosphere::geometric_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::geometric_altitude_u(m(10_000.0, 10.0), m(6_356_766.0, 6356.766)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn geometric_altitude_u<T: Float>(
    h: Measured<T>,
    r0: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::atmosphere::geometric_altitude(h.value(), r0.value())?;
    let (numeric_spread, warning) = std_devs(
        |[h, r0]: &[f64; 2]| {
            crate::atmosphere::geometric_altitude::<f64>(*h, *r0)
                .ok()
                .map(|r| [r])
        },
        &["h", "r0"],
        &[h.value().to_f64(), r0.value().to_f64()],
        &[h.std_dev().to_f64(), r0.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [h.value().to_f64(), r0.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[b * b / ((b - a) * (b - a)), -a * a / ((b - a) * (b - a))],
        &["h", "r0"],
        &[a, b],
        &[h.std_dev().to_f64(), r0.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`pressure_altitude`](crate::atmosphere::pressure_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::pressure_altitude_u(m(54_000.0, 54.0)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn pressure_altitude_u<T: Float>(p: Measured<T>) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::atmosphere::pressure_altitude(p.value())?;
    let (spread, warning) = std_devs(
        |[p]: &[f64; 1]| {
            crate::atmosphere::pressure_altitude::<f64>(*p)
                .ok()
                .map(|r| [r])
        },
        &["p"],
        &[p.value().to_f64()],
        &[p.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`density_altitude`](crate::atmosphere::density_altitude) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::density_altitude_u(m(0.7, 0.0007)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn density_altitude_u<T: Float>(rho: Measured<T>) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::atmosphere::density_altitude(rho.value())?;
    let (spread, warning) = std_devs(
        |[rho]: &[f64; 1]| {
            crate::atmosphere::density_altitude::<f64>(*rho)
                .ok()
                .map(|r| [r])
        },
        &["rho"],
        &[rho.value().to_f64()],
        &[rho.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`prandtl_glauert`](crate::atmosphere::prandtl_glauert) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::prandtl_glauert_u(m(-0.6, 0.0006), m(0.6, 0.0006)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn prandtl_glauert_u<T: Float>(
    value: Measured<T>,
    mach: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::atmosphere::prandtl_glauert(value.value(), mach.value())?;
    let (numeric_spread, warning) = std_devs(
        |[value, mach]: &[f64; 2]| {
            crate::atmosphere::prandtl_glauert::<f64>(*value, *mach)
                .ok()
                .map(|r| [r])
        },
        &["value", "mach"],
        &[value.value().to_f64(), mach.value().to_f64()],
        &[value.std_dev().to_f64(), mach.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [value.value().to_f64(), mach.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::atmosphere::prandtl_glauert(1.0_f64, b)?,
            crate::atmosphere::prandtl_glauert(a, b)? * b / (1.0 - b * b),
        ],
        &["value", "mach"],
        &[a, b],
        &[value.std_dev().to_f64(), mach.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`naca6_thickness`](crate::naca6_thickness::naca6_thickness) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::naca6_thickness_u(ricemath_aero_basic::naca6_thickness::Naca6Family::S64, m(0.12, 0.000_12), m(0.4, 0.0004)).unwrap();
/// assert!(r[0].std_dev >= 0.0);
/// ```
pub fn naca6_thickness_u<T: Float>(
    family: Naca6Family,
    t: Measured<T>,
    x: Measured<T>,
) -> Result<[Uncertain<T>; 2], UncertainError> {
    let plain_result = crate::naca6_thickness::naca6_thickness(family, t.value(), x.value())?;
    let (spread, warning) = std_devs(
        |[t, x]: &[f64; 2]| crate::naca6_thickness::naca6_thickness::<f64>(family, *t, *x).ok(),
        &["t", "x"],
        &[t.value().to_f64(), x.value().to_f64()],
        &[t.std_dev().to_f64(), x.std_dev().to_f64()],
    )?;
    let mut out = [Uncertain {
        value: T::ZERO,
        std_dev: T::ZERO,
        warning,
    }; 2];
    for ((o, value), sd) in out.iter_mut().zip(plain_result).zip(spread) {
        o.value = value;
        o.std_dev = T::from_f64(sd);
    }
    Ok(out)
}

/// [`naca6_leading_edge_radius`](crate::naca6_thickness::naca6_leading_edge_radius) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::naca6_leading_edge_radius_u(ricemath_aero_basic::naca6_thickness::Naca6Family::S63, m(0.09, 0.000_09)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn naca6_leading_edge_radius_u<T: Float>(
    family: Naca6Family,
    t: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::naca6_thickness::naca6_leading_edge_radius(family, t.value())?;
    let (spread, warning) = std_devs(
        |[t]: &[f64; 1]| {
            crate::naca6_thickness::naca6_leading_edge_radius::<f64>(family, *t)
                .ok()
                .map(|r| [r])
        },
        &["t"],
        &[t.value().to_f64()],
        &[t.std_dev().to_f64()],
    )?;
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`naca6_surface`](crate::naca6_thickness::naca6_surface) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::naca6_surface_u(ricemath_aero_basic::naca6_thickness::Naca6Family::S64, m(0.12, 0.000_12), m(0.8, 0.0008), m(0.4, 0.0004), m(0.3, 0.0003)).unwrap();
/// assert!(r[0].std_dev >= 0.0);
/// ```
pub fn naca6_surface_u<T: Float>(
    family: Naca6Family,
    t: Measured<T>,
    a: Measured<T>,
    design_cl: Measured<T>,
    x: Measured<T>,
) -> Result<[Uncertain<T>; 4], UncertainError> {
    let plain_result = crate::naca6_thickness::naca6_surface(
        family,
        t.value(),
        a.value(),
        design_cl.value(),
        x.value(),
    )?;
    let (spread, warning) = std_devs(
        |[t, a, design_cl, x]: &[f64; 4]| {
            crate::naca6_thickness::naca6_surface::<f64>(family, *t, *a, *design_cl, *x).ok()
        },
        &["t", "a", "design_cl", "x"],
        &[
            t.value().to_f64(),
            a.value().to_f64(),
            design_cl.value().to_f64(),
            x.value().to_f64(),
        ],
        &[
            t.std_dev().to_f64(),
            a.std_dev().to_f64(),
            design_cl.std_dev().to_f64(),
            x.std_dev().to_f64(),
        ],
    )?;
    let mut out = [Uncertain {
        value: T::ZERO,
        std_dev: T::ZERO,
        warning,
    }; 4];
    for ((o, value), sd) in out.iter_mut().zip(plain_result).zip(spread) {
        o.value = value;
        o.std_dev = T::from_f64(sd);
    }
    Ok(out)
}

/// [`sutherland_viscosity`](crate::viscosity::sutherland_viscosity) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::sutherland_viscosity_u(m(300.0, 0.3), m(1.716e-5, 1.716E-8), m(273.15, 0.273_15), m(110.4, 0.1104)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn sutherland_viscosity_u<T: Float>(
    t: Measured<T>,
    mu_ref: Measured<T>,
    t_ref: Measured<T>,
    s: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::viscosity::sutherland_viscosity(
        t.value(),
        mu_ref.value(),
        t_ref.value(),
        s.value(),
    )?;
    let (numeric_spread, warning) = std_devs(
        |[t, mu_ref, t_ref, s]: &[f64; 4]| {
            crate::viscosity::sutherland_viscosity::<f64>(*t, *mu_ref, *t_ref, *s)
                .ok()
                .map(|r| [r])
        },
        &["t", "mu_ref", "t_ref", "s"],
        &[
            t.value().to_f64(),
            mu_ref.value().to_f64(),
            t_ref.value().to_f64(),
            s.value().to_f64(),
        ],
        &[
            t.std_dev().to_f64(),
            mu_ref.std_dev().to_f64(),
            t_ref.std_dev().to_f64(),
            s.std_dev().to_f64(),
        ],
    )?;

    let _ = numeric_spread;
    let [a, b, c, d] = [
        t.value().to_f64(),
        mu_ref.value().to_f64(),
        t_ref.value().to_f64(),
        s.value().to_f64(),
    ];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::viscosity::sutherland_viscosity(a, b, c, d)? * (1.5 / a - 1.0 / (a + d)),
            crate::viscosity::sutherland_viscosity(a, b, c, d)? / b,
            crate::viscosity::sutherland_viscosity(a, b, c, d)? * (1.0 / (c + d) - 1.5 / c),
            crate::viscosity::sutherland_viscosity(a, b, c, d)? * (1.0 / (c + d) - 1.0 / (a + d)),
        ],
        &["t", "mu_ref", "t_ref", "s"],
        &[a, b, c, d],
        &[
            t.std_dev().to_f64(),
            mu_ref.std_dev().to_f64(),
            t_ref.std_dev().to_f64(),
            s.std_dev().to_f64(),
        ],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`kinematic_viscosity`](crate::viscosity::kinematic_viscosity) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::kinematic_viscosity_u(m(2.0e-5, 2E-8), m(2.0, 0.002)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn kinematic_viscosity_u<T: Float>(
    mu: Measured<T>,
    density: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::viscosity::kinematic_viscosity(mu.value(), density.value())?;
    let (numeric_spread, warning) = std_devs(
        |[mu, density]: &[f64; 2]| {
            crate::viscosity::kinematic_viscosity::<f64>(*mu, *density)
                .ok()
                .map(|r| [r])
        },
        &["mu", "density"],
        &[mu.value().to_f64(), density.value().to_f64()],
        &[mu.std_dev().to_f64(), density.std_dev().to_f64()],
    )?;

    let _ = numeric_spread;
    let [a, b] = [mu.value().to_f64(), density.value().to_f64()];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[1.0 / b, -a / (b * b)],
        &["mu", "density"],
        &[a, b],
        &[mu.std_dev().to_f64(), density.std_dev().to_f64()],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`reynolds_number`](crate::viscosity::reynolds_number) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::reynolds_number_u(m(1.225, 0.001_225), m(50.0, 0.05), m(1.0, 0.001), m(1.8e-5, 1.8E-8)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn reynolds_number_u<T: Float>(
    density: Measured<T>,
    speed: Measured<T>,
    length: Measured<T>,
    mu: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::viscosity::reynolds_number(
        density.value(),
        speed.value(),
        length.value(),
        mu.value(),
    )?;
    let (numeric_spread, warning) = std_devs(
        |[density, speed, length, mu]: &[f64; 4]| {
            crate::viscosity::reynolds_number::<f64>(*density, *speed, *length, *mu)
                .ok()
                .map(|r| [r])
        },
        &["density", "speed", "length", "mu"],
        &[
            density.value().to_f64(),
            speed.value().to_f64(),
            length.value().to_f64(),
            mu.value().to_f64(),
        ],
        &[
            density.std_dev().to_f64(),
            speed.std_dev().to_f64(),
            length.std_dev().to_f64(),
            mu.std_dev().to_f64(),
        ],
    )?;

    let _ = numeric_spread;
    let [a, b, c, d] = [
        density.value().to_f64(),
        speed.value().to_f64(),
        length.value().to_f64(),
        mu.value().to_f64(),
    ];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[b * c / d, a * c / d, a * b / d, -a * b * c / (d * d)],
        &["density", "speed", "length", "mu"],
        &[a, b, c, d],
        &[
            density.std_dev().to_f64(),
            speed.std_dev().to_f64(),
            length.std_dev().to_f64(),
            mu.std_dev().to_f64(),
        ],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}

/// [`reynolds_per_length`](crate::viscosity::reynolds_per_length) for independent measured inputs, with first-order standard deviation.
///
/// Units and valid range: see the plain function. The value is the plain result, bit for bit.
///
/// Precision: checked central differences in f64; the spread is rounded to T.
/// Exact inputs are not varied. Domain limits within two standard deviations give a warning.
///
/// # Errors
/// Those of the plain function; a nonfinite slope or unequal slopes on the two sides.
///
/// # Usage
/// ```
/// use ricemath_aero_basic::uncertain::Measured;
/// let m = |v: f64, sd: f64| Measured::new(v, sd).unwrap();
/// let r = ricemath_aero_basic::uncertain_rest::reynolds_per_length_u(m(0.7, 0.0007), m(54_000.0, 54.0), m(260.0, 0.26), m(1.8e-5, 1.8E-8)).unwrap();
/// assert!(r.std_dev >= 0.0);
/// ```
pub fn reynolds_per_length_u<T: Float>(
    mach: Measured<T>,
    static_pressure: Measured<T>,
    temperature: Measured<T>,
    mu: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let plain_result = crate::viscosity::reynolds_per_length(
        mach.value(),
        static_pressure.value(),
        temperature.value(),
        mu.value(),
    )?;
    let (numeric_spread, warning) = std_devs(
        |[mach, static_pressure, temperature, mu]: &[f64; 4]| {
            crate::viscosity::reynolds_per_length::<f64>(*mach, *static_pressure, *temperature, *mu)
                .ok()
                .map(|r| [r])
        },
        &["mach", "static_pressure", "temperature", "mu"],
        &[
            mach.value().to_f64(),
            static_pressure.value().to_f64(),
            temperature.value().to_f64(),
            mu.value().to_f64(),
        ],
        &[
            mach.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            temperature.std_dev().to_f64(),
            mu.std_dev().to_f64(),
        ],
    )?;

    let _ = numeric_spread;
    let [a, b, c, d] = [
        mach.value().to_f64(),
        static_pressure.value().to_f64(),
        temperature.value().to_f64(),
        mu.value().to_f64(),
    ];
    let spread = [crate::numeric_slope::analytic_std_dev(
        &[
            crate::viscosity::reynolds_per_length(1.0_f64, b, c, d)?,
            crate::viscosity::reynolds_per_length(a, b, c, d)? / b,
            -crate::viscosity::reynolds_per_length(a, b, c, d)? / (2.0 * c),
            -crate::viscosity::reynolds_per_length(a, b, c, d)? / d,
        ],
        &["mach", "static_pressure", "temperature", "mu"],
        &[a, b, c, d],
        &[
            mach.std_dev().to_f64(),
            static_pressure.std_dev().to_f64(),
            temperature.std_dev().to_f64(),
            mu.std_dev().to_f64(),
        ],
    )?];
    let [sd] = spread;
    Ok(Uncertain {
        value: plain_result,
        std_dev: T::from_f64(sd),
        warning,
    })
}
