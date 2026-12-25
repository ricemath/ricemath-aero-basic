function varargout = cas_from_mach_at_altitude(mach, altitude)
%CAS_FROM_MACH_AT_ALTITUDE Calls the C library.
%   result = ricemath.aerobasic.cas_from_mach_at_altitude(mach, altitude)
%   [result, err] = ricemath.aerobasic.cas_from_mach_at_altitude(mach, altitude)
%   mach: Mach number. Unit: none.
%   altitude: Geopotential altitude in the standard atmosphere. Unit: m.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the calibrated airspeed in m/s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('cas_from_mach_at_altitude', mach, altitude);
end
