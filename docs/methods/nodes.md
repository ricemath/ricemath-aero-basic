# Methods: nodes

## naca4_nodes

**Derivation.** The caller gives a slice of N + 1 points; N is the panel count, even, from 4 to 100000. The points go from the trailing edge
along the lower surface to the leading edge and back along the upper surface. For point i let k = |i - N/2| and s = sin(pi k / N); the chord
position is x = s^2 = (1 - cos(2 pi k / N)) / 2, a cosine spacing that puts more points near the leading and trailing edges (x = 1 at i = 0 and
i = N, x = 0 at i = N/2). The point is the lower surface point of `naca4_surface(m, p, t, x, te)` for i <= N/2 and the upper surface point
for i > N/2. Range: as `naca4_surface`, and t in (0, 1]. Errors: `InvalidInput` naming "out" for a bad count.
