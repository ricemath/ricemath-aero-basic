function varargout = head_entrainment_f_cb(h1)
%HEAD_ENTRAINMENT_F_CB Calls the C library.
%   result = ricemath.aerobasic.head_entrainment_f_cb(h1)
%   [result, err] = ricemath.aerobasic.head_entrainment_f_cb(h1)
%   h1: Entrainment shape parameter. Unit: 1. Above 3, finite.
%   Gives the turbulent entrainment function.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('head_entrainment_f_cb', h1);
end
