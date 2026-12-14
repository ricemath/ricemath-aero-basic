# Batch candidate selection

No speed measurements were made. Scalar calls run in chunks of at most 64 results.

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
