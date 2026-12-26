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
    assert_eq!(
        d.field.first().copied(),
        Some(core::ffi::c_char::from_ne_bytes([b'm']))
    );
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

/// Calls a 2-input `_u` and `_propagate` export in f64 and checks agreement with Rust.
fn check_u2(
    u_fn: unsafe extern "C" fn(
        c::uncertain::RmMeasured,
        c::uncertain::RmMeasured,
        *mut c::uncertain::Out<f64>,
        *mut D,
    ) -> i32,
    p_fn: unsafe extern "C" fn(
        *const f64,
        *const f64,
        *const f64,
        *mut c::uncertain::Out<f64>,
        *mut f64,
        *mut D,
    ) -> i32,
    v: [f64; 2],
    s: [f64; 2],
    want: ricemath_aero_basic::uncertain::Uncertain<f64>,
) {
    let blank = c::uncertain::Out {
        value: 0.0_f64,
        std_dev: 0.0,
        note: 0,
        reserved: 0,
    };
    let (mut ou, mut op, mut oc, mut d) = (blank, blank, blank, D::default());
    let mut g = [0.0_f64; 2];
    let m0 = c::uncertain::RmMeasured {
        value: v[0],
        std_dev: s[0],
    };
    let m1 = c::uncertain::RmMeasured {
        value: v[1],
        std_dev: s[1],
    };
    // SAFETY: local storage is live and disjoint.
    let cu = unsafe { u_fn(m0, m1, &raw mut ou, &raw mut d) };
    assert_eq!(cu, 0);
    assert_eq!(ou.value.to_bits(), want.value.to_bits());
    assert!(close(ou.std_dev, want.std_dev, 1e-12));
    // SAFETY: local arrays match N = 2.
    let cp = unsafe {
        p_fn(
            v.as_ptr(),
            s.as_ptr(),
            core::ptr::null(),
            &raw mut op,
            g.as_mut_ptr(),
            &raw mut d,
        )
    };
    assert_eq!(cp, 0);
    assert_eq!(op.value.to_bits(), want.value.to_bits());
    assert!(close(op.std_dev, want.std_dev, 1e-12));
    let corr = [1.0_f64, 0.5, 0.5, 1.0];
    // SAFETY: local arrays match N = 2, corr is 2x2.
    let cc = unsafe {
        p_fn(
            v.as_ptr(),
            s.as_ptr(),
            corr.as_ptr(),
            &raw mut oc,
            core::ptr::null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(cc, 0);
    let var = g[0] * g[0] * s[0] * s[0]
        + g[1] * g[1] * s[1] * s[1]
        + 2.0 * 0.5 * g[0] * g[1] * s[0] * s[1];
    assert!(close(oc.std_dev, var.sqrt(), 1e-12));
}

/// Calls a 3-input `_u` and `_propagate` export in f64 and checks agreement with Rust.
fn check_u3(
    u_fn: unsafe extern "C" fn(
        c::uncertain::RmMeasured,
        c::uncertain::RmMeasured,
        c::uncertain::RmMeasured,
        *mut c::uncertain::Out<f64>,
        *mut D,
    ) -> i32,
    p_fn: unsafe extern "C" fn(
        *const f64,
        *const f64,
        *const f64,
        *mut c::uncertain::Out<f64>,
        *mut f64,
        *mut D,
    ) -> i32,
    v: [f64; 3],
    s: [f64; 3],
    want: ricemath_aero_basic::uncertain::Uncertain<f64>,
) {
    let blank = c::uncertain::Out {
        value: 0.0_f64,
        std_dev: 0.0,
        note: 0,
        reserved: 0,
    };
    let (mut ou, mut op, mut d) = (blank, blank, D::default());
    let mut g = [0.0_f64; 3];
    let [v0, v1, v2] = v;
    let [s0, s1, s2] = s;
    let mk = |value, std_dev| c::uncertain::RmMeasured { value, std_dev };
    // SAFETY: local storage is live and disjoint.
    let cu = unsafe { u_fn(mk(v0, s0), mk(v1, s1), mk(v2, s2), &raw mut ou, &raw mut d) };
    assert_eq!(cu, 0);
    assert_eq!(ou.value.to_bits(), want.value.to_bits());
    assert!(close(ou.std_dev, want.std_dev, 1e-12));
    // SAFETY: local arrays match N = 3.
    let cp = unsafe {
        p_fn(
            v.as_ptr(),
            s.as_ptr(),
            core::ptr::null(),
            &raw mut op,
            g.as_mut_ptr(),
            &raw mut d,
        )
    };
    assert_eq!(cp, 0);
    assert_eq!(op.value.to_bits(), want.value.to_bits());
    assert!(close(op.std_dev, want.std_dev, 1e-12));
}

/// Given the four uncertain airspeed functions, when `_u` and `_propagate` run in f64,
/// then values and standard deviations agree with the Rust `_u` functions.
#[test]
fn c_uncertain_airspeed_f64_agrees_with_rust() {
    use c::uncertain::exports::*;
    use c::uncertain::measured::*;
    use ricemath_aero_basic::uncertain::Measured;
    let m = |v: f64, s: f64| Measured::new(v, s).unwrap();
    for (qc, p) in [(5000.0, 26436.0), (13861.45, 26436.0), (60000.0, 30000.0)] {
        let want = a::mach_from_impact_pressure_u(m(qc, 30.0), m(p, 40.0)).unwrap();
        check_u2(
            rm_aero_basic_mach_from_impact_pressure_u,
            rm_aerobasic_mach_from_impact_pressure_propagate,
            [qc, p],
            [30.0, 40.0],
            want,
        );
    }
    for (mach, p) in [(0.8, 26436.0), (1.5, 30000.0), (2.5, 20000.0)] {
        let want = a::cas_from_mach_u(m(mach, 0.01), m(p, 50.0)).unwrap();
        check_u2(
            rm_aero_basic_cas_from_mach_u,
            rm_aerobasic_cas_from_mach_propagate,
            [mach, p],
            [0.01, 50.0],
            want,
        );
    }
    let want = a::tas_from_cas_u(m(150.0, 1.0), m(26436.0, 100.0), m(223.15, 1.0)).unwrap();
    check_u3(
        rm_aero_basic_tas_from_cas_u,
        rm_aerobasic_tas_from_cas_propagate,
        [150.0, 26436.0, 223.15],
        [1.0, 100.0, 1.0],
        want,
    );
    let want = a::total_temperature_u(m(223.15, 0.5), m(0.8, 0.01), m(0.9, 0.02)).unwrap();
    check_u3(
        rm_aero_basic_total_temperature_u,
        rm_aerobasic_total_temperature_propagate,
        [223.15, 0.8, 0.9],
        [0.5, 0.01, 0.02],
        want,
    );
}

/// Given the four uncertain airspeed functions in f32, when called, then they agree with Rust.
#[test]
fn c_uncertain_airspeed_f32() {
    use c::uncertain::measured::*;
    use c::uncertain::{Out, RmMeasuredF32};
    use ricemath_aero_basic::uncertain::Measured;
    let m32 = |v: f32, s: f32| Measured::new(v, s).unwrap();
    let r32 = |v: f32, s: f32| RmMeasuredF32 {
        value: v,
        std_dev: s,
    };
    let mut o32 = Out {
        value: 0.0_f32,
        std_dev: 0.0,
        note: 0,
        reserved: 0,
    };
    let mut d = D::default();

    let w1 = a::mach_from_impact_pressure_u(m32(13861.45, 30.0), m32(26436.0, 40.0)).unwrap();
    // SAFETY: local storage is live.
    let rc = unsafe {
        rm_aero_basic_mach_from_impact_pressure_f32_u(
            r32(13861.45, 30.0),
            r32(26436.0, 40.0),
            &raw mut o32,
            &raw mut d,
        )
    };
    assert_eq!(rc, 0);
    assert_eq!(o32.value.to_bits(), w1.value.to_bits());

    let w2 = a::cas_from_mach_u(m32(0.8, 0.01), m32(26436.0, 50.0)).unwrap();
    // SAFETY: local storage is live.
    let rc = unsafe {
        rm_aero_basic_cas_from_mach_f32_u(
            r32(0.8, 0.01),
            r32(26436.0, 50.0),
            &raw mut o32,
            &raw mut d,
        )
    };
    assert_eq!(rc, 0);
    assert_eq!(o32.value.to_bits(), w2.value.to_bits());

    let w3 = a::tas_from_cas_u(m32(150.0, 1.0), m32(26436.0, 100.0), m32(223.15, 1.0)).unwrap();
    // SAFETY: local storage is live.
    let rc = unsafe {
        rm_aero_basic_tas_from_cas_f32_u(
            r32(150.0, 1.0),
            r32(26436.0, 100.0),
            r32(223.15, 1.0),
            &raw mut o32,
            &raw mut d,
        )
    };
    assert_eq!(rc, 0);
    assert_eq!(o32.value.to_bits(), w3.value.to_bits());

    let w4 = a::total_temperature_u(m32(223.15, 0.5), m32(0.8, 0.01), m32(0.9, 0.02)).unwrap();
    // SAFETY: local storage is live.
    let rc = unsafe {
        rm_aero_basic_total_temperature_f32_u(
            r32(223.15, 0.5),
            r32(0.8, 0.01),
            r32(0.9, 0.02),
            &raw mut o32,
            &raw mut d,
        )
    };
    assert_eq!(rc, 0);
    assert_eq!(o32.value.to_bits(), w4.value.to_bits());
}

/// Given invalid inputs, when the uncertain airspeed exports run, then they return error codes.
#[test]
fn c_uncertain_airspeed_errors() {
    use c::uncertain::exports::*;
    use c::uncertain::measured::*;
    use c::uncertain::{
        Out, RM_AERO_BASIC_BAD_CORRELATION, RM_AERO_BASIC_BAD_STD_DEV, RM_AERO_BASIC_UNAVAILABLE,
        RmMeasured,
    };
    let r64 = |v: f64, s: f64| RmMeasured {
        value: v,
        std_dev: s,
    };
    let mut o64 = Out {
        value: 0.0_f64,
        std_dev: 0.0,
        note: 0,
        reserved: 0,
    };
    let mut d = D::default();

    // SAFETY: local storage is live.
    let c1 = unsafe {
        rm_aero_basic_mach_from_impact_pressure_u(
            r64(-1.0, 1.0),
            r64(26436.0, 1.0),
            &raw mut o64,
            &raw mut d,
        )
    };
    assert_eq!(c1 & 255, c::RM_AEROBASIC_INVALID_INPUT);
    // SAFETY: local storage is live.
    let c2 = unsafe {
        rm_aero_basic_cas_from_mach_u(r64(0.8, -0.01), r64(26436.0, 1.0), &raw mut o64, &raw mut d)
    };
    assert_eq!(c2 & 255, RM_AERO_BASIC_BAD_STD_DEV);
    // SAFETY: local storage is live.
    let c3 = unsafe {
        rm_aero_basic_mach_from_impact_pressure_u(
            r64(0.0, 1.0),
            r64(26436.0, 1.0),
            &raw mut o64,
            &raw mut d,
        )
    };
    assert_eq!(c3 & 255, RM_AERO_BASIC_UNAVAILABLE);
    let (v, s, bad_corr) = (
        [223.15, 0.8, 0.9],
        [0.5, 0.01, 0.02],
        [1.0, 2.0, 0.0, 2.0, 1.0, 0.0, 0.0, 0.0, 1.0],
    );
    // SAFETY: local arrays match N = 3.
    let c4 = unsafe {
        rm_aerobasic_total_temperature_propagate(
            v.as_ptr(),
            s.as_ptr(),
            bad_corr.as_ptr(),
            &raw mut o64,
            core::ptr::null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(c4 & 255, RM_AERO_BASIC_BAD_CORRELATION);
}
