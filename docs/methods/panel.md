# Methods: panel

## hess_smith

Calculates [cl_circulation, cl_pressure, cm_origin] and the pressure coefficient cp of each panel of a closed airfoil by the
Hess-Smith panel method: constant-strength source panels, one constant vortex strength g on all panels, and the Kutta condition.
Symbols: nodes (n + 1 points, the first and last at the trailing edge, from the lower surface round the leading edge to the
upper surface); panel j runs from node j to node j + 1 with length l_j, tangent t_j, normal n_j = (-t_y, t_x) and control point at
its midpoint; free stream U = (cos alpha, sin alpha), speed 1; q_j source strengths; g vortex strength.
Steps of the code:
1. Check the nodes (at least 4, finite, every panel longer than 0), alpha finite, `work` at least (n+1)(n+2) long, and `cp`
   exactly n long.
2. The influence of panel j at the control point of panel i uses r1 = mid_i - node_j, r2 = mid_i - node_(j+1),
   lr = ln(|r1| / |r2|), beta = atan2(r1 x r2, r1 . r2) (lr = 0 and beta = pi for i = j). A unit source gives the velocity
   (lr, beta) / (2 pi) in the panel axes; a unit vortex gives (beta, -lr) / (2 pi).
3. Rows 0 to n-1 of the system say that the normal velocity at control point i is 0; the column of g is the sum of the vortex
   influences of all panels. Row n is the Kutta condition: the tangential velocities at the first and the last panel sum to 0.
   The system is (n+1) by (n+1), solved with the shared dense solver (`Singular` when it fails).
4. cp_i = 1 - vt_i^2 with vt_i the tangential velocity at control point i (free stream plus all influences).
5. Forces: chord = largest distance of a node from node 0; each panel adds the force -cp n l; cl_pressure is the lift component
   of the sum divided by the chord, cm_origin = -moment about (0, 0) / chord^2 (nose up positive); cl_circulation = 2 g L / chord
   with L the sum of the panel lengths.
Range and errors: `InvalidInput` names "nodes", "alpha", "work" or "cp"; `NotFinite` when a matrix entry or a result is not finite.
Source: the method of Hess and Smith and the textbook form of Katz and Plotkin; neither was read, so the function is in the gap
list. The steps above describe the code and its module doc; they are not a derivation.
