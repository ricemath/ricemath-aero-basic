function result = vlm(aspect_ratio, taper, sweep, alpha, n)
%VLM Calls the C library.
%   result = ricemath.aerobasic.vlm(aspect_ratio, taper, sweep, alpha, n)
%   aspect_ratio: Span squared divided by area. Unit: none.
%   taper: Tip chord divided by root chord. Unit: none.
%   sweep: Angle at which the wing leans back. Unit: radian.
%   alpha: Angle of attack. Unit: radian.
%   n: Number of strips along the span. Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: struct with fields CL, CDi.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: ricemath:aerobasic:<kind> with C error detail text.
%   Copyright (c) 2026 Kevin J. Rice
  result = ricemath_aerobasic_call('vlm', aspect_ratio, taper, sweep, alpha, n);
end
