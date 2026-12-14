function result = solve_dense(a, n)
%SOLVE_DENSE Calls the C library.
%   result = ricemath.aerobasic.solve_dense(a, n)
%   `out[0]` to `out[n - 1]` are the unknowns. The call overwrites `a`.
%   Slice inputs are real vectors; returned buffers are columns.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('solve_dense', a, n);
end
