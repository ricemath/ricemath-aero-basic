//! Benchmark of the batch functions: scalar loop, batch with the scalar kernel, batch with the SIMD kernel.
//!
//! Run: `cargo bench --features simd --bench batch`. The output is a table in Markdown.

use core::hint::black_box;
use ricemath_aero_basic::{
    Error, TrailingEdge, elliptic_wing, elliptic_wing_batch, naca4_camber, naca4_camber_batch,
    naca4_thickness, naca4_thickness_batch,
};
use std::io::Write;
use std::time::Instant;

const SIZES: [u32; 3] = [64, 1_000, 100_000];
const WORK: u32 = 4_000_000;

/// Give the best time in nanoseconds per element of five runs of `f`, each with `n` elements.
fn measure(n: u32, mut f: impl FnMut()) -> f64 {
    let reps = (WORK / n).max(1);
    let mut best = f64::MAX;
    for _ in 0..5 {
        let start = Instant::now();
        for _ in 0..reps {
            f();
        }
        let ns = start.elapsed().as_secs_f64() * 1e9;
        best = best.min(ns / f64::from(reps * n));
    }
    best
}

/// Set the kernel of the batch functions. Give `false` when the platform cannot select it.
fn scalar_kernel(on: bool) -> bool {
    #[cfg(all(feature = "simd", target_arch = "x86_64"))]
    {
        ricemath_aero_basic::batch::force_scalar_kernel(on);
        true
    }
    #[cfg(not(all(feature = "simd", target_arch = "x86_64")))]
    {
        let _ = on;
        false
    }
}

/// Write one row of the table.
fn row(name: &str, n: u32, loop_ns: f64, scalar_ns: Option<f64>, simd_ns: f64) {
    let scalar = scalar_ns.map_or_else(|| "n/a".to_string(), |v| format!("{v:.2}"));
    writeln!(
        std::io::stdout(),
        "| `{name}` | {n} | {loop_ns:.2} | {scalar} | {simd_ns:.2} |"
    )
    .ok();
}

/// Measure the three variants of one function.
fn run(name: &str, n: u32, mut scalar_loop: impl FnMut(), mut batch: impl FnMut()) {
    let loop_ns = measure(n, &mut scalar_loop);
    let scalar_ns = if scalar_kernel(true) {
        let v = measure(n, &mut batch);
        scalar_kernel(false);
        Some(v)
    } else {
        None
    };
    let simd_ns = measure(n, &mut batch);
    row(name, n, loop_ns, scalar_ns, simd_ns);
}

fn main() {
    writeln!(
        std::io::stdout(),
        "| Function | Elements | Scalar loop (ns per element) | Batch, scalar kernel (ns per element) | Batch, SIMD kernel (ns per element) |\n|---|---|---|---|---|"
    )
    .ok();
    for size in SIZES {
        let n = usize::try_from(size).unwrap_or(0);
        let x: Vec<f64> = (0..size)
            .map(|i| (f64::from(i) + 0.5) / f64::from(size))
            .collect();
        let t = vec![0.12_f64; n];
        let m = vec![0.02_f64; n];
        let p = vec![0.4_f64; n];
        let ar: Vec<f64> = x.iter().map(|v| 4.0 + 8.0 * v).collect();
        let a0 = vec![6.0_f64; n];
        let alpha: Vec<f64> = x.iter().map(|v| 0.01 + 0.1 * v).collect();
        let mut o1 = vec![Err(Error::Singular); n];
        let mut o1b = vec![Err(Error::Singular); n];
        let mut o2 = vec![Err(Error::Singular); n];
        let mut o2b = vec![Err(Error::Singular); n];
        run(
            "naca4_thickness",
            size,
            || {
                for ((o, &t), &x) in o1.iter_mut().zip(&t).zip(&x) {
                    *o = black_box(naca4_thickness(
                        black_box(t),
                        black_box(x),
                        TrailingEdge::Open,
                    ));
                }
            },
            || {
                black_box(naca4_thickness_batch(&t, &x, TrailingEdge::Open, &mut o1b)).ok();
            },
        );
        run(
            "naca4_camber",
            size,
            || {
                for (((o, &m), &p), &x) in o2.iter_mut().zip(&m).zip(&p).zip(&x) {
                    *o = black_box(naca4_camber(black_box(m), black_box(p), black_box(x)));
                }
            },
            || {
                black_box(naca4_camber_batch(&m, &p, &x, &mut o2b)).ok();
            },
        );
        run(
            "elliptic_wing",
            size,
            || {
                for (((o, &r), &a), &al) in o2.iter_mut().zip(&ar).zip(&a0).zip(&alpha) {
                    *o = black_box(elliptic_wing(black_box(r), black_box(a), black_box(al)));
                }
            },
            || {
                black_box(elliptic_wing_batch(&ar, &a0, &alpha, &mut o2b)).ok();
            },
        );
    }
}
