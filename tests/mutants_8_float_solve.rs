//! Probe.
use ricemath_aero_basic::joukowski_lift;

#[test]
fn probe() {
    for i in 0..=256_u16 {
        for j in 0..=256_u16 {
            let (x, y) = (f32::from(i) / 512.0, f32::from(j) / 512.0);
            let c = joukowski_lift(x, y, 0.1).unwrap();
            println!("P32 {i} {j} {:?}", c.map(f32::to_bits));
            let c = joukowski_lift(f64::from(x), f64::from(y), 0.1).unwrap();
            println!("P64 {i} {j} {:?}", c.map(f64::to_bits));
        }
    }
}
