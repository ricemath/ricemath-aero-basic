function varargout = naca5_camber(design_cl, p, x)
%NACA5_CAMBER Calls the C library.
%   result = ricemath.aerobasic.naca5_camber(design_cl, p, x)
%   [result, err] = ricemath.aerobasic.naca5_camber(design_cl, p, x)
%   design_cl: Lift coefficient that the mean line is made for. Unit: none.
%   p: Place of the largest camber. Unit: fraction of chord.
%   x: Place along the chord. Unit: fraction of chord.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = yc, `out[1]` = slope. two numbers: the height of the mean line and its slope. The slope has no unit.
%   Output fields: yc, slope.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca5_camber', design_cl, p, x);
end
