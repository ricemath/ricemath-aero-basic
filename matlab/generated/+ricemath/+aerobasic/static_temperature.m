function varargout = static_temperature(total_temperature, mach, recovery_factor)
%STATIC_TEMPERATURE Calls the C library.
%   result = ricemath.aerobasic.static_temperature(total_temperature, mach, recovery_factor)
%   [result, err] = ricemath.aerobasic.static_temperature(total_temperature, mach, recovery_factor)
%   total_temperature: Total temperature. Unit: K.
%   mach: Mach number. Unit: none.
%   recovery_factor: Recovery factor of the probe. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the static temperature in K.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('static_temperature', total_temperature, mach, recovery_factor);
end
