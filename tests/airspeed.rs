//! Tests of the modules `airspeed` and `viscosity` against the independent mpmath values of
//! `tests/fixtures/airspeed.tsv` (made by `tools/oracle/gen_airspeed.py`), the check values of the
//! task text, the round trips, the continuity at Mach 1, the uncertain forms and the input errors.

use ricemath_aero_basic::Error;
use ricemath_aero_basic::airspeed::{
    cas_from_mach, cas_from_mach_at_altitude, cas_from_mach_u, cas_from_tas,
    cas_from_tas_at_altitude, compressibility_ratio, dynamic_pressure,
    dynamic_pressure_at_altitude, dynamic_pressure_from_tas, dynamic_pressure_gamma, eas_from_cas,
    eas_from_cas_at_altitude, eas_from_mach, eas_from_tas, feet_to_m, impact_pressure,
    impact_pressure_at_altitude, impact_pressure_gamma, knots_to_ms, mach_from_cas,
    mach_from_cas_at_altitude, mach_from_impact_pressure, mach_from_impact_pressure_gamma,
    mach_from_impact_pressure_u, mach_from_tas, static_temperature, tas_from_cas,
    tas_from_cas_at_altitude, tas_from_cas_u, tas_from_eas, tas_from_mach,
    tas_from_mach_at_altitude, total_temperature, total_temperature_u,
};
use ricemath_aero_basic::atmosphere::standard_atmosphere;
use ricemath_aero_basic::uncertain::{Measured, UncertainError};
use ricemath_aero_basic::viscosity::{
    kinematic_viscosity, reynolds_number, reynolds_per_length, sutherland_viscosity,
};

struct Row {
    function: String,
    args: Vec<f64>,
    value: f64,
}

fn rows() -> Vec<Row> {
    include_str!("fixtures/airspeed.tsv")
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| {
            let f: Vec<&str> = l.split('\t').collect();
            Row {
                function: f[0].to_owned(),
                args: f[2].split(',').map(|a| a.parse().unwrap()).collect(),
                value: f[3].parse().unwrap(),
            }
        })
        .collect()
}

fn close(got: f64, want: f64, rel: f64) -> bool {
    (got - want).abs() <= rel * want.abs() + 1e-300
}

fn invalid<T: core::fmt::Debug>(r: Result<T, Error>, name: &str) {
    match r {
        Err(Error::InvalidInput { name: n, .. }) => assert_eq!(n, name),
        other => panic!("want invalid {name}, got {other:?}"),
    }
}

#[test]
fn fixture_rows_agree_in_f64() {
    let all = rows();
    assert!(all.len() > 1000);
    for r in &all {
        let a = &r.args;
        let got = match r.function.as_str() {
            "impact_pressure" => impact_pressure(a[0], a[1]),
            "mach_from_impact_pressure" => mach_from_impact_pressure(a[0], a[1]),
            "cas_from_mach" => cas_from_mach(a[0], a[1]),
            "mach_from_cas" => mach_from_cas(a[0], a[1]),
            "tas_from_mach" => tas_from_mach(a[0], a[1]),
            "mach_from_tas" => mach_from_tas(a[0], a[1]),
            "cas_from_tas" => cas_from_tas(a[0], a[1], a[2]),
            "tas_from_cas" => tas_from_cas(a[0], a[1], a[2]),
            "eas_from_mach" => eas_from_mach(a[0], a[1]),
            "eas_from_tas" => eas_from_tas(a[0], a[1]),
            "eas_from_cas" => eas_from_cas(a[0], a[1]),
            "dynamic_pressure" => dynamic_pressure(a[0], a[1]),
            "dynamic_pressure_from_tas" => dynamic_pressure_from_tas(a[0], a[1]),
            "total_temperature" => total_temperature(a[0], a[1], a[2]),
            "sutherland_viscosity" => sutherland_viscosity(a[0], a[1], a[2], a[3]),
            "reynolds_per_length" => reynolds_per_length(a[0], a[1], a[2], a[3]),
            "compressibility_ratio" => compressibility_ratio(a[0]),
            other => panic!("unknown function {other}"),
        }
        .unwrap();
        assert!(
            close(got, r.value, 1e-12),
            "{} {:?}: {got} vs {}",
            r.function,
            a,
            r.value
        );
    }
}

