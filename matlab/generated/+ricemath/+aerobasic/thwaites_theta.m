function varargout = thwaites_theta(x, u, nu)
%THWAITES_THETA Calls the C library.
%   result = ricemath.aerobasic.thwaites_theta(x, u, nu)
%   [result, err] = ricemath.aerobasic.thwaites_theta(x, u, nu)
%   x: Station positions. Unit: length. Starts at zero, strictly increasing, at least two stations.
%   u: Edge speeds. Unit: length/time. Positive, finite; same length as x.
%   nu: Kinematic viscosity. Unit: length²/time. Positive, finite.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: column vector.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thwaites_theta', x, u, nu);
end
