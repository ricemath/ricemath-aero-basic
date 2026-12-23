# Batch candidate selection

| Public function | Decision and reason |
|---|---|
| `naca4_thickness`, `naca4_camber`, `elliptic_wing` | Chosen for repeated inputs. Thickness uses a Horner polynomial and square root; camber uses piecewise arithmetic; elliptic wings use products and divisions. |
| `naca4_surface` | Left out. Its robust `hypot` normalization adds scaled math to the thickness and camber work. Start with the two simpler geometry kernels. |
| `naca4_thickness_max`, `naca5_constants`, `naca5_camber`, `naca5_surface` | Left out. Thickness maximum and mean-line constants require bisection with a data-dependent stop. |
| `thin_naca4`, `thin_naca4_fourier`, `naca4_nodes` | Left out. Trigonometric work dominates (cosine spacing for nodes); Fourier also has a variable mode count. |
| `joukowski_point`, `joukowski_cp` | Left out. Sine and cosine dominate; pressure also uses robust `hypot`. |
| `joukowski_lift` | Left out. It uses a chord search and trigonometric functions. |
| `hess_smith`, `lifting_line` | Left out. Panels use logarithms and angles; lifting-line assembly uses trigonometry. Both then solve a dense system. |
| `solve_dense`, `vlm` | Left out. System size and a dense solve control the work; the solver also selects pivots. |

# Batch measurements

Each value is the best of five runs, in nanoseconds per element (lower is better). Inputs are `f64`.
The scalar loop calls the scalar function for each element. The scalar kernel is the batch function with the SIMD kernel turned off. The SIMD kernel is the batch function with the feature `simd`.

- Processor family: Intel Xeon, Broadwell generation (x86-64 with AVX2).
- Compiler: rustc 1.100.1 (20ddd0171 2026-11-25), release profile.
- Command: `cargo bench --features simd --bench batch`

| Function | Elements | Scalar loop (ns per element) | Batch, scalar kernel (ns per element) | Batch, SIMD kernel (ns per element) |
|---|---|---|---|---|
| `naca4_thickness` | 64 | 14.17 | 12.47 | 13.35 |
| `naca4_camber` | 64 | 21.56 | 24.78 | 15.48 |
| `elliptic_wing` | 64 | 17.13 | 29.74 | 19.07 |
| `naca4_thickness` | 1000 | 15.73 | 20.07 | 15.27 |
| `naca4_camber` | 1000 | 23.89 | 24.93 | 16.93 |
| `elliptic_wing` | 1000 | 22.46 | 20.60 | 20.22 |
| `naca4_thickness` | 100000 | 17.40 | 17.40 | 15.81 |
| `naca4_camber` | 100000 | 24.88 | 27.14 | 14.98 |
| `elliptic_wing` | 100000 | 20.66 | 22.51 | 21.45 |

## Reading the table

- The gain is small. Only `naca4_camber` is clearly faster, by about 35 to 40 percent.
- `naca4_thickness` gains at most 10 percent, and `elliptic_wing` gains about 5 percent or less. These are close to the noise of the measurement.
- The gain is smaller than the width of the vector suggests. The kernels keep the order of the scalar operations and use no fused multiply-add, so each result has the same bits as the scalar function. Square root and division limit the speed.
- On ARM64 the scalar kernel cannot be selected at run time, so that column shows `n/a`.

## Plain scalar calls before uncertainty support

Measured on 2026-12-23 with library sources unchanged from base
`812c1a633c9974f2128df4b53c3433741c459c88`.
The three functions are the repeated-call candidates listed above; no usage telemetry
is available to rank public calls. Inputs are f64, with the same fixed normal input
for each repetition: thickness (0.12, 0.3, Open), camber (0.02, 0.4, 0.3),
and wing (8, 6, 0.05). The input values and result pass through `black_box`.

Command: `nice -n 10 cargo bench --offline --locked -j 2 --bench plain_calls`.
Release profile, default features, rustc 1.100.1; best of five runs of one million
calls. Elapsed wall time divided by calls gives nanoseconds per call, including
loop and `black_box` overhead. These timings are observations, not performance limits.

| Function | ns per call |
|---|---|
| `naca4_thickness` | 12.09 |
| `naca4_camber` | 11.63 |
| `elliptic_wing` | 9.28 |
