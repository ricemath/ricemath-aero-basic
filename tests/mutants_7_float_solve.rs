//! Temporary scan (removed before commit).

use ricemath_aero_basic::joukowski_lift;

#[test]
fn scan() {
    for i in 0..=100_u32 {
        for j in 0..=100_u32 {
            let mux = f64::from(i) * 0.005;
            let muy = f64::from(j) * 0.005;
            let a = joukowski_lift(mux, muy, 0.1_f64).unwrap();
            let b = joukowski_lift(mux as f32, muy as f32, 0.1_f32).unwrap();
            println!(
                "SCAN {i} {j} {:x} {:x} {:x}",
                a[1].to_bits(),
                b[1].to_bits(),
                a[0].to_bits()
            );
        }
    }
}
