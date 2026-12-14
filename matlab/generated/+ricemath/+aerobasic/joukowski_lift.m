function result = joukowski_lift(mux, muy, alpha)
%JOUKOWSKI_LIFT Calls rm_aerobasic_joukowski_lift of the C library.
%   three numbers: the lift coefficient (no unit), the chord and the circulation. The circulation is the strength of the flow loop that makes the lift. The air speed is 1.
%   result = ricemath.aerobasic.joukowski_lift(mux, muy, alpha)
%
%   Inputs are real arrays of one size or scalars (broadcast); single input
%   calls the single precision export and gives single.
%   mux: Sideways offset of the circle. It sets the thickness. Unit: map scale.
%   muy: Up offset of the circle. It sets the camber. Unit: map scale.
%   alpha: Angle of attack. Unit: radian.
%   Output: struct with the fields cl, chord, gamma.
%   Errors: ricemath:aerobasic:<kind> with the detail text of the C status.
%
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('joukowski_lift', mux, muy, alpha);
end
