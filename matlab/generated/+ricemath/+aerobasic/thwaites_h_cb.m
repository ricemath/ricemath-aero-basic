function varargout = thwaites_h_cb(lambda)
%THWAITES_H_CB Calls the C library.
%   result = ricemath.aerobasic.thwaites_h_cb(lambda)
%   [result, err] = ricemath.aerobasic.thwaites_h_cb(lambda)
%   lambda: Pressure-gradient parameter. Unit: 1. [-0.09, 0.1] for Thwaites; [-12, 12] for the quartic profile.
%   Gives the laminar shape factor.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('thwaites_h_cb', lambda);
end
