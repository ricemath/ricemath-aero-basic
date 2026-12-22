function varargout = vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, xref, zref)
%VLM_GENERAL Calls the C library.
%   result = ricemath.aerobasic.vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, xref, zref)
%   [result, err] = ricemath.aerobasic.vlm_general(aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, xref, zref)
%   aspect_ratio: Unit: none.
%   taper: Unit: none.
%   sweep: Unit: none.
%   alpha: Unit: none.
%   strips: Unit: none.
%   rows: Unit: none.
%   spacing: Unit: none.
%   dihedral: Unit: none.
%   camber_slope: Unit: none.
%   xref: Unit: none.
%   zref: Unit: none.
%   Slice inputs are real vectors; returned buffers are columns.
%   Output: struct with fields CL, CDi, CM.
%   Scratch buffers are allocated by the gateway.
%   Single input calls the single precision C export and gives single.
%   Errors: result = f(...) throws ricemath:aerobasic:<kind>; [result, err] = f(...) gives
%   result = [] and err with status, kind_name, message and detail fields.
%   Copyright (c) 2026 Kevin J. Rice
  [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_call('vlm_general', aspect_ratio, taper, sweep, alpha, strips, rows, spacing, dihedral, camber_slope, xref, zref);
end
