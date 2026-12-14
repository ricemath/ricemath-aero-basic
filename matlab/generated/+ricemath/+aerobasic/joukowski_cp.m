function value = joukowski_cp(mux, muy, alpha, theta)
%JOUKOWSKI_CP Calls rm_aerobasic_joukowski_cp of the C library.
%   the pressure coefficient, with no unit. The air speed is 1.
%   value = ricemath.aerobasic.joukowski_cp(mux, muy, alpha, theta)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   alpha: Angle of attack. Unit: radian.
%   theta: Angle round the circle. Unit: radian.
%   Output: array of the input size.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  value = ricemath_aerobasic_call('joukowski_cp', mux, muy, alpha, theta);
end
