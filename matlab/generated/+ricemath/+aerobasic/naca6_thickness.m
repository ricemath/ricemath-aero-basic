function varargout = naca6_thickness(family, t, x)
%NACA6_THICKNESS Calls the C library.
%   result = ricemath.aerobasic.naca6_thickness(family, t, x)
%   [result, err] = ricemath.aerobasic.naca6_thickness(family, t, x)
%   family: Family. Unit: none. 63, 64, 65 or 66.
%   t: Thickness ratio. Unit: chord. Finite in (0, 1].
%   x: Chord position. Unit: chord. [0, 1] for reflexed; (0, 1] for 6-series.
%   6-series half thickness (chord) and slope (dimensionless).
%   Output fields: y, slope.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_thickness', family, t, x);
end
