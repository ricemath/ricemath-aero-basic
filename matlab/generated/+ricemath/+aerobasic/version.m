function varargout = version()
%VERSION Calls the C library.
%   result = ricemath.aerobasic.version()
%   [result, err] = ricemath.aerobasic.version()
%   Output: version text. Errors: none.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('version');
end
