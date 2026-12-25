# Methods: lifting_line

Symbols: AR aspect ratio, taper tip chord over root chord, alpha_root root angle of attack (rad), washout
(rad), a0 section lift slope (per rad), n number of odd Fourier terms, theta = pi j / (2 n) the stations.

## lifting_line

Calculates `[CL, CDi, e]` of a straight tapered wing from a Fourier series of the circulation with odd terms
sin((2k - 1) theta), k = 1..n, by collocation at theta_j = pi j / (2 n), j = 1..n.
Steps: (1) c_r / b = 2 / (AR (1 + taper)). (2) For each station j: mu = a0 / 4 (c_r / b)(1 - (1 - taper) cos theta_j),
alpha_j = alpha_root - washout cos theta_j. (3) Row j of the n x (n + 1) system: cell k = sin((2k - 1) theta_j)
(sin theta_j + (2k - 1) mu), right side mu alpha_j sin theta_j. (4) Solve with `solve_dense` using the caller's `work` slice
(no allocation). (5) With coefficients A_k: CL = pi AR A_1, CDi = pi AR sum (2k - 1) A_k^2, e = A_1^2 / sum (2k - 1) A_k^2.
Range: AR > 0, 0 <= taper <= 10, a0 > 0, 1 <= n <= 500, work length at least n (n + 1). Errors: `InvalidInput`,
`Singular` and `NotFinite` from the solve. The equations are written in the module doc; no source text was read.

## elliptic_wing

Calculates `[CL, CDi]` of a wing with elliptic loading: CL = a0 alpha / (1 + a0 / (pi AR)) and CDi = CL^2 / (pi AR).
No iteration. Range: AR > 0, a0 > 0, alpha finite. The closed form is the elliptic result of lifting-line theory;
no source text was read, so the register keeps it as a gap.
