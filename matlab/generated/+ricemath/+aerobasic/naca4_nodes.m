function varargout = naca4_nodes(m, p, t, te, out_len)
%NACA4_NODES Calls the C library.
%   result = ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)
%   [result, err] = ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)
%   m: Largest camber (curve) of the mean line. Unit: fraction of chord.
%   p: Place of the largest camber. Unit: fraction of chord.
%   t: Full thickness of the airfoil. Unit: fraction of chord.
%   te: Trailing edge: 0 is open, 1 is closed (sharp). Unit: none.
%   out_len: Number of points that `out` can hold. Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: column vector.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('naca4_nodes', m, p, t, te, out_len);
end
