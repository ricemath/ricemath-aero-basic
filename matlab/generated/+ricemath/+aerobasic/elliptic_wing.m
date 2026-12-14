function result = elliptic_wing(aspect_ratio, a0, alpha)
%ELLIPTIC_WING Calls rm_aerobasic_elliptic_wing of the C library.
%   two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.
%   result = ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   aspect_ratio: Span squared divided by area. Unit: none.
%   a0: Lift slope of the wing section. A thin airfoil has about 6.28. Unit: per radian.
%   alpha: Angle of attack. Unit: radian.
%   Output: struct with the fields CL, CDi.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('elliptic_wing', aspect_ratio, a0, alpha);
end
