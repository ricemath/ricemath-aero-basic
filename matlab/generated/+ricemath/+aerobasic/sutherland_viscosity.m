function varargout = sutherland_viscosity(t, mu_ref, t_ref, s)
%SUTHERLAND_VISCOSITY Calls the C library.
%   result = ricemath.aerobasic.sutherland_viscosity(t, mu_ref, t_ref, s)
%   [result, err] = ricemath.aerobasic.sutherland_viscosity(t, mu_ref, t_ref, s)
%   t: Temperature. Unit: K.
%   mu_ref: Reference viscosity. Unit: Pa s.
%   t_ref: Reference temperature. Unit: K.
%   s: Sutherland temperature. Unit: K.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the dynamic viscosity in Pa s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('sutherland_viscosity', t, mu_ref, t_ref, s);
end
