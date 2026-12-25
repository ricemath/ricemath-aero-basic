function varargout = geopotential_altitude(z, r0)
%GEOPOTENTIAL_ALTITUDE Calls the C library.
%   result = ricemath.aerobasic.geopotential_altitude(z, r0)
%   [result, err] = ricemath.aerobasic.geopotential_altitude(z, r0)
%   z: Geometric altitude. Unit: m. Finite.
%   r0: Earth radius. Unit: m. Positive, finite; the standard uses 6356766.
%   Gives the geopotential altitude in m.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('geopotential_altitude', z, r0);
end
