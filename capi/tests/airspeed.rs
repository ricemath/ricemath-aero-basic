//! Replays `tests/fixtures/airspeed.tsv` through the C exports of the airspeed and viscosity
//! functions (relative 1e-12, the bound of `tests/airspeed.rs`), checks every export against the
//! Rust core in `f64` and `f32`, and checks one invalid input per function with its error detail.

use ricemath_aero_basic::Float;
use ricemath_aero_basic::airspeed as a;
use ricemath_aero_basic::viscosity as v;
use ricemath_aero_basic_capi as c;

type D = c::RmAerobasicErrorDetail;

macro_rules! caller {
    ($name:ident, $t:ty, ($($p:ident: $pt:ty),*)) => {
        fn $name(f: unsafe extern "C" fn($($pt,)* *mut $t, *mut D) -> i32, args: &[f64]) -> (i32, f64, D) {
            let mut it = args.iter().copied();
            $(let $p = <$t as Float>::from_f64(it.next().unwrap());)*
            let mut out: $t = 0.0;
            let mut d = D::default();
            // SAFETY: `out` and `d` are live locals; the export writes only through them.
            let code = unsafe { f($($p,)* &raw mut out, &raw mut d) };
            (code, out.to_f64(), d)
        }
    };
}
caller!(f1, f64, (a1: f64));
caller!(f2, f64, (a1: f64, a2: f64));
caller!(f3, f64, (a1: f64, a2: f64, a3: f64));
caller!(f4, f64, (a1: f64, a2: f64, a3: f64, a4: f64));
caller!(g1, f32, (a1: f32));
caller!(g2, f32, (a1: f32, a2: f32));
caller!(g3, f32, (a1: f32, a2: f32, a3: f32));
caller!(g4, f32, (a1: f32, a2: f32, a3: f32, a4: f32));

fn h(x: f64) -> f32 {
    Float::from_f64(x)
}

fn at(x: &[f64], i: usize) -> f64 {
    x.get(i).copied().unwrap_or(f64::NAN)
}

fn close(got: f64, want: f64, rel: f64) -> bool {
    (got - want).abs() <= rel * want.abs() + 1e-300
}

struct Entry {
    name: &'static str,
    sample: &'static [f64],
    c64: fn(&[f64]) -> (i32, f64, D),
    c32: fn(&[f64]) -> (i32, f64, D),
    core64: fn(&[f64]) -> Result<f64, ricemath_aero_basic::Error>,
    core32: fn(&[f64]) -> Result<f32, ricemath_aero_basic::Error>,
}

macro_rules! entry {
    ($m:ident, $n:ident, 1, [$($s:expr),*]) => { entry!(@ $m, $n, f1, g1, [$($s),*], |x| $m::$n(at(x, 0)), |x| $m::$n(h(at(x, 0)))) };
    ($m:ident, $n:ident, 2, [$($s:expr),*]) => { entry!(@ $m, $n, f2, g2, [$($s),*], |x| $m::$n(at(x, 0), at(x, 1)), |x| $m::$n(h(at(x, 0)), h(at(x, 1)))) };
    ($m:ident, $n:ident, 3, [$($s:expr),*]) => { entry!(@ $m, $n, f3, g3, [$($s),*], |x| $m::$n(at(x, 0), at(x, 1), at(x, 2)), |x| $m::$n(h(at(x, 0)), h(at(x, 1)), h(at(x, 2)))) };
    ($m:ident, $n:ident, 4, [$($s:expr),*]) => { entry!(@ $m, $n, f4, g4, [$($s),*], |x| $m::$n(at(x, 0), at(x, 1), at(x, 2), at(x, 3)), |x| $m::$n(h(at(x, 0)), h(at(x, 1)), h(at(x, 2)), h(at(x, 3)))) };
    (@ $m:ident, $n:ident, $f:ident, $g:ident, [$($s:expr),*], $k64:expr, $k32:expr) => {
        Entry {
            name: stringify!($n),
            sample: &[$($s),*],
            c64: |x| $f(paste_f64!($n), x),
            c32: |x| $g(paste_f32!($n), x),
            core64: $k64,
            core32: $k32,
        }
    };
}

