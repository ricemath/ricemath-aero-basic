function varargout = ricemath_aerobasic_call(name, varargin)
    % RICEMATH_AEROBASIC_CALL Calls one function of the MEX gateway by name.
    %   result = ricemath_aerobasic_call(name, in1, in2, ...)
    %   Copyright (c) 2026 Kevin J. Rice
    [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_mex(name, varargin{:});
end
