function result = naca4_nodes(m, p, t, te, out_len)
%NACA4_NODES Calls the C library.
%   result = ricemath.aerobasic.naca4_nodes(m, p, t, te, out_len)
%   The call writes `2 * out_len` values to `out`: x, y pairs in chord units, from the back edge along the bottom to the front edge and back along the top.
%   Slice inputs are real vectors; returned buffers are columns.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('naca4_nodes', m, p, t, te, out_len);
end
