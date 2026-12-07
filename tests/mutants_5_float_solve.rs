//! Exploration (temporary).

use ricemath_aero_basic::{Float, joukowski_lift, thin_naca4};

fn break_angle<T: Float>(p: T) -> T {
    let s = T::TWO * (p * (T::ONE - p)).sqrt();
    let c = T::ONE - (p + p);
    s.atan2(c)
}

#[test]
fn explore() {
    let p0 = (1.0 - 1.0_f64.cos()) / 2.0;
    for k in 0..400_u64 {
        let p = f64::from_bits(p0.to_bits() - 200 + k);
        if break_angle(p) == 1.0 {
            let r = thin_naca4(0.02_f64, p, 0.0).unwrap();
            println!("F64 p={:?} {:?}", p, r.map(f64::to_bits));
        }
    }
    let q0 = p0 as f32;
    for k in 0..400_u32 {
        let q = f32::from_bits(q0.to_bits() - 200 + k);
        if break_angle(q) == 1.0 {
            let r = thin_naca4(0.02_f32, q, 0.0).unwrap();
            println!("F32 p={:?} {:?}", q, r.map(f32::to_bits));
        }
    }
    let mut h = 0_u64;
    for i in 0..=50 {
        for j in 0..=50 {
            let mux = f64::from(i) / 100.0;
            let muy = f64::from(j) / 100.0;
            let r = joukowski_lift(mux, muy, 0.1).map(|v| v.map(f64::to_bits));
            let r32 = joukowski_lift(mux as f32, muy as f32, 0.1).map(|v| v.map(f32::to_bits));
            println!("J {i} {j} {r:?} {r32:?}");
            h = h.wrapping_add(format!("{r:?}{r32:?}").len() as u64);
        }
    }
    println!("{h}");
}
