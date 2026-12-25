function varargout = tas_from_mach(mach, temperature)
%TAS_FROM_MACH Calls the C library.
%   result = ricemath.aerobasic.tas_from_mach(mach, temperature)
%   [result, err] = ricemath.aerobasic.tas_from_mach(mach, temperature)
%   mach: Mach number. Unit: none.
%   temperature: Static air temperature. Unit: K.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the true airspeed in m/s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('tas_from_mach', mach, temperature);
end
