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
%!   if numel(f) < 8 || ~strcmp(f{1}, 'R') || ~strcmp(f{8}, '0')
%!     continue;
%!   end
%!   j = find(strcmp(names, f{4}));
%!   p = 1 + strcmp(f{2}, 'f32');
%!   if isempty(j) || seen(p, j)
%!     continue;
%!   end
%!   a = values(f{6});
%!   want = values(f{7});
%!   n = str2double(regexp(f{5}, '\d+$', 'match', 'once'));
%!   te = double(strncmp(f{5}, 'closed', 6));
%!   if p == 2
%!     a = single(a);
%!   end
%!   switch names{j}
%!     case 'solve_dense'
%!       got = ricemath.aerobasic.solve_dense(a, n);
%!     case 'lifting_line'
%!       r = ricemath.aerobasic.lifting_line(a(1), a(2), a(3), a(4), a(5), n);
%!       got = [r.CL; r.CDi; r.e];
%!     case 'naca4_nodes'
%!       got = ricemath.aerobasic.naca4_nodes(a(1), a(2), a(3), te, n + 1);
%!     case 'hess_smith'
%!       nodes = ricemath.aerobasic.naca4_nodes(a(1), a(2), a(3), te, n + 1);
%!       r = ricemath.aerobasic.hess_smith(nodes, a(4));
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
