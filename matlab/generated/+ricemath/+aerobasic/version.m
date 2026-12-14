function result = version()
%VERSION Calls the C library.
%   result = ricemath.aerobasic.version()
%   Output: version text. Errors: none.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('version');
end
