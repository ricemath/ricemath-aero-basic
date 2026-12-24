function varargout = naca5_reflex_surface(designation, design_cl, t, x, te)
%NACA5_REFLEX_SURFACE Calls the C library.
%   result = ricemath.aerobasic.naca5_reflex_surface(designation, design_cl, t, x, te)
%   [result, err] = ricemath.aerobasic.naca5_reflex_surface(designation, design_cl, t, x, te)
%   designation: Reflexed designation. Unit: none. 221, 231, 241 or 251.
%   design_cl: Design lift coefficient. Unit: none. Finite in (0, 2].
%   t: Thickness ratio. Unit: chord. Finite in (0, 1].
%   x: Chord position. Unit: chord. [0, 1] for reflexed; (0, 1] for 6-series.
%   te: Trailing edge. Unit: none. 0 open or 1 closed.
%   Reflexed surface coordinates in chord units.
%   Output fields: xu, yu, xl, yl.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca5_reflex_surface', designation, design_cl, t, x, te);
end
