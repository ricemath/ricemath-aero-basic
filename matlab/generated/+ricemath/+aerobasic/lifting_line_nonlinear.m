function varargout = lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%LIFTING_LINE_NONLINEAR Calls the C library.
%   result = ricemath.aerobasic.lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%   [result, err] = ricemath.aerobasic.lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%   aspect_ratio: Unit: none.
%   taper: Unit: none.
%   alpha: Unit: none.
%   section: Unit: none.
%   damping: Unit: none.
%   tolerance: Unit: none.
%   max_steps: Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: struct with fields CL, CDi, Cl.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('lifting_line_nonlinear', aspect_ratio, taper, alpha, section, damping, tolerance, max_steps);
end
