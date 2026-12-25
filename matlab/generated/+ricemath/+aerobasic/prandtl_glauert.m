function varargout = prandtl_glauert(value, mach)
%PRANDTL_GLAUERT Calls the C library.
%   result = ricemath.aerobasic.prandtl_glauert(value, mach)
%   [result, err] = ricemath.aerobasic.prandtl_glauert(value, mach)
%   value: Incompressible value. Unit: none. Finite.
%   mach: Mach number. Unit: none. From 0 to below 1.
%   Gives the Prandtl-Glauert corrected value.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('prandtl_glauert', value, mach);
end
