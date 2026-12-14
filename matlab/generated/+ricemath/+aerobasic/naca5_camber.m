function result = naca5_camber(design_cl, p, x)
%NACA5_CAMBER Calls rm_aerobasic_naca5_camber of the C library.
%   two numbers: the height of the mean line and its slope. The slope has no unit.
%   result = ricemath.aerobasic.naca5_camber(design_cl, p, x)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   design_cl: Lift coefficient that the mean line is made for. Unit: none.
%   p: Place of the largest camber. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   Output: struct with the fields yc, slope.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca5_camber', design_cl, p, x);
end
