//! Given the optional header and the measured `_u` exports, when the C boundary is called, then
//! the results, notes, failures, threads and header agree with the plain and propagate calls.
#![cfg(test)]

use core::ptr::{null, null_mut};
use ricemath_aero_basic as aero;
use ricemath_aero_basic_capi::RmAerobasicErrorDetail;
use ricemath_aero_basic_capi::uncertain::exports::*;
use ricemath_aero_basic_capi::uncertain::measured::*;
use ricemath_aero_basic_capi::uncertain::{Out, RmMeasured, RmMeasuredF32};

const BLANK: Out<f64> = Out {
    value: -7.0,
    std_dev: -7.0,
    note: 0xdead,
    reserved: 0,
};
const BLANK32: Out<f32> = Out {
    value: -7.0,
    std_dev: -7.0,
    note: 0xdead,
    reserved: 0,
};
const UNAVAILABLE: i32 = ricemath_aero_basic_capi::uncertain::RM_AERO_BASIC_UNAVAILABLE;

fn list(s: &str) -> Vec<f64> {
    s.split(',').map(|v| v.parse().unwrap()).collect()
}
fn mm(v: &[f64], s: &[f64], i: usize) -> RmMeasured {
    RmMeasured {
        value: v.get(i).copied().unwrap_or(0.0),
        std_dev: s.get(i).copied().unwrap_or(0.0),
    }
}
fn bits(o: &[Out<f64>]) -> Vec<[u64; 3]> {
    o.iter()
        .map(|x| [x.value.to_bits(), x.std_dev.to_bits(), u64::from(x.note)])
        .collect()
}

/// Calls the `_u` export of a reference row; gives the code and the plain nominal (NaN if several).
fn call_u(name: &str, v: &[f64], s: &[f64], out: &mut [Out<f64>; 4]) -> (i32, f64) {
    use aero::thwaites as t;
    let mut d = RmAerobasicErrorDetail::default();
    let o = out.as_mut_ptr();
    let dp = &raw mut d;
    let (a, b, c) = (mm(v, s, 0), mm(v, s, 1), mm(v, s, 2));
    // SAFETY: every call passes valid output storage and writable detail storage.
    unsafe {
        match name {
            "thwaites_l_cb" => (
                rm_aero_basic_thwaites_l_cb_u(a, o, dp),
                t::thwaites_l_cb(v[0]).unwrap(),
            ),
            "thwaites_h_cb" => (
                rm_aero_basic_thwaites_h_cb_u(a, o, dp),
                t::thwaites_h_cb(v[0]).unwrap(),
            ),
            "kp_delta_star_ratio" => (
                rm_aero_basic_kp_delta_star_ratio_u(a, o, dp),
                t::kp_delta_star_ratio(v[0]).unwrap(),
            ),
            "kp_theta_ratio" => (
                rm_aero_basic_kp_theta_ratio_u(a, o, dp),
                t::kp_theta_ratio(v[0]).unwrap(),
            ),
            "kp_wall_shear_parameter" => (
                rm_aero_basic_kp_wall_shear_parameter_u(a, o, dp),
                t::kp_wall_shear_parameter(v[0]).unwrap(),
            ),
            "head_h1_cb" => (
                rm_aero_basic_head_h1_cb_u(a, o, dp),
                t::head_h1_cb(v[0]).unwrap(),
            ),
            "head_entrainment_f_cb" => (
                rm_aero_basic_head_entrainment_f_cb_u(a, o, dp),
                t::head_entrainment_f_cb(v[0]).unwrap(),
            ),
            "ludwieg_tillmann_cf" => (
                rm_aero_basic_ludwieg_tillmann_cf_u(a, b, o, dp),
                t::ludwieg_tillmann_cf(v[0], v[1]).unwrap(),
            ),
            "thwaites_lambda" => (
                rm_aero_basic_thwaites_lambda_u(a, b, c, o, dp),
                t::thwaites_lambda(v[0], v[1], v[2]).unwrap(),
            ),
            "naca6_mean_line_g_h" => (
                rm_aero_basic_naca6_mean_line_g_h_u(a, o, dp),
                f64::NAN,
            ),
            "naca6_mean_line" => (rm_aero_basic_naca6_mean_line_u(a, b, c, o, dp), f64::NAN),
            "thin_naca4" => (rm_aero_basic_thin_naca4_u(a, b, c, o, dp), f64::NAN),
            n if n.starts_with("thin_naca4_fourier:") => {
                let order: u32 = n.rsplit(':').next().unwrap().parse().unwrap();
                (
                    rm_aero_basic_thin_naca4_fourier_u(a, b, order, o, dp),
                    aero::thin_naca4_fourier(v[0], v[1], order).unwrap(),
                )
            }
            other => panic!("unknown reference function {other}"),
        }
    }
}

