function varargout = thwaites_lambda(theta, nu, dudx)
%THWAITES_LAMBDA Calls the C library.
%   result = ricemath.aerobasic.thwaites_lambda(theta, nu, dudx)
%   [result, err] = ricemath.aerobasic.thwaites_lambda(theta, nu, dudx)
%   theta: Momentum thickness. Unit: length. Nonnegative, finite.
%   nu: Kinematic viscosity. Unit: length²/time. Positive, finite.
%   dudx: Edge speed gradient. Unit: 1/time. Finite.
%   Gives the pressure-gradient parameter from momentum thickness.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thwaites_lambda', theta, nu, dudx);
end
