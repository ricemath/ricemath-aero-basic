function varargout = knots_to_ms(knots)
%KNOTS_TO_MS Calls the C library.
%   result = ricemath.aerobasic.knots_to_ms(knots)
%   [result, err] = ricemath.aerobasic.knots_to_ms(knots)
%   knots: Speed in knots. Unit: kn.
%   The call writes 1 value(s) to `out`, in this order: `out[0]` = value. the speed in m/s.
%   Output fields: value.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('knots_to_ms', knots);
end
