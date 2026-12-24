function varargout = joukowski_lift(mux, muy, alpha)
%JOUKOWSKI_LIFT Calls the C library.
%   result = ricemath.aerobasic.joukowski_lift(mux, muy, alpha)
%   [result, err] = ricemath.aerobasic.joukowski_lift(mux, muy, alpha)
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   alpha: Angle of attack. Unit: radian.
%   The call writes 3 value(s) to `out`, in this order: `out[0]` = cl, `out[1]` = chord, `out[2]` = gamma. three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.
%   Output fields: cl, chord, gamma.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('joukowski_lift', mux, muy, alpha);
end
