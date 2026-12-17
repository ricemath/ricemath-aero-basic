//! Karman-Pohlhausen, Head and Ludwieg-Tillmann functions of the `thwaites` module.
use ricemath_aero_basic::thwaites::*;

#[test]
fn kp_zero_gradient_exact_ratios() {
    // Pohlhausen quartic at Lambda = 0: delta*/delta = 3/10, theta/delta = 37/315.
    assert!((kp_delta_star_ratio(0.0_f64).unwrap() - 3.0 / 10.0).abs() < 1e-12);
    assert!((kp_theta_ratio(0.0_f64).unwrap() - 37.0 / 315.0).abs() < 1e-12);
    assert!((kp_wall_shear_parameter(0.0_f64).unwrap() - 2.0).abs() < 1e-12);
}

#[test]
fn kp_flat_plate_theta() {
    // Flat plate: delta^2 = (1260/37) nu x / U, so theta sqrt(U/(nu x)) = sqrt(46620/99225).
    // This is 0.68545; the task text quotes 0.686, which is a rounded value (1e-6 is not met).
    let r = kp_theta_ratio(0.0_f64).unwrap() * (1260.0_f64 / 37.0).sqrt();
    assert!((r - (46620.0_f64 / 99225.0).sqrt()).abs() < 1e-12);
    assert!((r - 0.686).abs() < 1e-3);
}

#[test]
fn kp_range_errors() {
    for l in [12.5_f64, -12.5, f64::NAN] {
        assert!(kp_delta_star_ratio(l).is_err());
        assert!(kp_theta_ratio(l).is_err());
        assert!(kp_wall_shear_parameter(l).is_err());
    }
    assert!(kp_theta_ratio(12.0_f64).is_ok());
    assert!(kp_wall_shear_parameter(-12.0_f64).unwrap().abs() < 1e-12);
}

#[test]
fn head_points() {
    // Closed-form evaluation of the Head fit pieces (route P).
    let h1 = head_h1_cb(2.1_f64).unwrap();
    assert!((h1 - (3.3 + 1.5501 * 1.4222_f64.powf(-3.064))).abs() < 1e-9);
    let h1b = head_h1_cb(1.3_f64).unwrap();
    assert!((h1b - (3.3 + 0.8234 * 0.2_f64.powf(-1.287))).abs() < 1e-9);
    let h1c = head_h1_cb(1.6_f64).unwrap();
    assert!((h1c - (3.3 + 0.8234 * 0.5_f64.powf(-1.287))).abs() < 1e-9);
    assert!(h1b > h1c);
    assert!((head_entrainment_f_cb(4.0_f64).unwrap() - 0.0306).abs() < 1e-12);
    let f5 = head_entrainment_f_cb(5.0_f64).unwrap();
    assert!((f5 - 0.0306 * 2.0_f64.powf(-0.6169)).abs() < 1e-12);
}

#[test]
fn ludwieg_tillmann_points() {
    let cf = ludwieg_tillmann_cf(1.4_f64, 1000.0).unwrap();
    assert!((cf - 0.246 * 10.0_f64.powf(-0.678 * 1.4) * 1000.0_f64.powf(-0.268)).abs() < 1e-12);
    let cf2 = ludwieg_tillmann_cf(2.0_f64, 5000.0).unwrap();
    assert!((cf2 - 0.246 * 10.0_f64.powf(-1.356) * 5000.0_f64.powf(-0.268)).abs() < 1e-12);
}

#[test]
fn shape_errors() {
    assert!(head_h1_cb(1.0_f64).is_err());
    assert!(head_h1_cb(0.5_f64).is_err());
    assert!(head_h1_cb(f64::NAN).is_err());
    assert!(head_entrainment_f_cb(3.0_f64).is_err());
    assert!(ludwieg_tillmann_cf(1.0_f64, 1000.0).is_err());
    assert!(ludwieg_tillmann_cf(1.4_f64, 0.0).is_err());
    assert!(head_h1_cb(2.0_f32).is_ok());
}
