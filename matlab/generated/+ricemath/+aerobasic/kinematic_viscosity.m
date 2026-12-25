function varargout = kinematic_viscosity(mu, density)
%KINEMATIC_VISCOSITY Calls the C library.
%   result = ricemath.aerobasic.kinematic_viscosity(mu, density)
%   [result, err] = ricemath.aerobasic.kinematic_viscosity(mu, density)
%   mu: Dynamic viscosity. Unit: Pa s.
%   density: Air density. Unit: kg/m^3.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the kinematic viscosity in m^2/s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('kinematic_viscosity', mu, density);
end
