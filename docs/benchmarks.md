# Batch candidate selection

No speed measurements were made. Scalar calls run in chunks of at most 64 results.

| Public function | Decision and reason |
|---|---|
| `naca4_thickness` | Chosen. A short Horner polynomial and square root form the half thickness for many section points. |
| `naca4_camber` | Chosen. Each side of the mean line uses a short arithmetic formula. Independent points can use separate lanes. |
| `elliptic_wing` | Chosen. A fixed sequence of products and divisions supports wing parameter sweeps. |
| `naca4_surface` | Left out. Its robust `hypot` normalization adds scaled math to the thickness and camber work. Start with the two simpler geometry kernels. |
| `naca4_thickness_max` | Left out. Bisection stops at a data-dependent step. |
| `naca5_constants`, `naca5_camber`, `naca5_surface` | Left out. Each searches for mean-line constants with bisection. |
| `thin_naca4`, `thin_naca4_fourier` | Left out. Trigonometric work dominates; Fourier also has a variable mode count. |
| `joukowski_point`, `joukowski_cp` | Left out. Sine and cosine dominate; pressure also uses robust `hypot`. |
| `joukowski_lift` | Left out. It uses a chord search and trigonometric functions. |
| `naca4_nodes` | Left out. Cosine spacing dominates its repeated geometry work. |
| `solve_dense` | Left out. Pivot selection and the system size control the work. |
| `hess_smith` | Left out. Panel interactions use logarithms and angles, then a dense solve. |
| `lifting_line` | Left out. It assembles a trigonometric system and solves it. |
| `vlm` | Left out. It assembles a system whose size varies and uses a dense solve. |
