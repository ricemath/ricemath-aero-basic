function varargout = ricemath_aerobasic_call(name, varargin)
    % RICEMATH_AEROBASIC_CALL Calls one function of the MEX gateway by name.
    %   result = ricemath_aerobasic_call(name, in1, in2, ...) throws on a C status.
    %   [result, err] = ricemath_aerobasic_call(...) never throws for a C status:
    %   result is [] and err has status, kind_name, message and the set detail
    %   fields (argument, field, reason); on success err is [].
    %   Copyright (c) 2026 Kevin J. Rice
    prefix = 'ricemath:aerobasic:';
    try
        first = {ricemath_aerobasic_mex(name, varargin{:})};
    catch caught
        if ~strncmp(caught.identifier, prefix, numel(prefix))
            rethrow(caught);
        end
        err = error_detail(caught.identifier(numel(prefix) + 1:end), caught.message);
        if nargout < 2
            error(caught.identifier, '%s', err.message);
        end
        varargout = {[], err};
        return
    end
    varargout = first;
    if nargout > 1
        varargout{2} = [];
    end
end

function err = error_detail(kind, text)
    % The status is the kind in the low byte and the argument number above it.
    kinds = {'invalid_input', 'not_finite', 'not_converged', 'singular'};
    code = find(strcmp(kind, kinds));
    if isempty(code)
        code = 0;
    end
    tok = regexp(text, 'argument (\d+) \(([^)]*)\): (.*)$', 'tokens', 'once');
    err = struct('status', code, 'kind_name', kind, 'message', text);
    if isempty(tok)
        reason = regexprep(text, '^[^:]*: ', '');
        field = '';
    else
        argument = str2double(tok{1});
        err.status = code + 256 * argument;
        if argument > 0
            err.argument = argument;
        end
        field = tok{2};
        reason = tok{3};
    end
    if ~isempty(field)
        err.field = field;
    end
    if ~isempty(reason)
        err.reason = reason;
    end
    err.message = display_text(kind, field, reason);
end

function text = display_text(kind, field, reason)
    % The words of the Rust Display text of the error.
    switch kind
        case 'invalid_input'
            if isempty(field)
                text = ['invalid input: ' reason];
            else
                text = sprintf('invalid input %s: %s', field, reason);
            end
        case 'not_finite'
            text = 'the result is not finite in the type';
        case 'singular'
            text = 'the linear system is singular';
        case 'not_converged'
            steps = regexp(reason, '\d+', 'match', 'once');
            text = ['no convergence after ' steps ' steps'];
        otherwise
            text = reason;
    end
end
