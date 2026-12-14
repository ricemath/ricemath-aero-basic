function result = naca4_thickness_max(t, te)
%NACA4_THICKNESS_MAX Calls rm_aerobasic_naca4_thickness_max of the C library.
%   two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.
%   result = ricemath.aerobasic.naca4_thickness_max(t, te)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   Output: struct with the fields x, value.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca4_thickness_max', t, te);
end
