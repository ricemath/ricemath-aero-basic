/*
 * One row per UDF: UDF(C function, id, Excel name, shape, type text, argument text, help).
 * The includer defines UDF. The XLL procedure is xll_<id>. Registration adds "$" (thread safe).
 */
UDF(solve_dense, "SOLVE_DENSE", SHAPE_SOLVE, "QQB$", "a,n",
    "Solves a dense linear system from the augmented matrix a (n rows, n+1 columns, caller equation units); n is dimensionless. Returns a column in the units of the unknowns.")
UDF(naca4_thickness, "NACA4_THICKNESS", SHAPE_D3_SCALAR, "QBBB$", "t,x,te",
    "NACA 4-digit half thickness in chord units. t thickness/chord in (0,1]; x chord position in [0,1]; te 0 open, 1 closed.")
UDF(naca4_camber, "NACA4_CAMBER", SHAPE_D3_ROW2, "QBBB$", "m,p,x",
    "NACA 4-digit mean line: one row yc (chord units), slope (dimensionless). m camber/chord in [0,0.5]; p position in [0,1); x in [0,1].")
UDF(naca4_surface, "NACA4_SURFACE", SHAPE_D5_ROW4, "QBBBBB$", "m,p,t,x,te",
    "NACA 4-digit surface: one row xu, yu, xl, yl in chord units. m camber/chord; p position; t thickness/chord; x position; te 0 open, 1 closed.")
