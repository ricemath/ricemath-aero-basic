function varargout = thwaites_l_cb(lambda)
%THWAITES_L_CB Calls the C library.
%   result = ricemath.aerobasic.thwaites_l_cb(lambda)
%   [result, err] = ricemath.aerobasic.thwaites_l_cb(lambda)
%   lambda: Pressure-gradient parameter. Unit: 1. See the model range.
%   Gives the laminar shear correlation.
%   Output fields: value.
%   A scalar struct with fields value and std_dev is a measured input; the result then holds value, std_dev and gradient.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thwaites_l_cb', lambda);
end
