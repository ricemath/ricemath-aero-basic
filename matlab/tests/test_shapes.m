function test_shapes()
    % TEST_SHAPES Slice and buffer wrappers, run through test() by run_tests.
    %   Expected bits are from one run of the Rust fixture_results example.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_shapes holds only %%! blocks; run it through test()');
end

%!function v = values(text)
%!  parts = strsplit(text, ',');
%!  v = zeros(1, numel(parts));
%!  for k = 1:numel(parts)
%!    s = parts{k};
%!    v(k) = typecast(uint32([hex2dec(s(9:16)), hex2dec(s(1:8))]), 'double');
%!  end
%!endfunction
%!test
%! % Given native Rust results, every slice wrapper returns the same bits.
%! rows = strsplit(fileread(getenv('RICEMATH_AERO_BASIC_RESULTS')), "\n");
%! names = {'solve_dense', 'lifting_line', 'naca4_nodes', 'hess_smith', 'vlm'};
%! seen = zeros(2, numel(names));
%! for k = 1:numel(rows)
%!   f = strsplit(rows{k}, "\t", 'collapsedelimiters', false);
%!   if numel(f) < 8 || ~strcmp(f{1}, 'R') || ~strcmp(f{7}, '0')
%!     continue;
%!   end
%!   j = find([0, 8, 13, 14, 17] == str2double(f{3}));
%!   p = 1 + strcmp(f{2}, 'f32');
%!   if isempty(j) || seen(p, j)
%!     continue;
%!   end
%!   a = values(f{5});
%!   want = values(f{6});
%!   n = a(end);
%!   if p == 2
%!     a = single(a);
%!   end
%!   switch names{j}
%!     case 'solve_dense'
%!       got = ricemath.aerobasic.solve_dense(a, floor(sqrt(numel(a))));
%!     case 'lifting_line'
%!       r = ricemath.aerobasic.lifting_line(a(1), a(2), a(3), a(4), a(5), n);
%!       got = [r.CL; r.CDi; r.e];
%!     case 'naca4_nodes'
%!       got = ricemath.aerobasic.naca4_nodes(a(1), a(2), a(3), a(4), n + 1);
%!     case 'hess_smith'
%!       nodes = a(2:end);
%!       r = ricemath.aerobasic.hess_smith(nodes, a(1));
%!       got = [r.cl_circulation; r.cl_pressure; r.cm_origin; r.cp];
%!     case 'vlm'
%!       r = ricemath.aerobasic.vlm(a(1), a(2), a(3), a(4), n);
%!       got = [r.CL; r.CDi];
%!   end
%!   assert(isa(got, class(a)));
%!   assert(size(got), [numel(want), 1]);
%!   assert(typecast(double(got(:)'), 'uint64'), typecast(want, 'uint64'));
%!   seen(p, j) = 1;
%! end
%! assert(seen, ones(2, numel(names)));
%!test
%! % Given bad lengths, each wrapper throws the C error kind identifier.
%! calls = {@() ricemath.aerobasic.solve_dense([], 1), ...
%!          @() ricemath.aerobasic.lifting_line(8, 1, .05, 0, 6, 0), ...
%!          @() ricemath.aerobasic.naca4_nodes(0, 0, .12, 0, 4), ...
%!          @() ricemath.aerobasic.hess_smith([], .05), ...
%!          @() ricemath.aerobasic.vlm(8, 1, 0, .05, 3)};
%! for k = 1:numel(calls)
%!   try
%!     calls{k}();
%!     error('no error was thrown');
%!   catch err
%!     assert(err.identifier, 'ricemath:aerobasic:invalid_input');
%!   end
%! end
%!test
%! % Given the generator, no declarations remain skipped.
%! [status, skipped] = system('python3 -I tools/matlab/gen_mex.py --list-skipped');
%! assert(status, 0);
%! assert(isempty(strtrim(skipped)));
%!test
%! % Given a row or column vector, solve copies the input and returns a column.
%! a = [2, 1, 5, 1, 3, 10];
%! saved = a;
%! r = ricemath.aerobasic.solve_dense(a, 2);
%! assert(a, saved);
%! assert(r, ricemath.aerobasic.solve_dense(a', 2));
%! assert(size(r), [2, 1]);
%! mixed = ricemath.aerobasic.solve_dense(a, single(2));
%! assert(isa(mixed, 'single'));
%! assert(double(mixed), r);
%!test
%! % Given malformed vectors or counts, reject before allocating or dropping values.
%! calls = {@() ricemath.aerobasic.solve_dense(ones(2), 1), ...
%!          @() ricemath.aerobasic.solve_dense(sparse([1, 2]), 1), ...
%!          @() ricemath.aerobasic.solve_dense([1, 2i], 1), ...
%!          @() ricemath.aerobasic.solve_dense([1, 2], 2^53), ...
%!          @() ricemath.aerobasic.naca4_nodes(0, 0, .12, 0, 100002), ...
%!          @() ricemath.aerobasic.hess_smith(ones(1, 9), .05), ...
%!          @() ricemath.aerobasic.vlm(8, 1, 0, .05, 2.5), ...
%!          @() ricemath.aerobasic.lifting_line(8, 1, .05, 0, 6, Inf)};
%! for k = 1:numel(calls)
%!   try
%!     calls{k}();
%!     error('no error was thrown');
%!   catch err
%!     assert(err.identifier, 'ricemath:aerobasic:invalid_input');
%!   end
%! end
