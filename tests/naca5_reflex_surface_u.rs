//! The uncertain surface of the reflexed 5-digit section: exact inputs give the plain bits with
//! zero standard deviation, and the gradients agree with central differences of the plain call.

use ricemath_aero_basic::TrailingEdge::Open;
use ricemath_aero_basic::naca5_reflexed::{
    naca5_reflex_surface, naca5_reflex_surface_propagate, naca5_reflex_surface_u,
};
use ricemath_aero_basic::uncertain::Measured;

#[test]
fn exact_inputs_give_plain_bits_and_zero_std_dev() {
    let e = Measured::exact;
    let r = naca5_reflex_surface_u(221, e(0.3_f64), e(0.12), e(0.3), Open).unwrap();
    let plain = naca5_reflex_surface(221, 0.3_f64, 0.12, 0.3, Open).unwrap();
    let got = [r.xu, r.yu, r.xl, r.yl];
    for (k, f) in got.iter().enumerate() {
        let u = f.as_ref().unwrap();
        assert_eq!(u.value.to_bits(), plain[k].to_bits(), "output {k}");
        assert_eq!(u.std_dev, 0.0, "output {k}");
    }
}

#[test]
fn surface_gradients_agree_with_central_differences() {
    let x = [0.3_f64, 0.12, 0.3];
    let s = [0.01, 0.001, 0.005];
    let r = naca5_reflex_surface_propagate(221, &x, &s, None, Open).unwrap();
    let plain = |v: &[f64; 3]| naca5_reflex_surface(221, v[0], v[1], v[2], Open).unwrap();
    for (k, p) in r.iter().enumerate() {
        assert_eq!(
            p.output.value.to_bits(),
            plain(&x)[k].to_bits(),
            "output {k}"
        );
    }
    for i in 0..3 {
        let h = 1e-6;
        let (mut a, mut b) = (x, x);
        a[i] += h;
        b[i] -= h;
        let (pa, pb) = (plain(&a), plain(&b));
        for k in 0..4 {
            let fd = (pa[k] - pb[k]) / (2.0 * h);
            let g = r[k].gradient[i];
            assert!(
                (g - fd).abs() <= 1e-6 * (1.0 + fd.abs()),
                "output {k} input {i}: {g} vs {fd}"
            );
        }
    }
}
