function result = thin_naca4(m, p, alpha)
%THIN_NACA4 Calls rm_aerobasic_thin_naca4 of the C library.
%   four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.
%   result = ricemath.aerobasic.thin_naca4(m, p, alpha)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   alpha: Angle of attack. Unit: radian.
%   Output: struct with the fields alpha_l0, cl, cm_le, cm_c4.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('thin_naca4', m, p, alpha);
end
