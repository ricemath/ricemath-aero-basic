function result = naca4_camber(m, p, x)
%NACA4_CAMBER Calls rm_aerobasic_naca4_camber of the C library.
%   two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.
%   result = ricemath.aerobasic.naca4_camber(m, p, x)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   Output: struct with the fields yc, slope.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca4_camber', m, p, x);
end
