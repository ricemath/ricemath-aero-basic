function varargout = lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)
%LIFTING_LINE Calls the C library.
%   result = ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)
%   [result, err] = ricemath.aerobasic.lifting_line(aspect_ratio, taper, alpha_root, washout, a0, n)
%   aspect_ratio: Span squared divided by area. Unit: none.
%   taper: Tip chord divided by root chord. Unit: none.
%   alpha_root: Angle of attack at the wing root. Unit: radian.
%   washout: Twist that lowers the tip angle. A positive value lowers the tip. Unit: radian.
%   a0: Lift slope of the wing section. A thin airfoil has about 6.28. Unit: per radian.
%   n: Number of points along the half span. Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: struct with fields CL, CDi, e.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('lifting_line', aspect_ratio, taper, alpha_root, washout, a0, n);
end
