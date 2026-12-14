function result = naca5_surface(design_cl, p, t, x, te)
%NACA5_SURFACE Calls rm_aerobasic_naca5_surface of the C library.
%   four numbers in chord units: top x, top y, bottom x and bottom y.
%   result = ricemath.aerobasic.naca5_surface(design_cl, p, t, x, te)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   design_cl: Lift coefficient that the mean line is made for. Unit: none.
%   p: Place of the largest camber. Unit: fraction of chord.
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   Output: struct with the fields xu, yu, xl, yl.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca5_surface', design_cl, p, t, x, te);
end
