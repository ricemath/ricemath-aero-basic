function varargout = ricemath_aerobasic_call(name, varargin)
    % RICEMATH_AEROBASIC_CALL Calls one function of the MEX gateway by name.
    %   result = ricemath_aerobasic_call(name, in1, in2, ...) throws on a C status.
    %   [result, err] = ricemath_aerobasic_call(...) never throws for a C status:
    %   result is [] and err has status, kind_name, message and the set detail
    %   fields; on success err is [].
    %   Copyright (c) 2026 Kevin J. Rice
    prefix = 'ricemath:aerobasic:';
    try
        [result, err] = ricemath_aerobasic_mex(name, varargin{:});
    catch caught
        if ~strncmp(caught.identifier, prefix, numel(prefix))
            rethrow(caught);
        end
        % Gateway validation errors have no C detail record.
        kind = caught.identifier(numel(prefix) + 1:end);
        if ~strcmp(kind, 'invalid_input')
            rethrow(caught);
        end
        reason = regexprep(caught.message, '^([^:]*: )+', '');
        err = struct('status', 1, 'kind_name', kind, 'reason', reason);
        result = [];
    end
    if ~isempty(err)
        err.message = display_text(err);
        if nargout < 2
            error([prefix err.kind_name], '%s', err.message);
        end
    end
    varargout = {result, err};
end

function text = display_text(err)
    % The words of the Rust Display text of the error.
    field = '';
    reason = '';
    if isfield(err, 'field')
        field = err.field;
    end
    if isfield(err, 'reason')
        reason = err.reason;
    end
    switch err.kind_name
        case 'invalid_input'
            if isempty(field)
                text = ['invalid input: ' reason];
            else
                text = sprintf('invalid input %s: %s', field, reason);
            end
        case 'not_finite'
            text = 'the result is not finite in the type';
        case 'bad_std_dev'
            text = sprintf('invalid %s: %s', field, reason);
        case 'singular'
            text = 'the linear system is singular';
        case 'not_converged'
            text = sprintf('no convergence after %u steps', err.index);
        otherwise
            text = reason;
    end
end
