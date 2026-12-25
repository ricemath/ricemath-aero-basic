function varargout = total_temperature(static_temperature, mach, recovery_factor)
%TOTAL_TEMPERATURE Calls the C library.
%   result = ricemath.aerobasic.total_temperature(static_temperature, mach, recovery_factor)
%   [result, err] = ricemath.aerobasic.total_temperature(static_temperature, mach, recovery_factor)
%   static_temperature: Static temperature. Unit: K.
%   mach: Mach number. Unit: none.
%   recovery_factor: Recovery factor of the probe. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the total temperature in K.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('total_temperature', static_temperature, mach, recovery_factor);
end
