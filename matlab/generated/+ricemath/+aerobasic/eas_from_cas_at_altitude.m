function varargout = eas_from_cas_at_altitude(cas, altitude)
%EAS_FROM_CAS_AT_ALTITUDE Calls the C library.
%   result = ricemath.aerobasic.eas_from_cas_at_altitude(cas, altitude)
%   [result, err] = ricemath.aerobasic.eas_from_cas_at_altitude(cas, altitude)
%   cas: Calibrated airspeed. Unit: m/s.
%   altitude: Geopotential altitude in the standard atmosphere. Unit: m.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the equivalent airspeed in m/s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('eas_from_cas_at_altitude', cas, altitude);
end
