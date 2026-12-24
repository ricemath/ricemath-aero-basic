function varargout = naca4_surface(m, p, t, x, te)
%NACA4_SURFACE Calls the C library.
%   result = ricemath.aerobasic.naca4_surface(m, p, t, x, te)
%   [result, err] = ricemath.aerobasic.naca4_surface(m, p, t, x, te)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   The call writes 4 value(s) to `out`, in this order: `out[0]` = xu, `out[1]` = yu, `out[2]` = xl, `out[3]` = yl. four numbers in chord units: top x, top y, bottom x and bottom y.
%   Output fields: xu, yu, xl, yl.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca4_surface', m, p, t, x, te);
end
