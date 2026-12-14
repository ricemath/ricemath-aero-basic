function test_errors()
    % TEST_ERRORS Tests of the two output error form, one error per kind of the fixtures.
    %   [result, err] = f(...) never throws for a C status; result = f(...) throws.
    %
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_errors holds only %%! blocks; run it through test()');
end

%!test
%! % Given an invalid input, the two output form gives err with the detail fields.
%! [r, err] = ricemath.aerobasic.naca4_thickness(-1, 0.5, 0);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
%! assert(err.field, 't');
%! assert(bitand(err.status, 255), 1);
%! assert(bitshift(err.status, -8), 1);
%! assert(err.argument, 1);
%! assert(~isempty(err.reason));
%! assert(~isempty(strfind(err.message, 'invalid input t: ')));
%!test
%! % Given success, err is empty.
%! [r, err] = ricemath.aerobasic.naca4_thickness(0.12, 0.5, 0);
%! assert(isnumeric(r));
%! assert(isempty(err));
%!test
%! % Given the invalid input, the one output form throws the kind identifier.
%! try
%!   r = ricemath.aerobasic.naca4_thickness(-1, 0.5, 0);
%!   error('no error was thrown');
%! catch caught
%!   assert(caught.identifier, 'ricemath:aerobasic:invalid_input');
%!   assert(~isempty(strfind(caught.message, 'invalid input t: ')));
%! end
%!test
%! % Given a singular system, the kind is singular and the status holds its code.
%! [r, err] = ricemath.aerobasic.solve_dense(zeros(1, 6), 2);
%! assert(isempty(r));
%! assert(err.kind_name, 'singular');
%! assert(bitand(err.status, 255), 4);
%! assert(err.message, 'the linear system is singular');
%! try
%!   r = ricemath.aerobasic.solve_dense(zeros(1, 6), 2);
%!   error('no error was thrown');
%! catch caught
%!   assert(caught.identifier, 'ricemath:aerobasic:singular');
%! end
%!test
%! % Given a result that is not finite, the kind is not_finite and no field is set.
%! [r, err] = ricemath.aerobasic.lifting_line(6, 1, 0, 0, 6, 4);
%! assert(isempty(r));
%! assert(err.kind_name, 'not_finite');
%! assert(bitand(err.status, 255), 2);
%! assert(~isfield(err, 'field'));
%! assert(err.message, 'the result is not finite in the type');
%!test
%! % Given an integer argument that is not an integer, the two output form does not throw.
%! [r, err] = ricemath.aerobasic.vlm(8, 1, 0, .05, 2.5);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');

%!test
%! % Given a non-finite result, both forms preserve its complete C detail.
%! [r, err] = ricemath.aerobasic.lifting_line(6, 1, 0, 0, 6, 4);
%! assert(isempty(r));
%! assert(err.status, 2);
%! assert(~isfield(err, 'argument'));
%! assert(err.reason, 'the result is not finite in the type');
%! try
%!   r = ricemath.aerobasic.lifting_line(6, 1, 0, 0, 6, 4);
%!   error('no error was thrown');
%! catch caught
%!   assert(caught.identifier, 'ricemath:aerobasic:not_finite');
%!   assert(caught.message, err.message);
%! end
%!test
%! % Given a singular result without an argument, no argument detail is set.
%! [r, err] = ricemath.aerobasic.solve_dense([0, 0, 0, 0, 0, 0], 2);
%! assert(isempty(r));
%! assert(err.status, 4);
%! assert(~isfield(err, 'argument'));
%! assert(~isfield(err, 'field'));
%! assert(err.reason, 'the linear system is singular');

%!test
%! % Given a C failure, the gateway returns the complete status without throwing.
%! [r, err] = ricemath_aerobasic_mex('naca4_thickness', -1, .5, 0);
%! assert(isempty(r));
%! assert(err.status, 257);
%! assert(err.field, 't');
%! assert(err.reason, 'must be finite and greater than 0');
%! [r, err] = ricemath_aerobasic_mex('naca4_thickness', .12, .5, 0);
%! assert(isnumeric(r));
%! assert(isempty(err));

%!test
%! % Given single inputs, both forms preserve the C kind, status and Display text.
%! calls = {@() ricemath.aerobasic.naca4_thickness(single(NaN), .5, 0), ...
%!          @() ricemath.aerobasic.solve_dense(zeros(1, 6, 'single'), 2), ...
%!          @() ricemath.aerobasic.lifting_line(single(6), 1, 0, 0, 6, 4)};
%! statuses = [257, 4, 2];
%! for k = 1:numel(calls)
%!   [r, err] = calls{k}();
%!   assert(isempty(r));
%!   assert(err.status, statuses(k));
%!   try
%!     r = calls{k}();
%!     error('no error was thrown');
%!   catch caught
%!     assert(caught.identifier, ['ricemath:aerobasic:' err.kind_name]);
%!     assert(caught.message, err.message);
%!   end
%! end
