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
%! % Rust bits from three modules, including the single precision C export.
%! names = {'naca4_camber', 'joukowski_point', 'thin_naca4'};
%! fields = {{'yc', 'slope'}, {'x', 'y'}, {'alpha_l0', 'cl', 'cm_le', 'cm_c4'}};
%! numbers = [2, 5, 15];
%! for precision = {'f64', 'f32'}
%!   for k = 1:numel(names)
%!     [a, e] = fixture_row(precision{1}, numbers(k));
%!     if strcmp(precision{1}, 'f32')
%!       a = single(a);
%!     end
%!     r = feval(['ricemath.aerobasic.' names{k}], a(1), a(2), a(3));
%!     got = cellfun(@(f) r.(f), fields{k});
%!     assert(isa(got, class(a)));
%!     assert_bits(got, e);
%!   end
%! end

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
%! here = fileparts(which('test_part1'));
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