#[test]
fn check_values_of_the_task() {
    let a0 = (1.4_f64 * (8.31432 / 0.028_964_4) * 288.15).sqrt();
    // The task text gives a0 = 340.293_988_026_089 for R = 287.05287; the atmosphere constants give
    // R = 8.31432/0.028_964_4, so a0 differs by 3.5e-7 relative. The ratios do not depend on R.
    assert!(close(a0, 340.293_988_026_089, 1e-6));
    let qc = impact_pressure(0.8_f64, 26436.0).unwrap();
    assert!(close(qc, 13_861.452_492_692_433, 1e-12));
    assert!(close(
        mach_from_impact_pressure(qc, 26436.0).unwrap(),
        0.8,
        1e-12
    ));
    let cas = cas_from_mach(0.8_f64, 26436.0).unwrap();
    assert!(close(cas / a0, 0.431_933_359_917_293_9, 1e-12));
    assert!(close(cas, 146.984_325_607_764, 1e-6));
    let eas = eas_from_mach(0.8_f64, 26436.0).unwrap();
    assert!(close(eas / a0, 0.408_629_345_819_642_5, 1e-12));
    assert!(close(
        dynamic_pressure(0.8_f64, 26436.0).unwrap(),
        11843.328,
        1e-12
    ));
    assert!(close(
        compressibility_ratio(0.8_f64).unwrap(),
        1.170_401_807_050_554_9,
        1e-12
    ));
    // Mach 2: Pt2/P = 5.640_440_812_823_316, CAS = 2 a0 at sea-level pressure.
    let qc2 = impact_pressure(2.0_f64, 101_325.0).unwrap();
    assert!(close(qc2 / 101_325.0, 4.640_440_812_823_316, 1e-12));
    assert!(close(
        cas_from_mach(2.0_f64, 101_325.0).unwrap() / a0,
        2.0,
        1e-12
    ));
    // Mach 1.5 at 30000 Pa: the subsonic CAS formula applies.
    let qc3 = impact_pressure(1.5_f64, 30000.0).unwrap();
    assert!(close(qc3, 72_398.242_902_581_84, 1e-12));
    assert!(close(qc3 / 101_325.0, 0.714_515_103_899_154_6, 1e-12));
    assert!(close(
        cas_from_mach(1.5_f64, 30000.0).unwrap() / a0,
        0.912_508_397_693_538_5,
        1e-12
    ));
    assert!(close(
        total_temperature(223.15_f64, 0.8, 1.0).unwrap(),
        251.7132,
        1e-12
    ));
    assert!(close(
        total_temperature(223.15_f64, 0.8, 0.85).unwrap(),
        247.42872,
        1e-12
    ));
    assert!(close(
        sutherland_viscosity(300.0_f64, 1.716e-5, 273.15, 110.4).unwrap(),
        1.845_916_251_197_580_4e-5,
        1e-12
    ));
    assert!(close(knots_to_ms(1.0_f64).unwrap(), 1852.0 / 3600.0, 1e-15));
    assert!(close(feet_to_m(1.0_f64).unwrap(), 0.3048, 1e-15));
}

#[test]
fn round_trips_to_1e_12() {
    for k in 0..80 {
        let (m, p, t) = (
            5.0 * f64::from(k) / 79.0,
            101_325.0 * 0.0118_f64.powf(f64::from(k) / 79.0),
            288.15 - 71.5 * f64::from(k) / 79.0,
        );
        let cas = cas_from_mach(m, p).unwrap();
        let back = mach_from_cas(cas, p).unwrap();
        assert!((back - m).abs() <= 1e-12 * m.max(1e-3), "mach {m} {back}");
        let tas = tas_from_mach(m, t).unwrap();
        let cas2 = cas_from_tas(tas, p, t).unwrap();
        let tas2 = tas_from_cas(cas2, p, t).unwrap();
        assert!(
            (tas2 - tas).abs() <= 1e-12 * tas.max(1e-3),
            "tas {tas} {tas2}"
        );
        let e = eas_from_tas(tas, p / (287.05287 * t)).unwrap();
        let t3 = tas_from_eas(e, p / (287.05287 * t)).unwrap();
        assert!((t3 - tas).abs() <= 1e-12 * tas.max(1e-3));
        let q = static_temperature(total_temperature(t, m, 0.9).unwrap(), m, 0.9).unwrap();
        assert!((q - t).abs() <= 1e-12 * t);
    }
}