macro_rules! paste_f64 {
    (impact_pressure) => {
        c::rm_aerobasic_impact_pressure
    };
    (impact_pressure_gamma) => {
        c::rm_aerobasic_impact_pressure_gamma
    };
    (mach_from_impact_pressure) => {
        c::rm_aerobasic_mach_from_impact_pressure
    };
    (mach_from_impact_pressure_gamma) => {
        c::rm_aerobasic_mach_from_impact_pressure_gamma
    };
    (cas_from_mach) => {
        c::rm_aerobasic_cas_from_mach
    };
    (mach_from_cas) => {
        c::rm_aerobasic_mach_from_cas
    };
    (tas_from_mach) => {
        c::rm_aerobasic_tas_from_mach
    };
    (mach_from_tas) => {
        c::rm_aerobasic_mach_from_tas
    };
    (cas_from_tas) => {
        c::rm_aerobasic_cas_from_tas
    };
    (tas_from_cas) => {
        c::rm_aerobasic_tas_from_cas
    };
    (eas_from_mach) => {
        c::rm_aerobasic_eas_from_mach
    };
    (eas_from_tas) => {
        c::rm_aerobasic_eas_from_tas
    };
    (tas_from_eas) => {
        c::rm_aerobasic_tas_from_eas
    };
    (eas_from_cas) => {
        c::rm_aerobasic_eas_from_cas
    };
    (dynamic_pressure) => {
        c::rm_aerobasic_dynamic_pressure
    };
    (dynamic_pressure_gamma) => {
        c::rm_aerobasic_dynamic_pressure_gamma
    };
    (dynamic_pressure_from_tas) => {
        c::rm_aerobasic_dynamic_pressure_from_tas
    };
    (compressibility_ratio) => {
        c::rm_aerobasic_compressibility_ratio
    };
    (total_temperature) => {
        c::rm_aerobasic_total_temperature
    };
    (static_temperature) => {
        c::rm_aerobasic_static_temperature
    };
    (knots_to_ms) => {
        c::rm_aerobasic_knots_to_ms
    };
    (feet_to_m) => {
        c::rm_aerobasic_feet_to_m
    };
    (impact_pressure_at_altitude) => {
        c::rm_aerobasic_impact_pressure_at_altitude
    };
    (cas_from_mach_at_altitude) => {
        c::rm_aerobasic_cas_from_mach_at_altitude
    };
    (mach_from_cas_at_altitude) => {
        c::rm_aerobasic_mach_from_cas_at_altitude
    };
    (tas_from_mach_at_altitude) => {
        c::rm_aerobasic_tas_from_mach_at_altitude
    };
    (tas_from_cas_at_altitude) => {
        c::rm_aerobasic_tas_from_cas_at_altitude
    };
    (cas_from_tas_at_altitude) => {
        c::rm_aerobasic_cas_from_tas_at_altitude
    };
    (eas_from_cas_at_altitude) => {
        c::rm_aerobasic_eas_from_cas_at_altitude
    };
    (dynamic_pressure_at_altitude) => {
        c::rm_aerobasic_dynamic_pressure_at_altitude
    };
    (sutherland_viscosity) => {
        c::rm_aerobasic_sutherland_viscosity
    };
    (kinematic_viscosity) => {
        c::rm_aerobasic_kinematic_viscosity
    };
    (reynolds_number) => {
        c::rm_aerobasic_reynolds_number
    };
    (reynolds_per_length) => {
        c::rm_aerobasic_reynolds_per_length
    };
}
macro_rules! paste_f32 {
    (impact_pressure) => {
        c::rm_aerobasic_impact_pressure_f32
    };
    (impact_pressure_gamma) => {
        c::rm_aerobasic_impact_pressure_gamma_f32
    };
    (mach_from_impact_pressure) => {
        c::rm_aerobasic_mach_from_impact_pressure_f32
    };
    (mach_from_impact_pressure_gamma) => {
        c::rm_aerobasic_mach_from_impact_pressure_gamma_f32
    };
    (cas_from_mach) => {
        c::rm_aerobasic_cas_from_mach_f32
    };
    (mach_from_cas) => {
        c::rm_aerobasic_mach_from_cas_f32
    };
    (tas_from_mach) => {
        c::rm_aerobasic_tas_from_mach_f32
    };
    (mach_from_tas) => {
        c::rm_aerobasic_mach_from_tas_f32
    };
    (cas_from_tas) => {
        c::rm_aerobasic_cas_from_tas_f32
    };
    (tas_from_cas) => {
        c::rm_aerobasic_tas_from_cas_f32
    };
    (eas_from_mach) => {
        c::rm_aerobasic_eas_from_mach_f32
    };
    (eas_from_tas) => {
        c::rm_aerobasic_eas_from_tas_f32
    };
    (tas_from_eas) => {
        c::rm_aerobasic_tas_from_eas_f32
    };
    (eas_from_cas) => {
        c::rm_aerobasic_eas_from_cas_f32
    };
    (dynamic_pressure) => {
        c::rm_aerobasic_dynamic_pressure_f32
    };
    (dynamic_pressure_gamma) => {
        c::rm_aerobasic_dynamic_pressure_gamma_f32
    };
    (dynamic_pressure_from_tas) => {
        c::rm_aerobasic_dynamic_pressure_from_tas_f32
    };
    (compressibility_ratio) => {
        c::rm_aerobasic_compressibility_ratio_f32
    };
    (total_temperature) => {
        c::rm_aerobasic_total_temperature_f32
    };
    (static_temperature) => {
        c::rm_aerobasic_static_temperature_f32
    };
    (knots_to_ms) => {
        c::rm_aerobasic_knots_to_ms_f32
    };
    (feet_to_m) => {
        c::rm_aerobasic_feet_to_m_f32
    };
    (impact_pressure_at_altitude) => {
        c::rm_aerobasic_impact_pressure_at_altitude_f32
    };
    (cas_from_mach_at_altitude) => {
        c::rm_aerobasic_cas_from_mach_at_altitude_f32
    };
    (mach_from_cas_at_altitude) => {
        c::rm_aerobasic_mach_from_cas_at_altitude_f32
    };
    (tas_from_mach_at_altitude) => {
        c::rm_aerobasic_tas_from_mach_at_altitude_f32
    };
    (tas_from_cas_at_altitude) => {
        c::rm_aerobasic_tas_from_cas_at_altitude_f32
    };
    (cas_from_tas_at_altitude) => {
        c::rm_aerobasic_cas_from_tas_at_altitude_f32
    };
    (eas_from_cas_at_altitude) => {
        c::rm_aerobasic_eas_from_cas_at_altitude_f32
    };
    (dynamic_pressure_at_altitude) => {
        c::rm_aerobasic_dynamic_pressure_at_altitude_f32
    };
    (sutherland_viscosity) => {
        c::rm_aerobasic_sutherland_viscosity_f32
    };
    (kinematic_viscosity) => {
        c::rm_aerobasic_kinematic_viscosity_f32
    };
    (reynolds_number) => {
        c::rm_aerobasic_reynolds_number_f32
    };
    (reynolds_per_length) => {
        c::rm_aerobasic_reynolds_per_length_f32
    };
}

