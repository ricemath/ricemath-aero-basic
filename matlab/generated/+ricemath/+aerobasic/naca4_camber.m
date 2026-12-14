function result = naca4_camber(m, p, x)
%NACA4_CAMBER Calls the C library.
%   result = ricemath.aerobasic.naca4_camber(m, p, x)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = yc, `out[1]` = slope. two numbers: the height of the mean line and its slope. The slope has no unit and is not an angle.
%   Output fields: yc, slope.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca4_camber', m, p, x);
end
