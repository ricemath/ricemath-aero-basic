function v = version()
%VERSION Version text of the C library.
%   v = ricemath.aerobasic.version()
%
%   Output: the crate version as char.
%   Errors: none.
%
%   Copyright (c) 2026 Kevin J. Rice
  v = ricemath_aerobasic_call('version');
end
