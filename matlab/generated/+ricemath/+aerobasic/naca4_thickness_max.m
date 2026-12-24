function varargout = naca4_thickness_max(t, te)
%NACA4_THICKNESS_MAX Calls the C library.
%   result = ricemath.aerobasic.naca4_thickness_max(t, te)
%   [result, err] = ricemath.aerobasic.naca4_thickness_max(t, te)
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = value. two numbers: the place of the largest thickness (about 0.3 of the chord) and the half thickness at that place.
%   Output fields: x, value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca4_thickness_max', t, te);
end