fn entries() -> Vec<Entry> {
    vec![
        entry!(a, impact_pressure, 2, [0.8, 26436.0]),
        entry!(a, impact_pressure_gamma, 3, [0.8, 26436.0, 1.4]),
        entry!(a, mach_from_impact_pressure, 2, [13861.4, 26436.0]),
        entry!(
            a,
            mach_from_impact_pressure_gamma,
            3,
            [13861.4, 26436.0, 1.4]
        ),
        entry!(a, cas_from_mach, 2, [0.8, 26436.0]),
        entry!(a, mach_from_cas, 2, [150.0, 26436.0]),
        entry!(a, tas_from_mach, 2, [0.8, 223.15]),
        entry!(a, mach_from_tas, 2, [240.0, 223.15]),
        entry!(a, cas_from_tas, 3, [240.0, 26436.0, 223.15]),
        entry!(a, tas_from_cas, 3, [150.0, 26436.0, 223.15]),
        entry!(a, eas_from_mach, 2, [0.8, 26436.0]),
        entry!(a, eas_from_tas, 2, [240.0, 0.4]),
        entry!(a, tas_from_eas, 2, [150.0, 0.4]),
        entry!(a, eas_from_cas, 2, [150.0, 26436.0]),
        entry!(a, dynamic_pressure, 2, [0.8, 26436.0]),
        entry!(a, dynamic_pressure_gamma, 3, [0.8, 26436.0, 1.4]),
        entry!(a, dynamic_pressure_from_tas, 2, [240.0, 0.4]),
        entry!(a, compressibility_ratio, 1, [0.8]),
        entry!(a, total_temperature, 3, [223.15, 0.8, 1.0]),
        entry!(a, static_temperature, 3, [251.7, 0.8, 1.0]),
        entry!(a, knots_to_ms, 1, [250.0]),
        entry!(a, feet_to_m, 1, [30000.0]),
        entry!(a, impact_pressure_at_altitude, 2, [0.8, 9000.0]),
        entry!(a, cas_from_mach_at_altitude, 2, [0.8, 9000.0]),
        entry!(a, mach_from_cas_at_altitude, 2, [150.0, 9000.0]),
        entry!(a, tas_from_mach_at_altitude, 2, [0.8, 9000.0]),
        entry!(a, tas_from_cas_at_altitude, 2, [150.0, 9000.0]),
        entry!(a, cas_from_tas_at_altitude, 2, [240.0, 9000.0]),
        entry!(a, eas_from_cas_at_altitude, 2, [150.0, 9000.0]),
        entry!(a, dynamic_pressure_at_altitude, 2, [0.8, 9000.0]),
        entry!(v, sutherland_viscosity, 4, [250.0, 1.716e-5, 273.15, 110.4]),
        entry!(v, kinematic_viscosity, 2, [1.5e-5, 0.4]),
        entry!(v, reynolds_number, 4, [0.4, 240.0, 2.0, 1.5e-5]),
        entry!(v, reynolds_per_length, 4, [0.8, 26436.0, 223.15, 1.5e-5]),
    ]
}

