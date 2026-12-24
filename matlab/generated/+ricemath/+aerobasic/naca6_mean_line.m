function varargout = naca6_mean_line(a, design_cl, x)
%NACA6_MEAN_LINE Calls the C library.
%   result = ricemath.aerobasic.naca6_mean_line(a, design_cl, x)
%   [result, err] = ricemath.aerobasic.naca6_mean_line(a, design_cl, x)
%   a: Loaded chord fraction. Unit: none. Finite in [0, 1).
%   design_cl: Design lift coefficient. Unit: none. Finite in (0, 2].
%   x: Chord position. Unit: chord. [0, 1] for reflexed; (0, 1] for 6-series.
%   6-series mean-line height (chord) and slope (dimensionless).
%   Output fields: yc, slope.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_mean_line', a, design_cl, x);
end
