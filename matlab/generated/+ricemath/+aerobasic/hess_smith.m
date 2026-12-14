function result = hess_smith(nodes, alpha)
%HESS_SMITH Calls the C library.
%   result = ricemath.aerobasic.hess_smith(nodes, alpha)
%   `out[0]` is the lift coefficient from the circulation, `out[1]` the lift coefficient from the pressure, `out[2]` the moment coefficient about the origin (no unit). The call also fills `cp` with the pressure coefficient of each panel. The air speed is 1.
%   Slice inputs are real vectors; returned buffers are columns.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('hess_smith', nodes, alpha);
end
