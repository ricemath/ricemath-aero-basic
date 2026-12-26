function varargout = naca6_surface(family, t, a, design_cl, x)
%NACA6_SURFACE Calls the C library.
%   result = ricemath.aerobasic.naca6_surface(family, t, a, design_cl, x)
%   [result, err] = ricemath.aerobasic.naca6_surface(family, t, a, design_cl, x)
%   family: Family. Unit: none. 63, 64, 65 or 66.
%   t: Thickness ratio. Unit: chord. Finite in (0, 1].
%   a: Loaded chord fraction. Unit: none. Finite in [0, 1).
%   design_cl: Design lift coefficient. Unit: none. Finite in (0, 2].
%   x: Chord position. Unit: chord. [0, 1] for reflexed; (0, 1] for 6-series.
%   6-series surface coordinates in chord units.
%   Output fields: xu, yu, xl, yl.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca6_surface', family, t, a, design_cl, x);
end
