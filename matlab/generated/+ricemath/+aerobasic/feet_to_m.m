function varargout = feet_to_m(feet)
%FEET_TO_M Calls the C library.
%   result = ricemath.aerobasic.feet_to_m(feet)
%   [result, err] = ricemath.aerobasic.feet_to_m(feet)
%   feet: Length in feet. Unit: ft.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the length in m.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('feet_to_m', feet);
end
