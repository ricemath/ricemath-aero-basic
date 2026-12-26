# Methods: lifting_line_general

Symbols: AR aspect ratio, taper, alpha the angle of attack at each of the n stations (rad, one value per station),
theta_j = pi j / (n + 1), j = 1..n, the stations; c(theta) = 2 / (AR (1 + taper)) (1 - (1 - taper) |cos theta|) the chord
over the span. Range: AR > 0, 0 <= taper <= 10, 1 <= n <= 500, finite angles.

## lifting_line_general

Calculates three numbers `[CL, CDi, third]` with a constant lift slope a0. Steps: mu_j = a0 c(theta_j) / 4. Row j of the n x (n + 1) system has the
cell k = sin(k theta_j)(sin theta_j + k mu_j) (all orders k = 1..n) and the right side mu_j alpha_j sin theta_j. The system is solved by
`solve_dense` in the caller's `work` slice (at least n (n + 1)). With coefficients A_k: CL = pi AR A_1, CDi = pi AR sum k A_k^2,
and the third value is -pi AR A_2 / 4 (the code gives it no name). Errors: `InvalidInput`, `Singular`, `NotFinite`.
No source text was read; the equations are written in the module doc.

## lifting_line_nonlinear

Same series, with a caller function `section(j, alpha_eff)` that gives the section lift coefficient at station j.
Steps (a damped fixed point): start with all A_k = 0. Each pass: for each station, the series value `current` = sum A_k sin(k theta_j)
and the induced term sum k A_k sin(k theta_j); the effective angle is alpha_j - induced / sin theta_j; wanted = c(theta_j) section / 4;
the residual is the largest |wanted - current|; the targets sum wanted sin(k theta_j) over stations. Stop with the result when the residual is at most
`tolerance`. Otherwise A_k = A_k + damping (2 / (n + 1) target_k - A_k) and repeat, at most `max_steps` passes, then `NotConverged`.
`damping` must be positive and at most 1; `work` needs 2 n values. Result as in lifting_line_general.
