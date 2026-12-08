//! Probe.
use ricemath_aero_basic::joukowski_lift;

#[test]
fn probe() {
    let mut state = 0x1234_5678_9abc_def1_u64;
    let mut next = || {
        state ^= state << 13;
        state ^= state >> 7;
        state ^= state << 17;
        f64::from(u32::try_from(state >> 32).unwrap()) / 8_589_934_592.0
    };
    for n in 0..1_000_000_u32 {
        let (mut x, mut y) = (next(), next());
        match n % 4 {
            0 => x = 0.0,
            1 => y = 0.0,
            2 => y *= 1e-6,
            _ => {}
        }
        let a = joukowski_lift(x as f32, y as f32, 0.1).unwrap()[1];
        let b = joukowski_lift(x, y, 0.1).unwrap()[1];
        println!("P {n} {x:e} {y:e} {} {}", a.to_bits(), b.to_bits());
    }
}
