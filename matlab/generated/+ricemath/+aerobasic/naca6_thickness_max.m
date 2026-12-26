function varargout = naca6_thickness_max(family)
%NACA6_THICKNESS_MAX Calls the C library.
%   result = ricemath.aerobasic.naca6_thickness_max(family)
%   [result, err] = ricemath.aerobasic.naca6_thickness_max(family)
%   family: Family. Unit: none. 63, 64, 65 or 66.
%   6-series x of the maximum thickness at t = 0.12, in chord.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_thickness_max', family);
end
