function varargout = solve_dense(a, n)
%SOLVE_DENSE Calls the C library.
%   result = ricemath.aerobasic.solve_dense(a, n)
%   [result, err] = ricemath.aerobasic.solve_dense(a, n)
%   a: Equations: `n` rows of `n` coefficients and the right-hand side. Not null. The call overwrites it. Unit: none.
%   n: Number of unknowns. Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: column vector.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('solve_dense', a, n);
end
