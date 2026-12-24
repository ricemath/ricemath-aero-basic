function varargout = elliptic_wing(aspect_ratio, a0, alpha)
%ELLIPTIC_WING Calls the C library.
%   result = ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)
%   [result, err] = ricemath.aerobasic.elliptic_wing(aspect_ratio, a0, alpha)
%   aspect_ratio: Span squared divided by area. Unit: none.
%   a0: Lift slope of the wing section. A thin airfoil has about 6.28. Unit: per radian.
%   alpha: Angle of attack. Unit: radian.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi. two numbers with no unit: the lift coefficient and the induced drag coefficient. The span efficiency is exactly 1.
%   Output fields: CL, CDi.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('elliptic_wing', aspect_ratio, a0, alpha);
end
