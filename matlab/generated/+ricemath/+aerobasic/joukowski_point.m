function result = joukowski_point(mux, muy, theta)
%JOUKOWSKI_POINT Calls the C library.
%   result = ricemath.aerobasic.joukowski_point(mux, muy, theta)
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   theta: Angle round the circle. Unit: radian.
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = x, `out[1]` = y. two numbers, x and y. The back edge is at x = 2, so the chord is not 1.
%   Output fields: x, y.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('joukowski_point', mux, muy, theta);
end
