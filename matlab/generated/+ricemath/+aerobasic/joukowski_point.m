function varargout = joukowski_point(mux, muy, theta)
%JOUKOWSKI_POINT Calls the C library.
%   result = ricemath.aerobasic.joukowski_point(mux, muy, theta)
%   [result, err] = ricemath.aerobasic.joukowski_point(mux, muy, theta)
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   theta: Angle round the circle. Unit: radian.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = y. two numbers, x and y. The back edge is at x = 2, so the chord is not 1.
%   Output fields: x, y.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('joukowski_point', mux, muy, theta);
end