/// Plain nominal of output `k` for the functions with several outputs.
fn plain_k(name: &str, v: &[f64], k: usize) -> f64 {
    match name {
        "naca6_mean_line_g_h" => aero::naca6::naca6_mean_line_g_h(v[0]).unwrap()[k],
        "naca6_mean_line" => aero::naca6::naca6_mean_line(v[0], v[1], v[2]).unwrap()[k],
        "thin_naca4" => aero::thin_naca4(v[0], v[1], v[2]).unwrap()[k],
        other => panic!("no plain reference for {other}"),
    }
}

/// Given the reference rows, when the measured export runs, then the nominal bits equal the plain
/// result and the standard deviation agrees with the reference.
#[test]
fn replay_reference_rows() {
    let text = include_str!("../../tests/data/uncertain_reference.tsv");
    let mut rows = 0;
    for line in text.lines() {
        let c: Vec<&str> = line.split('\t').collect();
        let (name, k) = (c[0], c[1].parse::<usize>().unwrap());
        let (v, s, want_sd) = (list(c[2]), list(c[3]), c[5].parse::<f64>().unwrap());
        let mut out = [BLANK; 4];
        let (code, plain) = call_u(name, &v, &s, &mut out);
        assert_eq!(code, 0, "{name}");
        let nominal = if plain.is_nan() {
            plain_k(name, &v, k)
        } else {
            plain
        };
        assert_eq!(out[k].value.to_bits(), nominal.to_bits(), "{name} bits");
        let tol = 1e-9 * want_sd.abs().max(1e-12);
        assert!((out[k].std_dev - want_sd).abs() <= tol, "{name} sd");
        rows += 1;
    }
    assert!(rows > 20, "{rows} rows");
}

/// Given the same inputs, when `naca4_surface` runs as measured and as propagate call, then every
/// value, deviation and note is bit-equal, in single and double precision.
#[test]
fn measured_equals_propagate() {
    let (v, s) = ([0.04, 0.4, 0.12, 0.3], [0.001, 0.002, 0.003, 0.004]);
    let mut d = RmAerobasicErrorDetail::default();
    let (mut a, mut b) = ([BLANK; 4], [BLANK; 4]);
    // SAFETY: valid pointers of the documented counts.
    let (ca, cb) = unsafe {
        (
            rm_aero_basic_naca4_surface_u(
                mm(&v, &s, 0),
                mm(&v, &s, 1),
                mm(&v, &s, 2),
                mm(&v, &s, 3),
                0,
                a.as_mut_ptr(),
                &raw mut d,
            ),
            rm_aerobasic_naca4_surface_propagate(
                v.as_ptr(),
                s.as_ptr(),
                null(),
                0,
                b.as_mut_ptr(),
                null_mut(),
                &raw mut d,
            ),
        )
    };
    assert_eq!((ca, cb), (0, 0));
    assert_eq!(bits(&a), bits(&b));
    let vf = v.map(|x| x as f32);
    let sf = s.map(|x| x as f32);
    let m32 = |i: usize| RmMeasuredF32 {
        value: vf[i],
        std_dev: sf[i],
    };
    let (mut a, mut b) = ([BLANK32; 4], [BLANK32; 4]);
    // SAFETY: valid pointers of the documented counts.
    let (ca, cb) = unsafe {
        (
            rm_aero_basic_naca4_surface_f32_u(
                m32(0),
                m32(1),
                m32(2),
                m32(3),
                0,
                a.as_mut_ptr(),
                &raw mut d,
            ),
            rm_aerobasic_naca4_surface_propagate_f32(
                vf.as_ptr(),
                sf.as_ptr(),
                null(),
                0,
                b.as_mut_ptr(),
                null_mut(),
                &raw mut d,
            ),
        )
    };
    assert_eq!((ca, cb), (0, 0));
    for (x, y) in a.iter().zip(&b) {
        assert_eq!(x.value.to_bits(), y.value.to_bits());
        assert_eq!(x.std_dev.to_bits(), y.std_dev.to_bits());
        assert_eq!(x.note, y.note);
    }
}

