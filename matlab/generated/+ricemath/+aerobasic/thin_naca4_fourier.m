function value = thin_naca4_fourier(m, p, n)
%THIN_NACA4_FOURIER Calls rm_aerobasic_thin_naca4_fourier of the C library.
%   the coefficient, with no unit. It is 0 for a flat plate.
%   value = ricemath.aerobasic.thin_naca4_fourier(m, p, n)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   n: Number of the Fourier term. Unit: none.
%   Output: array of the input size.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  value = ricemath_aerobasic_call('thin_naca4_fourier', m, p, n);
end
