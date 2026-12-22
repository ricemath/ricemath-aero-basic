//! NACA 6-series mean line: references of `tools/oracle/gen_naca6.py`, properties and input errors.

use ricemath_aero_basic::naca6::{naca6_mean_line, naca6_mean_line_g_h};
use ricemath_aero_basic::{Error, Float};

const DATA: &str = include_str!("data/naca6.tsv");

fn check<T: Float>(eps: f64) -> usize {
    let mut n = 0;
    for line in DATA
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let f: Vec<&str> = line.split('\t').collect();
        let args: Vec<f64> = f[2].split(',').map(|s| s.parse().unwrap()).collect();
        let index: usize = f[3].parse().unwrap();
        let o: f64 = f[4].parse().unwrap();
        let k: f64 = f[5].parse().unwrap();
        let got = if f[0] == "naca6_mean_line_g_h" {
            naca6_mean_line_g_h(T::from_f64(args[0])).unwrap()[index].to_f64()
        } else {
            let r = naca6_mean_line(
                T::from_f64(args[0]),
                T::from_f64(args[1]),
                T::from_f64(args[2]),
            );
            r.unwrap()[index].to_f64()
        };
        assert!(
            (got - o).abs() <= k * eps * o.abs().max(0.01),
            "{line}: {got}"
        );
        n += 1;
    }
    n
}

#[test]
fn references_f64() {
    assert!(check::<f64>(f64::EPSILON) > 100);
}

#[test]
fn references_f32() {
    assert!(check::<f32>(f64::from(f32::EPSILON)) > 100);
}

#[test]
fn ends_are_zero_and_line_is_linear_in_design_cl() {
    for a in [0.0, 0.5, 0.8] {
        assert!(naca6_mean_line(a, 0.4, 1e-14).unwrap()[0].abs() < 1e-11);
        assert!(naca6_mean_line(a, 0.4, 1.0).unwrap()[0].abs() < 1e-14);
        let y1 = naca6_mean_line(a, 0.4, 0.3).unwrap()[0];
        let y2 = naca6_mean_line(a, 0.8, 0.3).unwrap()[0];
        assert!((y2 - 2.0 * y1).abs() < 1e-14);
    }
}

#[test]
fn invalid_inputs() {
    let name = |e: Error| format!("{e:?}");
    assert!(name(naca6_mean_line_g_h(1.0_f64).unwrap_err()).contains('a'));
    assert!(naca6_mean_line(-0.1, 0.4, 0.5).is_err());
    assert!(naca6_mean_line(f64::NAN, 0.4, 0.5).is_err());
    assert!(name(naca6_mean_line(0.8, 0.0, 0.5).unwrap_err()).contains("design_cl"));
    assert!(name(naca6_mean_line(0.8, 2.5, 0.5).unwrap_err()).contains("design_cl"));
    assert!(naca6_mean_line(0.8, 0.4, 1.5).is_err());
    assert!(naca6_mean_line(0.8, 0.4, 0.0).is_err());
}