/// Given zero standard deviations, when a measured call runs, then every deviation is zero; with
/// one uncertain input only that input contributes.
#[test]
fn exact_inputs_have_zero_deviation() {
    let v = [0.04, 0.4, 0.12, 0.3];
    let mut d = RmAerobasicErrorDetail::default();
    let mut run = |s: [f64; 4]| {
        let mut out = [BLANK; 4];
        // SAFETY: valid pointers of the documented counts.
        let code = unsafe {
            rm_aero_basic_naca4_surface_u(
                mm(&v, &s, 0),
                mm(&v, &s, 1),
                mm(&v, &s, 2),
                mm(&v, &s, 3),
                1,
                out.as_mut_ptr(),
                &raw mut d,
            )
        };
        assert_eq!(code, 0);
        out
    };
    assert!(
        run([0.0; 4])
            .iter()
            .all(|o| o.std_dev == 0.0 && o.note == 0)
    );
    assert!(
        run([0.0, 0.0, 0.0, 0.01])
            .iter()
            .any(|o| o.std_dev > 0.0)
    );
}

/// Given a value near a limit, a partial jump and a full jump, when the call runs, then the note
/// kinds and positions follow the header and only unavailable outputs hold NaN.
#[test]
fn notes_and_jumps() {
    let mut d = RmAerobasicErrorDetail::default();
    let mut one = [BLANK; 1];
    let m = RmMeasured {
        value: 0.099,
        std_dev: 0.004,
    };
    // SAFETY: valid pointers of the documented counts.
    let code = unsafe { rm_aero_basic_thwaites_h_cb_u(m, one.as_mut_ptr(), &raw mut d) };
    assert_eq!((code, one[0].note), (0, 1 | (1 << 8)));
    // SAFETY: the note text is static and zero terminated.
    let text = unsafe {
        std::ffi::CStr::from_ptr(ricemath_aero_basic_capi::uncertain::rm_aero_basic_note_text(
            one[0].note,
        ))
    };
    assert!(text.to_str().unwrap().contains("input 1"));
    let (v, s) = ([0.8, 0.4, 0.8], [0.0, 0.0, 0.01]);
    let mut out = [BLANK; 4];
    let (code, _) = call_u("naca6_mean_line", &v, &s, &mut out);
    assert_eq!(code, 0);
    assert!(out[0].std_dev.is_finite() && out[0].note & 0xff != 2);
    assert!(out[1].value.is_nan() && out[1].std_dev.is_nan());
    assert_eq!((out[1].note & 0xff, (out[1].note >> 16) & 0xff), (2, 3));
    // A full jump leaves no output: the call fails and writes nothing.
    let jump = RmMeasured {
        value: 1.6,
        std_dev: 0.05,
    };
    let mut one = [BLANK; 1];
    // SAFETY: valid pointers of the documented counts.
    let code = unsafe { rm_aero_basic_head_h1_cb_u(jump, one.as_mut_ptr(), &raw mut d) };
    assert_eq!(code, UNAVAILABLE);
    assert_eq!(bits(&one), bits(&[BLANK]));
}

/// Given bad pointers, deviations and nominal values, when the call fails, then the code names the
/// reason and position, the detail names `std_dev` where it applies, and no output changes.
#[test]
fn failures_leave_outputs_alone() {
    let mut d = RmAerobasicErrorDetail::default();
    let at = |value: f64, std_dev: f64| RmMeasured { value, std_dev };
    let (ok, p, x) = (at(0.04, 0.001), at(0.4, 0.001), at(0.3, 0.001));
    let mut out = [BLANK; 2];
    // SAFETY: valid pointers except the null `out`, which the call rejects.
    let code = unsafe { rm_aero_basic_naca4_camber_u(ok, p, x, null_mut(), &raw mut d) };
    assert_eq!(code, 5 + 256 * 4);
    for bad in [-1.0, f64::INFINITY, f64::NAN] {
        // SAFETY: valid pointers of the documented counts.
        let code = unsafe {
            rm_aero_basic_naca4_camber_u(ok, at(0.4, bad), x, out.as_mut_ptr(), &raw mut d)
        };
        assert_eq!(code, 8 + 256 * 2);
        let field: String = d
            .field
            .iter()
            .take_while(|c| **c != 0)
            .map(|c| *c as u8 as char)
            .collect();
        assert_eq!(field, "std_dev");
        assert_eq!(bits(&out), bits(&[BLANK; 2]));
    }
    for bad in [f64::NAN, f64::INFINITY, 2.0, -0.1] {
        // SAFETY: valid pointers of the documented counts.
        let code = unsafe {
            rm_aero_basic_naca4_camber_u(at(bad, 0.001), p, x, out.as_mut_ptr(), null_mut())
        };
        assert_ne!(code, 0, "{bad}");
        assert_eq!(bits(&out), bits(&[BLANK; 2]));
    }
    // A null detail pointer is allowed.
    // SAFETY: valid pointers of the documented counts.
    let code = unsafe { rm_aero_basic_naca4_camber_u(ok, p, x, out.as_mut_ptr(), null_mut()) };
    assert_eq!(code, 0);
}

