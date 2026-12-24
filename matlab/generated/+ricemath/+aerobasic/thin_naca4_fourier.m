function varargout = thin_naca4_fourier(m, p, n)
%THIN_NACA4_FOURIER Calls the C library.
%   result = ricemath.aerobasic.thin_naca4_fourier(m, p, n)
%   [result, err] = ricemath.aerobasic.thin_naca4_fourier(m, p, n)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   n: Number of the Fourier term. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = coefficient. the coefficient, with no unit. It is 0 for a flat plate.
%   Output fields: coefficient.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thin_naca4_fourier', m, p, n);
end
