function varargout = naca6_leading_edge_radius(family, t)
%NACA6_LEADING_EDGE_RADIUS Calls the C library.
%   result = ricemath.aerobasic.naca6_leading_edge_radius(family, t)
%   [result, err] = ricemath.aerobasic.naca6_leading_edge_radius(family, t)
%   family: Family. Unit: none. 63, 64, 65 or 66.
%   t: Thickness ratio. Unit: chord. Finite in (0, 1].
%   6-series leading edge radius in chord.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_leading_edge_radius', family, t);
end