type Both = (Vec<[u64; 3]>, [(u32, u32, u32); 2]);

fn both(seed: f64) -> Both {
    let m = |v: f64| RmMeasured {
        value: v,
        std_dev: 0.002,
    };
    let mf = |v: f64| RmMeasuredF32 {
        value: v as f32,
        std_dev: 0.002,
    };
    let (mut a, mut b) = ([BLANK; 2], [BLANK32; 2]);
    let mut d = RmAerobasicErrorDetail::default();
    // SAFETY: valid pointers of the documented counts.
    let c = unsafe {
        (
            rm_aero_basic_naca4_camber_u(m(0.02 + seed), m(0.4), m(0.3), a.as_mut_ptr(), &raw mut d),
            rm_aero_basic_naca4_camber_f32_u(
                mf(0.02 + seed),
                mf(0.4),
                mf(0.3),
                b.as_mut_ptr(),
                &raw mut d,
            ),
        )
    };
    assert_eq!(c, (0, 0));
    (
        bits(&a),
        b.map(|o| (o.value.to_bits(), o.std_dev.to_bits(), o.note)),
    )
}

/// Given four threads using both call forms, when they run together, then each result equals the
/// serial result.
#[test]
fn four_threads_agree() {
    let serial: Vec<Both> = (0..4).map(|i| both(f64::from(i) * 0.01)).collect();
    let threads: Vec<_> = (0..4)
        .map(|i| {
            std::thread::spawn(move || {
                (0..200)
                    .map(|_| both(f64::from(i) * 0.01))
                    .last()
                    .unwrap()
            })
        })
        .collect();
    for (t, s) in threads.into_iter().zip(&serial) {
        assert_eq!(&t.join().unwrap(), s);
    }
}

/// Given the header and the source, when the declarations are read, then each `_u` declaration is
/// an exported function, none is in the plain header, and the f32 twins exist.
#[test]
fn header_covers_every_measured_export() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let header =
        std::fs::read_to_string(root.join("include/ricemath_aero_basic_uncertain.h")).unwrap();
    let plain = std::fs::read_to_string(root.join("include/ricemath_aerobasic.h")).unwrap();
    let src = std::fs::read_to_string(root.join("src/uncertain/measured.rs")).unwrap();
    assert!(header.contains("MUST inspect the note"));
    let mut n = 0;
    for line in header
        .lines()
        .filter(|l| l.starts_with("int32_t rm_aero_basic_") && l.contains("_u("))
    {
        let name = line["int32_t ".len()..].split('(').next().unwrap();
        assert!(name.ends_with("_u"), "{name}");
        let stem = name
            .trim_start_matches("rm_aero_basic_")
            .trim_end_matches("_u")
            .trim_end_matches("_f32");
        assert!(src.contains(&format!("rm_aero_basic_{stem}_u")), "{name}");
        assert!(src.contains(&format!("rm_aero_basic_{stem}_f32_u")), "{name}");
        assert!(!plain.contains(name), "{name} in the plain header");
        assert!(line.ends_with("RmAerobasicErrorDetail *detail);"), "{name}");
        n += 1;
    }
    assert_eq!(n, 52);
}

/// Given the header, when a C99 program with four threads links the library, then it passes.
#[test]
fn c99_four_threads() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let lib = root.join("../target/debug/libricemath_aero_basic_capi.a");
    if !lib.exists() {
        let status = std::process::Command::new(env!("CARGO"))
            .args(["build", "--offline", "--lib"])
            .current_dir(root)
            .status()
            .unwrap();
        assert!(status.success());
    }
    let dir = std::env::temp_dir().join(format!("rm_measured_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let bin = dir.join("measured");
    let out = std::process::Command::new("cc")
        .args([
            "-std=c99",
            "-D_POSIX_C_SOURCE=200809L",
            "-Wall",
            "-Werror",
            "-I",
        ])
        .arg(root.join("include"))
        .arg(root.join("tests/measured.c"))
        .arg(&lib)
        .args(["-lpthread", "-ldl", "-lm", "-o"])
        .arg(&bin)
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let run = std::process::Command::new(&bin).output().unwrap();
    assert!(
        run.status.success(),
        "{}",
        String::from_utf8_lossy(&run.stdout)
    );
}
