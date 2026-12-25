function varargout = compressibility_ratio(mach)
%COMPRESSIBILITY_RATIO Calls the C library.
%   result = ricemath.aerobasic.compressibility_ratio(mach)
%   [result, err] = ricemath.aerobasic.compressibility_ratio(mach)
%   mach: Mach number. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the ratio, no unit.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('compressibility_ratio', mach);
end
