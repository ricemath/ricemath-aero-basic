//! Reflexed NACA 5-digit mean line: references of `tools/oracle/gen_naca5_reflexed.py`, the printed
//! Report 537 constants, properties and the input errors.

use ricemath_aero_basic::naca5_reflexed::{
    naca5_reflex_camber, naca5_reflex_constants, naca5_reflex_surface,
};
use ricemath_aero_basic::{Error, Float, TrailingEdge};

const DATA: &str = include_str!("data/naca5_reflexed.tsv");

fn check<T: Float>(eps: f64) -> usize {
    let mut n = 0;
    for line in DATA
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
    {
        let f: Vec<&str> = line.split('\t').collect();
        let args: Vec<f64> = f[2].split(',').map(|s| s.parse().unwrap()).collect();
        let des: u16 = f[2].split(',').next().unwrap().parse().unwrap();
        let index: usize = f[3].parse().unwrap();
        let o: f64 = f[4].parse().unwrap();
        let k: f64 = f[5].parse().unwrap();
        let got = if f[0] == "naca5_reflex_constants" {
            naca5_reflex_constants::<T>(des).unwrap()[index].to_f64()
        } else {
            let r = naca5_reflex_camber(des, T::from_f64(args[1]), T::from_f64(args[2]));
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
    assert!(check::<f64>(f64::EPSILON) > 200);
}

#[test]
fn references_f32() {
    assert!(check::<f32>(f64::from(f32::EPSILON)) > 200);
}

#[test]
fn slope_is_continuous_and_ends_are_zero() {
    for d in [221_u16, 231, 241, 251] {
        let [m, _, _] = naca5_reflex_constants::<f64>(d).unwrap();
        let a = naca5_reflex_camber(d, 0.3, m - 1e-9).unwrap()[1];
        let b = naca5_reflex_camber(d, 0.3, m + 1e-9).unwrap()[1];
        assert!((a - b).abs() < 1e-6);
        assert!(naca5_reflex_camber(d, 0.3, 0.0).unwrap()[0].abs() < 1e-12);
        assert!(naca5_reflex_camber(d, 0.3, 1.0).unwrap()[0].abs() < 1e-12);
    }
}

#[test]
fn mean_line_is_linear_in_design_cl() {
    let a = naca5_reflex_camber(231, 0.3, 0.4).unwrap()[0];
    let b = naca5_reflex_camber(231, 0.6, 0.4).unwrap()[0];
    assert!((b - 2.0 * a).abs() < 1e-14);
}

#[test]
fn surface_tends_to_camber_for_thin_section() {
    let [xu, yu, xl, yl] = naca5_reflex_surface(221, 0.3, 1e-9, 0.5, TrailingEdge::Open).unwrap();
    let yc = naca5_reflex_camber(221, 0.3, 0.5).unwrap()[0];
    assert!((yu - yc).abs() < 1e-8 && (yl - yc).abs() < 1e-8);
    assert!((xu - 0.5).abs() < 1e-8 && (xl - 0.5).abs() < 1e-8);
}

#[test]
fn invalid_inputs() {
    let name = |e: Error| format!("{e:?}");
    assert!(name(naca5_reflex_constants::<f64>(210).unwrap_err()).contains("designation"));
    assert!(name(naca5_reflex_camber(222, 0.3, 0.5).unwrap_err()).contains("designation"));
    assert!(name(naca5_reflex_camber(221, 0.0, 0.5).unwrap_err()).contains("design_cl"));
    assert!(name(naca5_reflex_camber(221, 2.5, 0.5).unwrap_err()).contains("design_cl"));
    assert!(name(naca5_reflex_camber(221, f64::NAN, 0.5).unwrap_err()).contains("design_cl"));
    assert!(name(naca5_reflex_camber(221, 0.3, 1.5).unwrap_err()).contains('x'));
    let e = naca5_reflex_surface(221, 0.3, 0.0, 0.5, TrailingEdge::Open).unwrap_err();
    assert!(name(e).contains('t'));
}
