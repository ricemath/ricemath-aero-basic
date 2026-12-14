function result = thin_naca4_fourier(m, p, n)
%THIN_NACA4_FOURIER Calls the C library.
%   result = ricemath.aerobasic.thin_naca4_fourier(m, p, n)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   n: Number of the Fourier term. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = coefficient. the coefficient, with no unit. It is 0 for a flat plate.
%   Output fields: coefficient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('thin_naca4_fourier', m, p, n);
end
