function varargout = naca6_mean_line_g_h(a)
%NACA6_MEAN_LINE_G_H Calls the C library.
%   result = ricemath.aerobasic.naca6_mean_line_g_h(a)
%   [result, err] = ricemath.aerobasic.naca6_mean_line_g_h(a)
%   a: Loaded chord fraction. Unit: none. Finite in [0, 1).
%   6-series constants, dimensionless.
%   Output fields: g, h.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_mean_line_g_h', a);
end
