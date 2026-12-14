function test_part1()
    % TEST_PART1 Tests of the gateway and the wrappers; run by run_tests with test().
    %   Expected bits come from the native fixture results (RICEMATH_AERO_BASIC_RESULTS),
    %   written by one run of the Rust example fixture_results.
    %
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_part1 holds only %%! blocks; run it through test()');
end

%!function [args, expected] = fixture_row(type, number)
%!  path = getenv('RICEMATH_AERO_BASIC_RESULTS');
%!  assert(~isempty(path), 'RICEMATH_AERO_BASIC_RESULTS is not set');
%!  lines = strsplit(fileread(path), "\n");
%!  for k = 1:numel(lines)
%!    cols = strsplit(lines{k}, "\t");
%!    if numel(cols) >= 7 && strcmp(cols{1}, 'R') && strcmp(cols{2}, type) ...
%!        && str2double(cols{3}) == number && strcmp(cols{7}, '0')
%!      args = hex_values(cols{5});
%!      expected = hex_values(cols{6});
%!      return;
%!    end
%!  end
%!  error('no fixture row %s %d', type, number);
%!endfunction
%!function v = hex_values(text)
%!  parts = strsplit(text, ',');
%!  v = zeros(1, numel(parts));
%!  for k = 1:numel(parts)
%!    s = parts{k};
%!    v(k) = typecast(uint32([hex2dec(s(9:16)), hex2dec(s(1:8))]), 'double');
%!  end
%!endfunction
%!function assert_bits(got, want)
%!  assert(isequal(typecast(double(got(:)'), 'uint64'), typecast(double(want(:)'), 'uint64')));
%!endfunction

%!test
%! % naca4 module: naca4_camber (function 2)
%! [a, e] = fixture_row('f64', 2);
%! r = ricemath.aerobasic.naca4_camber(a(1), a(2), a(3));
%! assert_bits([r.yc, r.slope], e);

%!test
%! % joukowski module: joukowski_point (function 5)
%! [a, e] = fixture_row('f64', 5);
%! r = ricemath.aerobasic.joukowski_point(a(1), a(2), a(3));
%! assert_bits([r.x, r.y], e);

%!test
%! % thin-airfoil module: thin_naca4 (function 15)
%! [a, e] = fixture_row('f64', 15);
%! r = ricemath.aerobasic.thin_naca4(a(1), a(2), a(3));
%! assert_bits([r.alpha_l0, r.cl, r.cm_le, r.cm_c4], e);

%!test
%! % single input calls the _f32 export and gives single
%! [a, e] = fixture_row('f32', 2);
%! r = ricemath.aerobasic.naca4_camber(single(a(1)), single(a(2)), single(a(3)));
%! assert(isa(r.yc, 'single'));
%! assert_bits([r.yc, r.slope], e);

%!test
%! % broadcast keeps the input shape
%! [a, e] = fixture_row('f64', 2);
%! m = repmat(a(1), 2, 3);
%! r = ricemath.aerobasic.naca4_camber(m, a(2), a(3));
%! assert(size(r.yc), [2 3]);
%! assert(size(r.slope), [2 3]);
%! assert_bits(r.slope(:, 3)', [e(2), e(2)]);

%!test
%! % an invalid input throws the identifier of its status kind
%! try
%!   ricemath.aerobasic.naca4_thickness(-1, 0.5, 0);
%!   error('no error was thrown');
%! catch err
%!   assert(err.identifier, 'ricemath:aerobasic:invalid_input');
%! end

%!test
%! % the version equals the version of Cargo.toml
%! here = fileparts(mfilename('fullpath'));
%! text = fileread(fullfile(here, '..', '..', 'Cargo.toml'));
%! tok = regexp(text, '\nversion\s*=\s*"([^"]+)"', 'tokens', 'once');
%! assert(ricemath.aerobasic.version(), tok{1});

%!test
%! % every bound function has a wrapper
%! names = ricemath_aerobasic_mex('functions');
%! assert(numel(names) > 0);
%! for k = 1:numel(names)
%!   assert(exist(['ricemath.aerobasic.' names{k}]) > 0 ...
%!          || ~isempty(which(['ricemath.aerobasic.' names{k}])));
%! end
