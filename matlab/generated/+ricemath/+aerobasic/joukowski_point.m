function result = joukowski_point(mux, muy, theta)
%JOUKOWSKI_POINT Calls rm_aerobasic_joukowski_point of the C library.
%   two numbers, x and y. The back edge is at x = 2, so the chord is not 1.
%   result = ricemath.aerobasic.joukowski_point(mux, muy, theta)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   theta: Angle round the circle. Unit: radian.
%   Output: struct with the fields x, y.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('joukowski_point', mux, muy, theta);
end
