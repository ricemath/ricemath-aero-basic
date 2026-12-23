function varargout = naca5_reflex_constants(designation)
%NACA5_REFLEX_CONSTANTS Calls the C library.
%   result = ricemath.aerobasic.naca5_reflex_constants(designation)
%   [result, err] = ricemath.aerobasic.naca5_reflex_constants(designation)
%   designation: Reflexed designation. Unit: none. 221, 231, 241 or 251.
%   Reflexed mean-line constants, dimensionless.
%   Output fields: m, k1, k2k1.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca5_reflex_constants', designation);
end
