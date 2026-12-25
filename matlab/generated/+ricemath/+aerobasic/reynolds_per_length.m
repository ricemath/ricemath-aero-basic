function varargout = reynolds_per_length(mach, static_pressure, temperature, mu)
%REYNOLDS_PER_LENGTH Calls the C library.
%   result = ricemath.aerobasic.reynolds_per_length(mach, static_pressure, temperature, mu)
%   [result, err] = ricemath.aerobasic.reynolds_per_length(mach, static_pressure, temperature, mu)
%   mach: Mach number. Unit: none.
%   static_pressure: Static pressure of the air. Unit: Pa.
%   temperature: Static air temperature. Unit: K.
%   mu: Dynamic viscosity. Unit: Pa s.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Reynolds number per metre, in 1/m.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('reynolds_per_length', mach, static_pressure, temperature, mu);
end
