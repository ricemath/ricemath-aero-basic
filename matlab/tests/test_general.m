function test_general()
    % TEST_GENERAL Replays expanded wing references through the MEX boundary.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_general holds only %%! blocks; run it through test()');
end

%!test
%! % Given independent wing references, both precisions meet the Rust bounds.
%! lines = strsplit(fileread('tests/data/vlm_general.tsv'), "\n");
%! for single_precision = [false, true]
%!   for k = 1:numel(lines)
%!     f = strsplit(lines{k}, "\t");
%!     if numel(f) ~= 5 || ~strcmp(f{1}, 'vlm_general')
%!       continue;
%!     end
%!     if single_precision && strcmp(f{2}, 'converge_16')
%!       continue;
%!     end
%!     a = strsplit(f{3}, ',');
%!     v = cellfun(@str2double, a(1:7));
%!     ref = cellfun(@str2double, a(9:10));
%!     slopes = [];
%!     if ~strcmp(a{11}, '-')
%!       slopes = cellfun(@str2double, strsplit(a{11}, ';'));
%!     end
%!     if single_precision
%!       v = single(v);
%!     end
%!     r = ricemath.aerobasic.vlm_general(v(1), v(2), v(3), v(4), ...
%!         v(6), v(7), double(strcmp(a{8}, 'cosine')), v(5), slopes, ref);
%!     got = [r.CL, r.CDi, r.CM];
%!     oracle = str2double(f{5});
%!     tol = 1e-10;
%!     if single_precision
%!       tol = 2e-3;
%!     end
%!     assert(abs(double(got(str2double(f{4}) + 1)) - oracle) < tol * max(abs(oracle), 1e-3));
%!   end
%! end
%!test
%! % Given full-span linear references, both precisions meet each row's bound.
%! lines = strsplit(fileread('tests/data/lifting_line_general.tsv'), "\n");
%! for single_precision = [false, true]
%!   for k = 1:numel(lines)
%!     f = strsplit(lines{k}, "\t");
%!     if numel(f) ~= 8 || ~strcmp(f{1}, 'lifting_line_general')
%!       continue;
%!     end
%!     a = cellfun(@str2double, strsplit(f{4}, ','));
%!     epsilon = eps;
%!     if single_precision
%!       a = single(a);
%!       epsilon = double(eps('single'));
%!     end
%!     r = ricemath.aerobasic.lifting_line_general(a(1), a(2), a(5:end), a(3));
%!     got = [r.CL, r.CDi, r.Cl];
%!     oracle = str2double(f{6});
%!     bound = str2double(f{8}) * epsilon * max(abs(oracle), .01);
%!     assert(abs(double(got(str2double(f{5}) + 1)) - oracle) <= bound);
%!   end
%! end
%!test
%! % Given invalid geometry, each new adapter reports the input error.
%! [r, err] = ricemath.aerobasic.vlm_general(6, 1, 0, .1, 3, 1, 0, 0, [], [0, 0]);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
%! [r, err] = ricemath.aerobasic.lifting_line_general(-1, .4, [.1], 6);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