#[test]
fn continuity_at_mach_one_and_at_cas_a0() {
    let limit = 1.2_f64.powf(3.5) - 1.0;
    assert!(close(limit, 0.892_929_158_737_853_8, 1e-15));
    let p = 50000.0;
    let eps = 1e-9;
    let below = impact_pressure(1.0 - eps, p).unwrap();
    let above = impact_pressure(1.0 + eps, p).unwrap();
    let at = impact_pressure(1.0, p).unwrap();
    assert!(close(at, limit * p, 1e-14));
    assert!(below < at && at < above && (above - below) / p < 5e-9);
    // Derivative dM/dqc on both sides of M = 1 (through the uncertain form).
    let slope = |m: f64| {
        let qc = impact_pressure(m, p).unwrap();
        let r = mach_from_impact_pressure_u(Measured::new(qc, 1.0).unwrap(), Measured::exact(p))
            .unwrap();
        r.std_dev
    };
    let (s1, s2) = (slope(1.0 - 1e-7), slope(1.0 + 1e-7));
    assert!(((s1 - s2) / s1).abs() < 1e-6, "{s1} {s2}");
    // CAS = a0 at P0 for Mach 1, and continuity across it.
    let a0 = cas_from_mach(1.0_f64, 101_325.0).unwrap();
    for d in [-1e-9, 1e-9] {
        let c = cas_from_mach(1.0 + d, 101_325.0).unwrap();
        assert!((c - a0).abs() < 1e-6);
    }
}

#[test]
fn uncertain_forms_match_finite_differences() {
    let m = |v: f64, s: f64| Measured::new(v, s).unwrap();
    let check = |plain: &dyn Fn(&[f64]) -> f64, x: &[f64], sd: &[f64], got: f64| {
        let mut var = 0.0;
        for i in 0..x.len() {
            let h = 1e-6 * x[i].abs();
            let (mut a, mut b) = (x.to_vec(), x.to_vec());
            a[i] += h;
            b[i] -= h;
            let g = (plain(&a) - plain(&b)) / (2.0 * h);
            var += g * g * sd[i] * sd[i];
        }
        assert!(
            (got - var.sqrt()).abs() <= 1e-6 * got,
            "{got} {}",
            var.sqrt()
        );
    };
    for (qc, p) in [(5000.0, 26436.0), (13861.45, 26436.0), (60000.0, 30000.0)] {
        let r = mach_from_impact_pressure_u(m(qc, 30.0), m(p, 40.0)).unwrap();
        assert_eq!(r.value, mach_from_impact_pressure(qc, p).unwrap());
        check(
            &|x| mach_from_impact_pressure(x[0], x[1]).unwrap(),
            &[qc, p],
            &[30.0, 40.0],
            r.std_dev,
        );
    }
    for (mach, p) in [
        (0.3, 90000.0),
        (0.8, 26436.0),
        (1.5, 30000.0),
        (2.5, 20000.0),
    ] {
        let r = cas_from_mach_u(m(mach, 0.01), m(p, 50.0)).unwrap();
        assert_eq!(r.value, cas_from_mach(mach, p).unwrap());
        check(
            &|x| cas_from_mach(x[0], x[1]).unwrap(),
            &[mach, p],
            &[0.01, 50.0],
            r.std_dev,
        );
    }
    let r = tas_from_cas_u(m(150.0, 1.0), m(26436.0, 100.0), m(223.15, 1.0)).unwrap();
    assert_eq!(r.value, tas_from_cas(150.0, 26436.0, 223.15).unwrap());
    check(
        &|x| tas_from_cas(x[0], x[1], x[2]).unwrap(),
        &[150.0, 26436.0, 223.15],
        &[1.0, 100.0, 1.0],
        r.std_dev,
    );
    let r = total_temperature_u(m(223.15, 0.5), m(0.8, 0.01), m(0.9, 0.02)).unwrap();
    assert_eq!(r.value, total_temperature(223.15, 0.8, 0.9).unwrap());
    check(
        &|x| total_temperature(x[0], x[1], x[2]).unwrap(),
        &[223.15, 0.8, 0.9],
        &[0.5, 0.01, 0.02],
        r.std_dev,
    );
    // Mach 0: no finite slope, so no standard deviation.
    let r = mach_from_impact_pressure_u(m(0.0, 1.0), m(26436.0, 1.0));
    assert!(matches!(r, Err(UncertainError::Unavailable(_))));
    let r = mach_from_impact_pressure_u(m(-1.0, 1.0), m(26436.0, 1.0));
    assert!(matches!(r, Err(UncertainError::Plain(_))));
}

