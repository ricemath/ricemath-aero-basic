//! Given the optional uncertainty header and exports, when the C boundary propagates, then the
//! results, notes, failures and header agree with the Rust implementation.
#![cfg(test)]

use core::mem::{offset_of, size_of};
use core::ptr::{null, null_mut};
use ricemath_aero_basic as aero;
use ricemath_aero_basic_capi::RmAerobasicErrorDetail;
use ricemath_aero_basic_capi::uncertain::exports::*;
use ricemath_aero_basic_capi::uncertain::{Out, RmMeasured, RmMeasuredF32};

mod tool_present;
use tool_present::tool_present;

const BLANK: Out<f64> = Out {
    value: -7.0,
    std_dev: -7.0,
    note: 0xdead,
    reserved: 0,
};

fn list(s: &str) -> Vec<f64> {
    s.split(',').map(|v| v.parse().unwrap()).collect()
}

/// Given the frozen measured types, when the layout is read, then sizes and offsets are fixed.
#[test]
fn frozen_layouts() {
    assert_eq!(
        (size_of::<RmMeasured>(), offset_of!(RmMeasured, std_dev)),
        (16, 8)
    );
    assert_eq!(
        (
            size_of::<RmMeasuredF32>(),
            offset_of!(RmMeasuredF32, std_dev)
        ),
        (8, 4)
    );
    assert_eq!(
        (size_of::<Out<f64>>(), offset_of!(Out<f64>, note)),
        (24, 16)
    );
    assert_eq!(
        (size_of::<Out<f64>>(), offset_of!(Out<f64>, reserved)),
        (24, 20)
    );
    assert_eq!((size_of::<Out<f32>>(), offset_of!(Out<f32>, note)), (16, 8));
    assert_eq!(offset_of!(Out<f32>, std_dev), 4);
}

