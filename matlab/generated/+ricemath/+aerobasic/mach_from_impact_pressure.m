function varargout = mach_from_impact_pressure(qc, static_pressure)
%MACH_FROM_IMPACT_PRESSURE Calls the C library.
%   result = ricemath.aerobasic.mach_from_impact_pressure(qc, static_pressure)
%   [result, err] = ricemath.aerobasic.mach_from_impact_pressure(qc, static_pressure)
%   qc: Impact pressure (pitot pressure minus static pressure). Unit: Pa.
%   static_pressure: Static pressure of the air. Unit: Pa.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Mach number.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('mach_from_impact_pressure', qc, static_pressure);
end