#[test]
fn at_altitude_forms_use_the_atmosphere() {
    let [t, p, rho, a] = standard_atmosphere(11000.0_f64).unwrap();
    assert_eq!(
        cas_from_mach_at_altitude(0.8_f64, 11000.0).unwrap(),
        cas_from_mach(0.8, p).unwrap()
    );
    assert_eq!(
        impact_pressure_at_altitude(0.8_f64, 11000.0).unwrap(),
        impact_pressure(0.8, p).unwrap()
    );
    assert_eq!(
        dynamic_pressure_at_altitude(0.8_f64, 11000.0).unwrap(),
        dynamic_pressure(0.8, p).unwrap()
    );
    assert!(close(
        tas_from_mach_at_altitude(0.8_f64, 11000.0).unwrap(),
        0.8 * a,
        1e-12
    ));
    let cas = cas_from_mach(0.8_f64, p).unwrap();
    assert_eq!(
        mach_from_cas_at_altitude(cas, 11000.0).unwrap(),
        mach_from_cas(cas, p).unwrap()
    );
    assert_eq!(
        tas_from_cas_at_altitude(cas, 11000.0).unwrap(),
        tas_from_cas(cas, p, t).unwrap()
    );
    let tas = tas_from_cas_at_altitude(cas, 11000.0).unwrap();
    assert!(close(
        cas_from_tas_at_altitude(tas, 11000.0).unwrap(),
        cas,
        1e-12
    ));
    assert_eq!(
        eas_from_cas_at_altitude(cas, 11000.0).unwrap(),
        eas_from_cas(cas, p).unwrap()
    );
    // Density: EAS from TAS with the atmosphere density equals EAS from Mach.
    let e = eas_from_tas(tas, rho).unwrap();
    assert!(close(e, eas_from_mach(0.8, p).unwrap(), 1e-9));
    invalid(cas_from_mach_at_altitude(0.8_f64, 90000.0), "h");
}

#[test]
fn gamma_forms() {
    let q = impact_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap();
    assert_eq!(q, impact_pressure(0.8, 26436.0).unwrap());
    let m = mach_from_impact_pressure_gamma(q, 26436.0, 1.4).unwrap();
    assert!(close(m, 0.8, 1e-12));
    for g in [1.1_f64, 1.3, 5.0 / 3.0] {
        for mach in [0.5, 1.0, 1.7, 4.0] {
            let q = impact_pressure_gamma(mach, 1000.0, g).unwrap();
            let back = mach_from_impact_pressure_gamma(q, 1000.0, g).unwrap();
            assert!((back - mach).abs() < 1e-12, "{g} {mach} {back}");
        }
    }
    assert!(close(
        dynamic_pressure_gamma(0.8_f64, 26436.0, 1.4).unwrap(),
        11843.328,
        1e-12
    ));
}

#[test]
fn errors_for_each_limited_argument() {
    invalid(impact_pressure(-0.1_f64, 1000.0), "mach");
    invalid(impact_pressure(f64::NAN, 1000.0), "mach");
    invalid(impact_pressure(0.5_f64, 0.0), "static_pressure");
    invalid(impact_pressure(0.5_f64, -5.0), "static_pressure");
    invalid(impact_pressure_gamma(0.5_f64, 1000.0, 1.0), "gamma");
    invalid(mach_from_impact_pressure(-1.0_f64, 1000.0), "qc");
    invalid(mach_from_impact_pressure(10.0_f64, 0.0), "static_pressure");
    invalid(
        mach_from_impact_pressure_gamma(10.0_f64, 1000.0, 0.5),
        "gamma",
    );
    // Mach above 10 in the solver.
    let big = impact_pressure(11.0_f64, 1000.0).unwrap();
    invalid(mach_from_impact_pressure(big, 1000.0), "qc");
    let ok = impact_pressure(10.0_f64, 1000.0).unwrap();
    assert!(close(
        mach_from_impact_pressure(ok, 1000.0).unwrap(),
        10.0,
        1e-12
    ));
    invalid(cas_from_mach(-1.0_f64, 1000.0), "mach");
    invalid(cas_from_mach(1.0_f64, 0.0), "static_pressure");
    invalid(mach_from_cas(-1.0_f64, 1000.0), "cas");
    invalid(mach_from_cas(100.0_f64, -1.0), "static_pressure");
    invalid(mach_from_cas(4000.0_f64, 101_325.0), "cas");
    invalid(tas_from_mach(0.5_f64, 0.0), "temperature");
    invalid(tas_from_mach(-0.5_f64, 250.0), "mach");
    invalid(mach_from_tas(-1.0_f64, 250.0), "tas");
    invalid(mach_from_tas(1.0_f64, -250.0), "temperature");
    invalid(cas_from_tas(-1.0_f64, 1000.0, 250.0), "tas");
    invalid(cas_from_tas(1.0_f64, 0.0, 250.0), "static_pressure");
    invalid(cas_from_tas(1.0_f64, 1000.0, 0.0), "temperature");
    invalid(tas_from_cas(-1.0_f64, 1000.0, 250.0), "cas");
    invalid(tas_from_cas(1.0_f64, 0.0, 250.0), "static_pressure");
    invalid(tas_from_cas(1.0_f64, 1000.0, 0.0), "temperature");
    invalid(eas_from_mach(-1.0_f64, 1000.0), "mach");
    invalid(eas_from_mach(1.0_f64, 0.0), "static_pressure");
    invalid(eas_from_tas(-1.0_f64, 1.0), "tas");
    invalid(eas_from_tas(1.0_f64, 0.0), "density");
    invalid(tas_from_eas(-1.0_f64, 1.0), "eas");
    invalid(tas_from_eas(1.0_f64, 0.0), "density");
    invalid(eas_from_cas(-1.0_f64, 1000.0), "cas");
    invalid(eas_from_cas(1.0_f64, 0.0), "static_pressure");
    invalid(dynamic_pressure(-1.0_f64, 1000.0), "mach");
    invalid(dynamic_pressure(1.0_f64, 0.0), "static_pressure");
    invalid(dynamic_pressure_from_tas(-1.0_f64, 1.0), "tas");
    invalid(dynamic_pressure_from_tas(1.0_f64, 0.0), "density");
    invalid(compressibility_ratio(-1.0_f64), "mach");
    assert_eq!(compressibility_ratio(0.0_f64).unwrap(), 1.0);
    invalid(total_temperature(0.0_f64, 0.5, 1.0), "static_temperature");
    invalid(total_temperature(250.0_f64, -0.5, 1.0), "mach");
    invalid(total_temperature(250.0_f64, 0.5, 1.5), "recovery_factor");
    invalid(total_temperature(250.0_f64, 0.5, -0.1), "recovery_factor");
    invalid(static_temperature(0.0_f64, 0.5, 1.0), "total_temperature");
    invalid(static_temperature(250.0_f64, -0.5, 1.0), "mach");
    invalid(static_temperature(250.0_f64, 0.5, 2.0), "recovery_factor");
    invalid(knots_to_ms(f64::INFINITY), "knots");
    invalid(feet_to_m(f64::NAN), "feet");
}

