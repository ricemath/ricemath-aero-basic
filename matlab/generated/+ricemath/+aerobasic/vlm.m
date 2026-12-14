function result = vlm(aspect_ratio, taper, sweep, alpha, n)
%VLM Calls the C library.
%   result = ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)
%   The call writes 2 value(s) to `out`, in this order: `out[0]` = CL, `out[1]` = CDi. two numbers with no unit: the lift coefficient and the induced drag coefficient.
%   Slice inputs are real vectors; returned buffers are columns.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('vlm', aspect_ratio, taper, sweep, alpha, n);
end
