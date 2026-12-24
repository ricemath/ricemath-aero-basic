function varargout = thin_naca4(m, p, alpha)
%THIN_NACA4 Calls the C library.
%   result = ricemath.aerobasic.thin_naca4(m, p, alpha)
%   [result, err] = ricemath.aerobasic.thin_naca4(m, p, alpha)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   alpha: Angle of attack. Unit: radian.
%   The call writes 4 value(s) to `out`, in this order: `out[0]` = alpha_l0, `out[1]` = cl, `out[2]` = cm_le, `out[3]` = cm_c4. four numbers with no unit: the angle of zero lift (radians), the lift coefficient, the moment coefficient about the leading edge and the moment coefficient about the quarter chord.
%   Output fields: alpha_l0, cl, cm_le, cm_c4.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thin_naca4', m, p, alpha);
end
