function result = naca4_thickness_max(t, te)
%NACA4_THICKNESS_MAX Calls the C library.
%   result = ricemath.aerobasic.naca4_thickness_max(t, te)
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = value. two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.
%   Output fields: x, value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca4_thickness_max', t, te);
end
