# Batch candidate selection

No speed measurements were made. Scalar calls run in chunks of at most 64 results.

| Public function | Decision and reason |
|---|---|
| `naca4_thickness`, `naca4_camber` | Chosen for many section points. Thickness uses a Horner polynomial and square root; each side of the mean line uses short arithmetic. |
| `elliptic_wing` | Chosen. A fixed sequence of products and divisions supports wing parameter sweeps. |
| `naca4_surface` | Left out. Its robust `hypot` normalization adds scaled math to the thickness and camber work. Start with the two simpler geometry kernels. |
| `naca4_thickness_max` | Left out. Bisection stops at a data-dependent step. |
| `naca5_constants`, `naca5_camber`, `naca5_surface` | Left out. Each searches for mean-line constants with bisection. |
| `thin_naca4`, `thin_naca4_fourier` | Left out. Trigonometric work dominates; Fourier also has a variable mode count. |
| `joukowski_point`, `joukowski_cp` | Left out. Sine and cosine dominate; pressure also uses robust `hypot`. |
| `joukowski_lift` | Left out. It uses a chord search and trigonometric functions. |
| `naca4_nodes` | Left out. Cosine spacing dominates its repeated geometry work. |
| `hess_smith`, `lifting_line` | Left out. Panels use logarithms and angles; lifting-line assembly uses trigonometry. Both then solve a dense system. |
| `solve_dense`, `vlm` | Left out. System size and a dense solve control the work; the solver also selects pivots. |
