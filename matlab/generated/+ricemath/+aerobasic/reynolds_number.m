function varargout = reynolds_number(density, speed, length, mu)
%REYNOLDS_NUMBER Calls the C library.
%   result = ricemath.aerobasic.reynolds_number(density, speed, length, mu)
%   [result, err] = ricemath.aerobasic.reynolds_number(density, speed, length, mu)
%   density: Air density. Unit: kg/m^3.
%   speed: Speed. Unit: m/s.
%   length: Reference length. Unit: m.
%   mu: Dynamic viscosity. Unit: Pa s.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the Reynolds number, no unit.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('reynolds_number', density, speed, length, mu);
end
