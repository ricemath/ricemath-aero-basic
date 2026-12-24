function varargout = naca5_constants(design_cl, p)
%NACA5_CONSTANTS Calls the C library.
%   result = ricemath.aerobasic.naca5_constants(design_cl, p)
%   [result, err] = ricemath.aerobasic.naca5_constants(design_cl, p)
%   design_cl: Lift coefficient that the mean line is made for. Unit: none.
%   p: Place of the largest camber. Unit: fraction of chord.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = m, `out[1]` = k1. two numbers, `m` and `k1`. The number `m` is the place where the two parts of the curve join. It is not the camber height.
%   Output fields: m, k1.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca5_constants', design_cl, p);
end