/// Given a second header with the same guards, when both orders compile in C99 and C++, then the
/// frozen sizes and offsets hold.
#[test]
fn both_include_orders_compile() {
    let dir = std::env::temp_dir().join(format!("rm_uncertain_{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let other = "#ifndef RM_MEASURED_TYPES_DEFINED\n#define RM_MEASURED_TYPES_DEFINED\n\
typedef struct { double value; double std_dev; } rm_measured;\n\
typedef struct { float value; float std_dev; } rm_measured_f32;\n#endif\n\
#ifndef RM_MEASURED_OUT_TYPES_DEFINED\n#define RM_MEASURED_OUT_TYPES_DEFINED\n\
typedef struct { double value; double std_dev; unsigned note; unsigned reserved; } rm_measured_out;\n\
typedef struct { float value; float std_dev; unsigned note; unsigned reserved; } rm_measured_out_f32;\n#endif\n";
    std::fs::write(dir.join("other.h"), other).unwrap();
    let body = "#include <stddef.h>\n\
int main(void) {\n\
  static_assert_dummy:;\n\
  typedef char a1[sizeof(rm_measured) == 16 ? 1 : -1];\n\
  typedef char a2[sizeof(rm_measured_f32) == 8 ? 1 : -1];\n\
  typedef char a3[sizeof(rm_measured_out) == 24 ? 1 : -1];\n\
  typedef char a4[sizeof(rm_measured_out_f32) == 16 ? 1 : -1];\n\
  typedef char a5[offsetof(rm_measured_out, note) == 16 ? 1 : -1];\n\
  typedef char a6[offsetof(rm_measured_out_f32, note) == 8 ? 1 : -1];\n\
  typedef char a7[offsetof(rm_measured, std_dev) == 8 ? 1 : -1];\n\
  typedef char a8[offsetof(rm_measured_f32, std_dev) == 4 ? 1 : -1];\n\
  return 0;\n}\n";
    let inc = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("include");
    for (order, first, second) in [
        (0, "other.h", "ricemath_aero_basic_uncertain.h"),
        (1, "ricemath_aero_basic_uncertain.h", "other.h"),
    ] {
        for (cc, std, ext) in [("cc", "-std=c99", "c"), ("c++", "-std=c++11", "cpp")] {
            if !tool_present(cc, "--version") {
                continue;
            }
            let src = dir.join(format!("t{order}.{ext}"));
            let text = format!(
                "#include \"{first}\"\n#include \"{second}\"\n{}",
                body.replace("  static_assert_dummy:;\n", "")
            );
            std::fs::write(&src, text).unwrap();
            let out = std::process::Command::new(cc)
                .args([std, "-Wno-unused-local-typedefs", "-fsyntax-only", "-I"])
                .arg(&inc)
                .arg("-I")
                .arg(&dir)
                .arg(&src)
                .output()
                .unwrap();
            assert!(
                out.status.success(),
                "{cc} order {order}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
        }
    }
}

type Row = (i32, f64, usize);

/// Calls the C export of a reference row and gives the code, the Rust nominal and the input count.
fn call_row(
    name: &str,
    k: usize,
    v: &[f64],
    s: &[f64],
    out: &mut [Out<f64>; 4],
    g: &mut [f64; 16],
) -> Row {
    use aero::naca6::{naca6_mean_line, naca6_mean_line_g_h};
    use aero::thwaites as t;
    let mut d = RmAerobasicErrorDetail::default();
    macro_rules! go {
        ($f:ident $(, $extra:expr)?) => {
            // SAFETY: the arrays are valid for the input count, the outputs hold four entries.
            unsafe { $f(v.as_ptr(), s.as_ptr(), null(), $($extra,)? out.as_mut_ptr(), g.as_mut_ptr(), &raw mut d) }
        };
    }
    match name {
        "thwaites_l_cb" => (
            go!(rm_aerobasic_thwaites_l_cb_propagate),
            t::thwaites_l_cb(v[0]).unwrap(),
            1,
        ),
        "thwaites_h_cb" => (
            go!(rm_aerobasic_thwaites_h_cb_propagate),
            t::thwaites_h_cb(v[0]).unwrap(),
            1,
        ),
        "kp_delta_star_ratio" => (
            go!(rm_aerobasic_kp_delta_star_ratio_propagate),
            t::kp_delta_star_ratio(v[0]).unwrap(),
            1,
        ),
        "kp_theta_ratio" => (
            go!(rm_aerobasic_kp_theta_ratio_propagate),
            t::kp_theta_ratio(v[0]).unwrap(),
            1,
        ),
        "kp_wall_shear_parameter" => (
            go!(rm_aerobasic_kp_wall_shear_parameter_propagate),
            t::kp_wall_shear_parameter(v[0]).unwrap(),
            1,
        ),
        "head_h1_cb" => (
            go!(rm_aerobasic_head_h1_cb_propagate),
            t::head_h1_cb(v[0]).unwrap(),
            1,
        ),
        "head_entrainment_f_cb" => (
            go!(rm_aerobasic_head_entrainment_f_cb_propagate),
            t::head_entrainment_f_cb(v[0]).unwrap(),
            1,
        ),
        "ludwieg_tillmann_cf" => (
            go!(rm_aerobasic_ludwieg_tillmann_cf_propagate),
            t::ludwieg_tillmann_cf(v[0], v[1]).unwrap(),
            2,
        ),
        "thwaites_lambda" => (
            go!(rm_aerobasic_thwaites_lambda_propagate),
            t::thwaites_lambda(v[0], v[1], v[2]).unwrap(),
            3,
        ),
        "naca6_mean_line_g_h" => (
            go!(rm_aerobasic_naca6_mean_line_g_h_propagate),
            naca6_mean_line_g_h(v[0]).unwrap()[k],
            1,
        ),
        "naca6_mean_line" => (
            go!(rm_aerobasic_naca6_mean_line_propagate),
            naca6_mean_line(v[0], v[1], v[2]).unwrap()[k],
            3,
        ),
        "thin_naca4" => (
            go!(rm_aerobasic_thin_naca4_propagate),
            aero::thin_naca4(v[0], v[1], v[2]).unwrap()[k],
            3,
        ),
        n if n.starts_with("thin_naca4_fourier:") => {
            let order: u32 = n.rsplit(':').next().unwrap().parse().unwrap();
            (
                go!(rm_aerobasic_thin_naca4_fourier_propagate, order),
                aero::thin_naca4_fourier(v[0], v[1], order).unwrap(),
                2,
            )
        }
        other => panic!("unknown reference function {other}"),
    }
}

/// Given the reference rows, when the C export runs, then the nominal bits equal Rust and the
/// gradient and deviation agree with the reference.
#[test]
fn replay_reference_rows() {
    let text = include_str!("../../tests/data/uncertain_reference.tsv");
    let mut rows = 0;
    for line in text.lines() {
        let c: Vec<&str> = line.split('\t').collect();
        let (name, k) = (c[0], c[1].parse::<usize>().unwrap());
        let (v, s, want_g, want_sd) = (
            list(c[2]),
            list(c[3]),
            list(c[4]),
            c[5].parse::<f64>().unwrap(),
        );
        let (mut out, mut g) = ([BLANK; 4], [f64::NAN; 16]);
        let (code, nominal, n) = call_row(name, k, &v, &s, &mut out, &mut g);
        assert_eq!(code, 0, "{name}");
        assert_eq!(
            out[k].value.to_bits(),
            nominal.to_bits(),
            "{name} nominal bits"
        );
        let tol = |w: f64| 1e-9 * w.abs().max(1e-12);
        assert!(
            (out[k].std_dev - want_sd).abs() <= tol(want_sd),
            "{name} sd {} vs {want_sd}",
            out[k].std_dev
        );
        for (j, w) in want_g.iter().enumerate() {
            let got = g[k * n + j];
            assert!((got - w).abs() <= tol(*w), "{name} grad {j}: {got} vs {w}");
        }
        rows += 1;
    }
    assert!(rows > 20, "{rows} rows");
}

/// Given independent, correlated and exact inputs, when `naca4_camber` propagates, then the variance
/// is the full covariance sum, NULL corr is the identity and exact inputs give zero.
#[test]
fn linked_measurements() {
    let (v, s) = ([0.04, 0.4, 0.3], [0.002, 0.01, 0.01]);
    let r = [1.0, 0.5, -0.2, 0.5, 1.0, 0.3, -0.2, 0.3, 1.0];
    let mut d = RmAerobasicErrorDetail::default();
    for corr in [None, Some(r)] {
        let mut out = [BLANK; 2];
        let mut g = [0.0; 6];
        let cp = corr.as_ref().map_or(null(), |c| c.as_ptr());
        // SAFETY: the pointers are valid for the documented counts and the detail is writable.
        let code = unsafe {
            rm_aerobasic_naca4_camber_propagate(
                v.as_ptr(),
                s.as_ptr(),
                cp,
                out.as_mut_ptr(),
                g.as_mut_ptr(),
                &raw mut d,
            )
        };
        assert_eq!(code, 0);
        for k in 0..2 {
            let mut var = 0.0;
            for i in 0..3 {
                for j in 0..3 {
                    let rij = corr.map_or(f64::from(u8::from(i == j)), |c| c[i * 3 + j]);
                    var += g[k * 3 + i] * g[k * 3 + j] * s[i] * s[j] * rij;
                }
            }
            assert!((out[k].std_dev - var.sqrt()).abs() <= 1e-12 * var.sqrt().max(1e-9));
        }
        let mut out2 = [BLANK; 2];
        // SAFETY: the pointers are valid for the documented counts and the detail is writable.
        let code = unsafe {
            rm_aerobasic_naca4_camber_propagate(
                v.as_ptr(),
                s.as_ptr(),
                cp,
                out2.as_mut_ptr(),
                null_mut(),
                &raw mut d,
            )
        };
        assert_eq!(
            (code, out2[0].std_dev.to_bits()),
            (0, out[0].std_dev.to_bits())
        );
    }
    let mut out = [BLANK; 2];
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_naca4_camber_propagate(
            v.as_ptr(),
            [0.0; 3].as_ptr(),
            null(),
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!((code, out[0].std_dev, out[1].std_dev), (0, 0.0, 0.0));
    assert_eq!(
        out[0].value.to_bits(),
        aero::naca4_camber(0.04_f64, 0.4, 0.3).unwrap()[0].to_bits()
    );
}

/// Given an input near its limit, when propagating, then status is zero and the note names the input.
#[test]
fn near_limit_note() {
    let mut out = [BLANK; 1];
    let mut d = RmAerobasicErrorDetail::default();
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_thwaites_h_cb_propagate(
            [0.099].as_ptr(),
            [0.004].as_ptr(),
            null(),
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(code, 0);
    assert_eq!(out[0].note, 1 | (1 << 8));
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let text = unsafe {
        std::ffi::CStr::from_ptr(
            ricemath_aero_basic_capi::uncertain::rm_aero_basic_note_text(out[0].note),
        )
    };
    assert!(text.to_str().unwrap().contains("input 1"));
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let none = unsafe {
        std::ffi::CStr::from_ptr(ricemath_aero_basic_capi::uncertain::rm_aero_basic_note_text(0))
    };
    assert_eq!(none.to_str().unwrap(), "no note");
}

/// Given invalid arguments, when the call fails, then the code names the reason and no output changes.
#[test]
fn failures_leave_outputs_alone() {
    let (v, ok) = ([0.04, 0.4, 0.3], [0.001; 3]);
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let run = |_v: &[f64; 3], s: &[f64; 3], vp: *const f64, out: &mut [Out<f64>; 2]| unsafe {
        let mut g = [-5.0; 6];
        let mut d = RmAerobasicErrorDetail::default();
        let c = rm_aerobasic_naca4_camber_propagate(
            vp,
            s.as_ptr(),
            null(),
            out.as_mut_ptr(),
            g.as_mut_ptr(),
            &raw mut d,
        );
        assert!(g.iter().all(|x| x.to_bits() == (-5.0_f64).to_bits()) || c == 0);
        c
    };
    let mut out = [BLANK; 2];
    assert_eq!(run(&v, &ok, null(), &mut out), 5 + 256);
    assert_eq!(
        run(&v, &[0.001, -1.0, 0.001], v.as_ptr(), &mut out),
        8 + 256 * 2
    );
    assert_eq!(
        run(&v, &[0.001, f64::NAN, 0.001], v.as_ptr(), &mut out),
        8 + 256 * 2
    );
    assert_eq!(
        run(&v, &[0.001, f64::INFINITY, 0.001], v.as_ptr(), &mut out),
        8 + 256 * 2
    );
    assert_eq!(
        run(&[0.04, 0.4, 7.0], &ok, [0.04, 0.4, 7.0].as_ptr(), &mut out) & 0xff,
        1
    );
    assert_eq!(
        run(
            &[f64::NAN, 0.4, 0.3],
            &ok,
            [f64::NAN, 0.4, 0.3].as_ptr(),
            &mut out
        ) & 0xff
            & !1,
        0
    );
    assert!(
        out.iter()
            .all(|o| o.value.to_bits() == (-7.0_f64).to_bits() && o.note == 0xdead)
    );
}

/// Given a bad correlation, a jump or a null lead pointer, when the call fails, then the code is distinct.
#[test]
fn failures_of_other_kinds() {
    let mut d = RmAerobasicErrorDetail::default();
    let (v, ok) = ([0.04, 0.4, 0.3], [0.001; 3]);
    let mut out = [BLANK; 2];
    let bad = [1.0, 0.9, 0.0, 0.9, 1.0, 0.9, 0.0, 0.9, 1.0];
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_naca4_camber_propagate(
            v.as_ptr(),
            ok.as_ptr(),
            bad.as_ptr(),
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(code, 9 + 256 * 3);
    assert!(
        out.iter()
            .all(|o| o.value.to_bits() == (-7.0_f64).to_bits())
    );
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_head_h1_cb_propagate(
            [1.6].as_ptr(),
            [0.01].as_ptr(),
            null(),
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(code, 10);
    assert!(
        out.iter()
            .all(|o| o.value.to_bits() == (-7.0_f64).to_bits())
    );
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_naca4_surface_propagate(
            null(),
            ok.as_ptr(),
            null(),
            0,
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(code, 5 + 256);
}

/// Given a jump in one output only, when propagating, then status is zero with NaN and an unavailable note.
#[test]
fn partial_jump() {
    let (v, s) = ([0.8, 0.4, 0.8], [0.0, 0.0, 0.01]);
    let mut out = [BLANK; 2];
    let mut d = RmAerobasicErrorDetail::default();
    // SAFETY: the pointers are valid for the documented counts and the detail is writable.
    let code = unsafe {
        rm_aerobasic_naca6_mean_line_propagate(
            v.as_ptr(),
            s.as_ptr(),
            null(),
            out.as_mut_ptr(),
            null_mut(),
            &raw mut d,
        )
    };
    assert_eq!(code, 0, "{:?}", d.reason);
    assert!(out[0].std_dev.is_finite() && out[0].note & 0xff != 2);
    assert!(out[1].value.is_nan() && out[1].std_dev.is_nan());
    assert_eq!(out[1].note & 0xff, 2);
    assert_eq!((out[1].note >> 16) & 0xff, 3);
}

/// Given both headers, when the declarations are read, then each is a defined export and the f32 twins exist.
#[test]
fn header_covers_every_export() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let header =
        std::fs::read_to_string(root.join("include/ricemath_aero_basic_uncertain.h")).unwrap();
    let plain = std::fs::read_to_string(root.join("include/ricemath_aerobasic.h")).unwrap();
    assert!(header.contains("#include \"ricemath_aerobasic.h\""));
    let src = std::fs::read_to_string(root.join("src/uncertain/exports.rs")).unwrap();
    let mut n = 0;
    for line in header
        .lines()
        .filter(|l| l.starts_with("int32_t rm_aerobasic_"))
    {
        let name = line["int32_t ".len()..].split('(').next().unwrap();
        assert!(
            name.ends_with("_propagate") || name.ends_with("_propagate_f32"),
            "{name}"
        );
        let base = name.trim_end_matches("_f32");
        assert!(src.contains(base), "{name} has no source");
        assert!(!plain.contains(name), "{name} in the plain header");
        n += 1;
    }
    assert_eq!(n, 52);
    assert!(header.contains("const char *rm_aero_basic_note_text(uint32_t note);"));
}
