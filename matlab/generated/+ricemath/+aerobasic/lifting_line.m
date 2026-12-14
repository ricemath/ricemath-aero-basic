function result = lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)
%LIFTING_LINE Calls the C library.
%   result = ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)
%   The call writes 3 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi, `out[2]` = e. three numbers with no unit: the lift coefficient, the induced drag coefficient and the span efficiency.
%   Slice inputs are real vectors; returned buffers are columns.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('lifting_line', aspect_ratio, taper, alpha_root, washout, a0, n);
end
