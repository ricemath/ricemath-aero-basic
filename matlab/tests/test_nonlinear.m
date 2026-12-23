function test_nonlinear()
    % TEST_NONLINEAR Replays nonlinear lifting-line references through the MEX boundary.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_nonlinear holds only %%! blocks; run it through test()');
end

%!test
%! % Given independent nonlinear references, both precisions meet the Rust bounds.
%! lines = strsplit(fileread('tests/data/lifting_line_general.tsv'), "\n");
%! rows = 0;
%! for single_precision = [false, true]
%!   for k = 1:numel(lines)
%!     f = strsplit(lines{k}, "\t");
%!     if numel(f) ~= 8 || ~strcmp(f{1}, 'lifting_line_nonlinear')
%!       continue;
%!     end
%!     a = cellfun(@str2double, strsplit(f{4}, ','));
%!     epsilon = eps;
%!     if single_precision
%!       a = single(a);
%!       epsilon = double(eps('single'));
%!     end
%!     curve = @(station, angle) a(3) * angle / (1 + a(4) * angle^2);
%!     r = ricemath.aerobasic.lifting_line_nonlinear(a(1), a(2), a(5:end), curve, ...
%!         0.025, epsilon / 2, 20000);
%!     got = [r.CL, r.CDi, r.Cl];
%!     oracle = str2double(f{6});
%!     bound = str2double(f{8}) * epsilon * max(abs(oracle), .01);
%!     assert(abs(double(got(str2double(f{5}) + 1)) - oracle) <= bound);
%!     rows = rows + 1;
%!   end
%! end
%! assert(rows, 84);
%!test
%! % Given invalid input, the gateway reports the input error without throwing past C.
%! curve = @(station, angle) 6 * angle;
%! [r, err] = ricemath.aerobasic.lifting_line_nonlinear(-1, .4, [.1], curve, .1, 1e-10, 10);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
%! [r, err] = ricemath.aerobasic.lifting_line_nonlinear(8, .4, [.1], curve, 2, 1e-10, 10);
%! assert(err.kind_name, 'invalid_input');
%!test
%! % Given a section function that raises an error, the error is reported and does not cross C.
%! bad = @(station, angle) error('boom');
%! ok = false;
%! try
%!   ricemath.aerobasic.lifting_line_nonlinear(8, .4, [.1, .2], bad, .1, 1e-10, 10);
%! catch caught
%!   ok = strcmp(caught.identifier, 'ricemath:aerobasic:callback');
%! end
%! assert(ok);
%!test
%! % Given a section function with a nonscalar result, the call fails with the callback kind.
%! bad = @(station, angle) [1, 2];
%! ok = false;
%! try
%!   ricemath.aerobasic.lifting_line_nonlinear(8, .4, [.1, .2], bad, .1, 1e-10, 10);
%! catch caught
%!   ok = strcmp(caught.identifier, 'ricemath:aerobasic:callback');
%! end
%! assert(ok);
