function varargout = lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%LIFTING_LINE_NONLINEAR Calls the C library.
%   result = ricemath.aerobasic.lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%   [result, err] = ricemath.aerobasic.lifting_line_nonlinear(aspect_ratio, taper, alpha, section, damping, tolerance, max_steps)
%   aspect_ratio: Unit: none. Positive, finite.
%   taper: Unit: none. From 0 to 1.
%   alpha: Station angles. Unit: radian. Real vector.
%   section: Function handle, cl = section(station, angle). station counts from 1;
%     angle is the effective angle in radian; cl is one real number (section lift).
%   damping: Unit: none. Above 0 and not above 1.
%   tolerance: Unit: none. Positive.
%   max_steps: Unit: none. Whole number above 0.
%   Output: struct with fields CL, CDi, Cl.
%   An error in section stops the iteration and throws ricemath:aerobasic:callback.
%   Scratch buffers are allocated by the gateway.
%   Real arrays of one size or scalars broadcast; input shape is kept.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('lifting_line_nonlinear', aspect_ratio, taper, alpha, section, damping, tolerance, max_steps);
end
