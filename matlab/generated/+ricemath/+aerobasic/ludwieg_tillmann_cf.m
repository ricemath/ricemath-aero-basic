function varargout = ludwieg_tillmann_cf(h, re_theta)
%LUDWIEG_TILLMANN_CF Calls the C library.
%   result = ricemath.aerobasic.ludwieg_tillmann_cf(h, re_theta)
%   [result, err] = ricemath.aerobasic.ludwieg_tillmann_cf(h, re_theta)
%   h: Shape factor. Unit: 1. Above 1.1 for Head; above 1 for skin friction, finite.
%   re_theta: Momentum-thickness Reynolds number. Unit: 1. Positive, finite.
%   Gives the turbulent skin-friction coefficient.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('ludwieg_tillmann_cf', h, re_theta);
end
