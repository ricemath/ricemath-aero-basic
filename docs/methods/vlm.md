# Methods: vlm

Wing in the plane z = 0, span 2 (y from -1 to 1), area S = 4 / AR, root chord c_r = S / (1 + taper), chord
c(y) = c_r (1 - (1 - taper) |y|), leading edge x = |y| tan(sweep), free stream of speed 1 at angle alpha. Each strip has a
horseshoe vortex: a bound segment on the quarter-chord line and two trailing legs along x to infinity; the control point is
at the three-quarter chord of the strip centre. The condition is that the induced velocity normal to the wing plus
sin(alpha) is 0 at each control point.

## vlm

Calculates [CL, CDi] for one chordwise row of n horseshoe vortices (n even, 2 to 500). Steps: check aspect_ratio > 0,
taper in [0, 10], |sweep| <= 1.4, alpha finite, n even in 2..=500, `work` at least n (n + 1) long. Fill the n by n influence
matrix (each entry is the induced normal velocity of one horseshoe at one control point: the bound-segment term from the
Biot-Savart form d / (4 pi cz) and two leg terms) with the right side -sin(alpha); solve with the shared dense solver; then
CL = 2 (sum of Gamma) (2/n) / S. The induced drag comes from the Trefftz plane: the downwash at strip centre i is
w_i = sum_k Gamma_k (1 / (y_i - y_(k+1)) - 1 / (y_i - y_k)) / (2 pi) and CDi = -(sum_i Gamma_i w_i dy) / S with dy = 2 / n. Errors: `InvalidInput` naming the argument, `Singular`, `NotFinite`. Source: the vortex
lattice method (Falkner; Katz and Plotkin); neither was read, so the function is in the gap list.

## vlm_general

Calculates [CL, CDi, CM] for a lattice with `strips` strips (even, 2 to 100) and `rows` chordwise rows (1 to 8, strips times
rows at most 200), with equal or cosine strip spacing, dihedral (|d| <= 1.2), an optional camber slope for each panel and a
moment reference point. The wing is as above with the surface height z = |y| tan(dihedral). The bound segment of a panel is on
the chord fraction (r + 1/4) / rows and its control point on (r + 3/4) / rows. The velocity induced by a straight filament is
the Biot-Savart expression stated in the module doc; the leg to infinity along x is its limit. The condition at each control
point is n . (induced + free stream) = 0 with the surface normal n = (-s, -d, 1) (s the camber slope, d the dihedral slope).
The system of size strips x rows is solved with the shared dense solver. Forces: the bound segment carries F = Gamma (V x l);
CL = 2 (sum Gamma l_y) / S, CM about the reference point = 2 M / (S c_ref) with c_ref = S / 2, and CDi from the Trefftz plane
over the strip circulations. Errors: `InvalidInput` naming the argument (strips, rows, dihedral, camber_slope and the others),
`Singular`, `NotFinite`. The induced velocity is derived from the Biot-Savart law in the module doc; the placement of the
bound vortex at the quarter chord and the control point at the three-quarter chord is the standard choice of the method and
is not traced to a source that was read, so the function is in the gap list.

## VlmOptions::plain

**Definition.** Returns the options with equal strip spacing, dihedral 0, no camber slopes (empty slice) and the moment
reference point (0, 0). It has no input and cannot fail.
