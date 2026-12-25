//! Propagation helpers for the four uncertain airspeed functions.
use ricemath_aero_basic as aero;
use ricemath_aero_basic::Float;
use ricemath_aero_basic::uncertain::{
    Propagated, Unavailable, Uncertain, UncertainError, Warning, WarningKind,
};

const GAMMA: f64 = 1.4;
const GAS_R: f64 = 8.31432;
const MOLAR_MASS: f64 = 0.028_964_4;
const P0: f64 = 101_325.0;
const T0: f64 = 288.15;

struct Range {
    lo: f64,
    hi: f64,
    lo_open: bool,
}

const fn from(lo: f64, open: bool) -> Range {
    Range {
        lo,
        hi: f64::INFINITY,
        lo_open: open,
    }
}

fn r_air() -> f64 {
    GAS_R / MOLAR_MASS
}

fn a0() -> f64 {
    Float::sqrt(GAMMA * r_air() * T0)
}

fn sound(t: f64) -> f64 {
    Float::sqrt(GAMMA * r_air() * t)
}

fn qc_ratio(m: f64) -> f64 {
    aero::airspeed::impact_pressure(m, 1.0_f64).unwrap_or(f64::NAN)
}

fn qc_ratio_slope(m: f64) -> f64 {
    if m <= 1.0 {
        let base = 1.0 + (GAMMA - 1.0) / 2.0 * m * m;
        // 1 / (GAMMA - 1) = 2.5 for GAMMA = 1.4.
        GAMMA * m * base * base * Float::sqrt(base)
    } else {
        let m2 = m * m;
        let d = 4.0 * GAMMA * m2 - 2.0 * (GAMMA - 1.0);
        let b = (2.0 * GAMMA * m2 + 1.0 - GAMMA) / (GAMMA + 1.0);
        let dln_a = 2.0 / m - 8.0 * GAMMA * m / d;
        let db = 4.0 * GAMMA * m / (GAMMA + 1.0);
        (qc_ratio(m) + 1.0) * (GAMMA / (GAMMA - 1.0) * dln_a + db / b)
    }
}

fn at<const N: usize>(m: &[[f64; N]; N], i: usize, j: usize) -> f64 {
    m.get(i).and_then(|r| r.get(j)).copied().unwrap_or(f64::NAN)
}

fn check_std_devs<T: Float, const N: usize>(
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

fn check_corr<T: Float, const N: usize>(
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

fn assemble_prop<T: Float, const N: usize>(
    value: T,
    gradient: &[f64; N],
    names: &[&'static str; N],
    values: &[f64; N],
    std_devs: &[T; N],
    ranges: &[Range; N],
    corr: Option<&[[T; N]; N]>,
) -> Result<Propagated<T, N>, UncertainError> {
    let sd = check_std_devs(names, std_devs)?;
    let cm = check_corr(corr)?;
    for g in gradient {
        if !g.is_finite() {
            return Err(UncertainError::Unavailable(Unavailable {
                reason: "no finite slope for an input",
            }));
        }
    }
    let mut var = 0.0;
    for (i, (gi, ui)) in gradient.iter().zip(&sd).enumerate() {
        for (j, (gj, uj)) in gradient.iter().zip(&sd).enumerate() {
            if *ui > 0.0 && *uj > 0.0 {
                var += gi * gj * ui * uj * at(&cm, i, j);
            }
        }
    }
    let out_sd = if var > 0.0 { Float::sqrt(var) } else { 0.0 };
    if !out_sd.is_finite() {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "standard deviation is not finite",
        }));
    }
    let mut warning = None;
    for (((v, u), n), r) in values.iter().zip(&sd).zip(names).zip(ranges) {
        let (lo, hi) = (v - 2.0 * u, v + 2.0 * u);
        if *u > 0.0 && (lo < r.lo || (r.lo_open && lo <= r.lo) || hi > r.hi) {
            warning = Some(Warning {
                kind: WarningKind::NearLimit,
                input: n,
            });
            break;
        }
    }
    let mut g_out = [T::ZERO; N];
    for (dst, src) in g_out.iter_mut().zip(gradient) {
        *dst = T::from_f64(*src);
    }
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev: T::from_f64(out_sd),
            warning,
        },
        gradient: g_out,
    })
}

pub(super) fn mach_from_impact_pressure_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    let [qc, static_pressure] = *values;
    let value = aero::airspeed::mach_from_impact_pressure(qc, static_pressure)?;
    let (q, p, m) = (qc.to_f64(), static_pressure.to_f64(), value.to_f64());
    let slope = qc_ratio_slope(m);
    let g = [1.0 / (p * slope), -(q / p) / (p * slope)];
    assemble_prop(
        value,
        &g,
        &["qc", "static_pressure"],
        &[q, p],
        std_devs,
        &[from(0.0, false), from(0.0, true)],
        corr,
    )
}

pub(super) fn cas_from_mach_propagate<T: Float>(
    values: &[T; 2],
    std_devs: &[T; 2],
    corr: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    let [mach, static_pressure] = *values;
    let value = aero::airspeed::cas_from_mach(mach, static_pressure)?;
    let (m, p) = (mach.to_f64(), static_pressure.to_f64());
    let mc = value.to_f64() / a0();
    let sc = qc_ratio_slope(mc);
    let g = [
        a0() * (p / P0) * qc_ratio_slope(m) / sc,
        a0() * (qc_ratio(m) / P0) / sc,
    ];
    assemble_prop(
        value,
        &g,
        &["mach", "static_pressure"],
        &[m, p],
        std_devs,
        &[from(0.0, false), from(0.0, true)],
        corr,
    )
}

pub(super) fn tas_from_cas_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    let [cas, static_pressure, temperature] = *values;
    let value = aero::airspeed::tas_from_cas(cas, static_pressure, temperature)?;
    let (c, p, t) = (cas.to_f64(), static_pressure.to_f64(), temperature.to_f64());
    let a = sound(t);
    let m = value.to_f64() / a;
    let mc = c / a0();
    let x = qc_ratio(mc) * P0 / p;
    let sm = qc_ratio_slope(m);
    let dm_dcas = (P0 / p) * qc_ratio_slope(mc) / (a0() * sm);
    let dm_dpres = -(x / p) / sm;
    let g = [a * dm_dcas, a * dm_dpres, m * a / (2.0 * t)];
    assemble_prop(
        value,
        &g,
        &["cas", "static_pressure", "temperature"],
        &[c, p, t],
        std_devs,
        &[from(0.0, false), from(0.0, true), from(0.0, true)],
        corr,
    )
}

pub(super) fn total_temperature_propagate<T: Float>(
    values: &[T; 3],
    std_devs: &[T; 3],
    corr: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    let [static_temperature, mach, recovery_factor] = *values;
    let value = aero::airspeed::total_temperature(static_temperature, mach, recovery_factor)?;
    let (t, m, r) = (
        static_temperature.to_f64(),
        mach.to_f64(),
        recovery_factor.to_f64(),
    );
    let k = GAMMA - 1.0;
    let g = [
        1.0 + r * k / 2.0 * m * m,
        t * r * k * m,
        t * k / 2.0 * m * m,
    ];
    assemble_prop(
        value,
        &g,
        &["static_temperature", "mach", "recovery_factor"],
        &[t, m, r],
        std_devs,
        &[
            from(0.0, true),
            from(0.0, false),
            Range {
                lo: 0.0,
                hi: 1.0,
                lo_open: false,
            },
        ],
        corr,
    )
}
