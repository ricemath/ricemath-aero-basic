# Batch candidate selection

No speed measurements were made in this change. The kernels call the scalar
functions in chunks of at most 64 results. They keep scalar operation order.

| Public function | Decision and reason |
|---|---|
| `naca4_thickness` | Chosen. A short Horner polynomial and square root form the half thickness for many section points. |
| `naca4_camber` | Chosen. Each side of the mean line uses a short arithmetic formula. Independent points can use separate lanes. |
| `elliptic_wing` | Chosen. A fixed sequence of products and divisions supports wing parameter sweeps. |
| `naca4_surface` | Left out. Its robust `hypot` normalization adds scaled math to the thickness and camber work. Start with the two simpler geometry kernels. |
| `naca4_thickness_max` | Left out. Bisection stops at a data-dependent step. |
| `naca5_constants` | Left out. It solves for mean-line constants with bisection. |
| `naca5_camber` | Left out. It calls the constants search for every input. |
| `naca5_surface` | Left out. It calls the constants search through the mean line. |
| `thin_naca4` | Left out. Its integrals use trigonometric functions. |
| `thin_naca4_fourier` | Left out. Trigonometric work and a variable mode count dominate. |
| `joukowski_point` | Left out. The circle point uses sine and cosine. |
| `joukowski_lift` | Left out. It uses a chord search and trigonometric functions. |
| `joukowski_cp` | Left out. It uses trigonometric functions and robust `hypot`. |
| `naca4_nodes` | Left out. Cosine spacing dominates its repeated geometry work. |
| `solve_dense` | Left out. Pivot selection and the system size control the work. |
| `hess_smith` | Left out. Panel interactions use logarithms and angles, then a dense solve. |
| `lifting_line` | Left out. It assembles a trigonometric system and solves it. |
| `vlm` | Left out. It assembles a system whose size varies and uses a dense solve. |

`batch_kernel` identifies the selected kernel. It is not a numerical candidate.
The new batch functions process each selected scalar definition.
