//! probe
use ricemath_aero_basic::atmosphere::*;
#[test]
fn probe() {
    for p in [0.37338358997621606829102442213_f32, 1.0, 100.0, 20000.0] {
        eprintln!("{p} {:?}", pressure_altitude(p));
    }
    for r in [1.0e-5_f32, 0.0005, 0.01, 1.0] { eprintln!("rho {r} {:?}", density_altitude(r)); }
}
