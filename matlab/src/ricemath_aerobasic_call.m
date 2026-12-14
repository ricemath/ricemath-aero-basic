function varargout = ricemath_aerobasic_call(name, varargin)
    % RICEMATH_AEROBASIC_CALL Calls one function of the MEX gateway by name.
    %   result = ricemath_aerobasic_call(name, in1, in2, ...)
    %
    %   Every wrapper of ricemath.aerobasic calls this function. The gateway
    %   ricemath_aerobasic_mex checks the inputs, broadcasts scalars, keeps the
    %   input shape and throws ricemath:aerobasic:<kind> for a C status.
    %
    %   Copyright (c) 2026 Kevin J. Rice
    if ~ischar(name)
        error('ricemath:aerobasic:usage', 'the function name must be char');
    end
    [varargout{1:max(nargout, 1)}] = ricemath_aerobasic_mex(name, varargin{:});
end
