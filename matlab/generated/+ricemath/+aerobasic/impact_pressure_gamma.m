function varargout = impact_pressure_gamma(mach, static_pressure, gamma)
%IMPACT_PRESSURE_GAMMA Calls the C library.
%   result = ricemath.aerobasic.impact_pressure_gamma(mach, static_pressure, gamma)
%   [result, err] = ricemath.aerobasic.impact_pressure_gamma(mach, static_pressure, gamma)
%   mach: Mach number. Unit: none.
%   static_pressure: Static pressure of the air. Unit: Pa.
%   gamma: Ratio of specific heats of the gas. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the impact pressure in Pa.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('impact_pressure_gamma', mach, static_pressure, gamma);
end
