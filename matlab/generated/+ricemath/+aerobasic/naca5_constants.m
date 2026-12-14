function result = naca5_constants(design_cl, p)
%NACA5_CONSTANTS Calls rm_aerobasic_naca5_constants of the C library.
%   two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.
%   result = ricemath.aerobasic.naca5_constants(design_cl, p)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   design_cl: Lift coefficient that the mean line is made for. Unit: none.
%   p: Place of the largest camber. Unit: fraction of chord.
%   Output: struct with the fields m, k1.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca5_constants', design_cl, p);
end