/// Given the fixture rows, when each C export runs, then it agrees with the mpmath value to 1e-12.
#[test]
fn c_exports_replay_the_fixture_rows() {
    let table = entries();
    let mut checked = 0;
    for l in include_str!("../../tests/fixtures/airspeed.tsv")
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let mut f = l.split('\t');
        let name = f.next().unwrap();
        let _ = f.next();
        let args: Vec<f64> = f
            .next()
            .unwrap()
            .split(',')
            .map(|a| a.parse().unwrap())
            .collect();
        let want: f64 = f.next().unwrap().parse().unwrap();
        let e = table.iter().find(|e| e.name == name).expect(name);
        let (code, got, d) = (e.c64)(&args);
        assert_eq!(code, 0, "{l}");
        assert_eq!(d, D::default(), "{l}");
        assert!(close(got, want, 1e-12), "{l}: got {got}");
        checked += 1;
    }
    assert!(checked > 1000);
}

/// Given a sample input, when the C export runs, then it equals the Rust core in f64 and f32.
#[test]
fn c_exports_equal_the_core() {
    let table = entries();
    assert_eq!(table.len(), 34);
    for e in &table {
        let (code, got, _) = (e.c64)(e.sample);
        assert_eq!(code, 0, "{}", e.name);
        assert_eq!(got, (e.core64)(e.sample).unwrap(), "{}", e.name);
        let (code, got, _) = (e.c32)(e.sample);
        assert_eq!(code, 0, "{}_f32", e.name);
        assert_eq!(
            got,
            (e.core32)(e.sample).unwrap().to_f64(),
            "{}_f32",
            e.name
        );
    }
}

/// Given a NaN first argument, when the C export runs, then it gives a code, a detail and no result.
#[test]
fn c_exports_reject_invalid_input() {
    for e in &entries() {
        let mut x = e.sample.to_vec();
        if let Some(first) = x.first_mut() {
            *first = f64::NAN;
        }
        let (code, out, d) = (e.c64)(&x);
        assert_ne!(code, 0, "{}", e.name);
        assert_eq!(d.code, code, "{}", e.name);
        assert_eq!(out, 0.0, "{}", e.name);
        let (code, _, d) = (e.c32)(&x);
        assert_ne!(code, 0, "{}_f32", e.name);
        assert_eq!(d.code, code, "{}_f32", e.name);
    }
    let (code, _, d) = f2(c::rm_aerobasic_impact_pressure, &[-1.0, 101_325.0]);
    assert_eq!(code, 256 + c::RM_AEROBASIC_INVALID_INPUT);
    assert_eq!(d.code, code);
    assert_eq!(d.field.first().copied(), Some(i8::try_from(b'm').unwrap()));
}

/// Given a null output pointer, when the C export runs, then it answers the null-pointer code.
#[test]
fn c_exports_reject_a_null_output() {
    // SAFETY: a null `out` is rejected before any write; detail is null (allowed).
    let code = unsafe {
        c::rm_aerobasic_impact_pressure(
            0.8,
            101_325.0,
            core::ptr::null_mut(),
            core::ptr::null_mut(),
        )
    };
    assert_eq!(code & 255, c::RM_AEROBASIC_NULL_POINTER);
}
