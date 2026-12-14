function result = solve_dense(a, n)
%SOLVE_DENSE Calls the C library.
%   result = ricemath.aerobasic.solve_dense(a, n)
%   a: Equations: `n` rows of `n` coefficients and the right-hand side. Not null. The call overwrites it. Unit: none.
%   n: Number of unknowns. Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: column vector.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('solve_dense', a, n);
end