#[test]
fn viscosity_functions() {
    let ok = |t: f64| sutherland_viscosity(t, 1.716e-5, 273.15, 110.4);
    assert!(ok(250.0).unwrap() < ok(300.0).unwrap());
    invalid(ok(0.0), "t");
    invalid(
        sutherland_viscosity(300.0_f64, 0.0, 273.15, 110.4),
        "mu_ref",
    );
    invalid(sutherland_viscosity(300.0_f64, 1e-5, -1.0, 110.4), "t_ref");
    invalid(sutherland_viscosity(300.0_f64, 1e-5, 273.15, -1.0), "s");
    assert_eq!(kinematic_viscosity(2.0e-5_f64, 2.0).unwrap(), 1.0e-5);
    invalid(kinematic_viscosity(0.0_f64, 1.0), "mu");
    invalid(kinematic_viscosity(1.0e-5_f64, 0.0), "density");
    let re = reynolds_number(1.225_f64, 50.0, 1.0, 1.8e-5).unwrap();
    assert!(close(re, 1.225 * 50.0 / 1.8e-5, 1e-14));
    assert_eq!(reynolds_number(1.225_f64, 0.0, 1.0, 1.8e-5).unwrap(), 0.0);
    invalid(reynolds_number(0.0_f64, 1.0, 1.0, 1e-5), "density");
    invalid(reynolds_number(1.0_f64, -1.0, 1.0, 1e-5), "speed");
    invalid(reynolds_number(1.0_f64, 1.0, 0.0, 1e-5), "length");
    invalid(reynolds_number(1.0_f64, 1.0, 1.0, 0.0), "mu");
    invalid(reynolds_per_length(-1.0_f64, 1000.0, 250.0, 1e-5), "mach");
    invalid(
        reynolds_per_length(1.0_f64, 0.0, 250.0, 1e-5),
        "static_pressure",
    );
    invalid(
        reynolds_per_length(1.0_f64, 1000.0, 0.0, 1e-5),
        "temperature",
    );
    invalid(reynolds_per_length(1.0_f64, 1000.0, 250.0, 0.0), "mu");
}

#[test]
fn f32_gives_the_rounded_f64_result() {
    let a = cas_from_mach(0.8_f32, 26436.0).unwrap();
    let b = cas_from_mach(0.8_f64, 26436.0_f64).unwrap();
    assert!((f64::from(a) - b).abs() < 1e-3 * b);
}
