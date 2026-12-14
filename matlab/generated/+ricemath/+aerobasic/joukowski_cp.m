function result = joukowski_cp(mux, muy, alpha, theta)
%JOUKOWSKI_CP Calls the C library.
%   result = ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   alpha: Angle of attack. Unit: radian.
%   theta: Angle round the circle. Unit: radian.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = cp. the pressure coefficient, with no unit. The air speed is 1.
%   Output fields: cp.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('joukowski_cp', mux, muy, alpha, theta);
end
