function varargout = standard_atmosphere(h)
%STANDARD_ATMOSPHERE Calls the C library.
%   result = ricemath.aerobasic.standard_atmosphere(h)
%   [result, err] = ricemath.aerobasic.standard_atmosphere(h)
%   h: Geopotential altitude. Unit: m. From -5000 to 84852.
%   Gives temperature (K), pressure (Pa), density (kg/m^3) and speed of sound (m/s).
%   Output fields: T, P, rho, a.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('standard_atmosphere', h);
end
