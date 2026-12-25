function varargout = mach_from_impact_pressure_gamma(qc, static_pressure, gamma)
%MACH_FROM_IMPACT_PRESSURE_GAMMA Calls the C library.
%   result = ricemath.aerobasic.mach_from_impact_pressure_gamma(qc, static_pressure, gamma)
%   [result, err] = ricemath.aerobasic.mach_from_impact_pressure_gamma(qc, static_pressure, gamma)
%   qc: Impact pressure (pitot pressure minus static pressure). Unit: Pa.
%   static_pressure: Static pressure of the air. Unit: Pa.
%   gamma: Ratio of specific heats of the gas. Unit: none.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('mach_from_impact_pressure_gamma', qc, static_pressure, gamma);
end
