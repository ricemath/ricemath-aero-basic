function value = naca4_thickness(t, x, te)
%NACA4_THICKNESS Calls rm_aerobasic_naca4_thickness of the C library.
%   the half thickness, as a fraction of the chord.
%   value = ricemath.aerobasic.naca4_thickness(t, x, te)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   Output: array of the input size.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  value = ricemath_aerobasic_call('naca4_thickness', t, x, te);
end
