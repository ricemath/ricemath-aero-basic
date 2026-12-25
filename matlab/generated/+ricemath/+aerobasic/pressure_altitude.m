function varargout = pressure_altitude(p)
%PRESSURE_ALTITUDE Calls the C library.
%   result = ricemath.aerobasic.pressure_altitude(p)
%   [result, err] = ricemath.aerobasic.pressure_altitude(p)
%   p: Standard pressure. Unit: Pa. Positive, finite, inside the model.
%   Gives the geopotential altitude in m of a standard pressure.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('pressure_altitude', p);
end
