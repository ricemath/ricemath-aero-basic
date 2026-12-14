function result = hess_smith(nodes, alpha)
%HESS_SMITH Calls the C library.
%   result = ricemath.aerobasic.hess_smith(nodes, alpha)
%   nodes: Corner points as x, y pairs. Not null. The call only reads them. Unit: none.
%   alpha: Angle of attack. Unit: radian.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: struct with fields cl_circulation, cl_pressure, cm_origin, cp.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('hess_smith', nodes, alpha);
end
