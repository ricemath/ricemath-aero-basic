//! Plain scalar timing: `cargo bench --offline --locked -j 2 --bench plain_calls`.
//! Best of five runs, one million calls each; input and output cross `black_box`.

use core::hint::black_box;
use ricemath_aero_basic::{TrailingEdge, elliptic_wing, naca4_camber, naca4_thickness};
use std::io::Write;
use std::time::Instant;

fn measure(mut call: impl FnMut()) -> f64 {
    let mut best = f64::MAX;
    for _ in 0..5 {
        let start = Instant::now();
        for _ in 0..1_000_000 {
            call();
        }
        best = best.min(start.elapsed().as_secs_f64() * 1000.0);
    }
    best
}

fn main() -> std::io::Result<()> {
    let thickness = measure(|| {
        black_box(naca4_thickness(
            black_box(0.12_f64),
            black_box(0.3),
            black_box(TrailingEdge::Open),
        ))
        .ok();
    });
    let camber = measure(|| {
        black_box(naca4_camber(
            black_box(0.02_f64),
            black_box(0.4),
            black_box(0.3),
        ))
        .ok();
    });
    let wing = measure(|| {
        black_box(elliptic_wing(
            black_box(8.0_f64),
            black_box(6.0),
            black_box(0.05),
        ))
        .ok();
    });
    writeln!(
        std::io::stdout(),
        "| Function | ns per call |\n|---|---|\n| `naca4_thickness` | {thickness:.2} |\n| `naca4_camber` | {camber:.2} |\n| `elliptic_wing` | {wing:.2} |"
    )
}
