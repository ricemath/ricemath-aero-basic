function test_replay()
    % TEST_REPLAY Replays every fixture row of the native results through the wrappers.
    %   The native results file (RICEMATH_AERO_BASIC_RESULTS) holds one R line per
    %   fixture row and one END line; status, result bits and detail field must match.
    %
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_replay holds only %%! blocks; run it through test()');
end

%!function path = results_path()
%!  path = getenv('RICEMATH_AERO_BASIC_RESULTS');
%!  if isempty(path)
%!    error('RICEMATH_AERO_BASIC_RESULTS is not set');
%!  end
%!endfunction
%!function names = function_names()
%!  names = {'solve_dense', 'naca4_thickness', 'naca4_camber', 'naca4_surface', ...
%!           'naca4_thickness_max', 'joukowski_point', 'joukowski_lift', 'joukowski_cp', ...
%!           'lifting_line', 'elliptic_wing', 'naca5_constants', 'naca5_camber', ...
%!           'naca5_surface', 'naca4_nodes', 'hess_smith', 'thin_naca4', ...
%!           'thin_naca4_fourier', 'vlm', ...
%!           'thwaites_theta', 'thwaites_lambda', 'thwaites_l_cb', ...
%!           'thwaites_h_cb', 'kp_delta_star_ratio', 'kp_theta_ratio', ...
%!           'kp_wall_shear_parameter', 'head_h1_cb', 'head_entrainment_f_cb', ...
%!           'ludwieg_tillmann_cf'};
%!endfunction
%!function v = hex_values(text)
%!  % A field of only "-" is no value: it gives an empty list, never a hex number.
%!  if strcmp(text, '-')
%!    v = zeros(1, 0);
%!    return
%!  end
%!  parts = strsplit(text, ',');
%!  v = zeros(1, numel(parts));
%!  for k = 1:numel(parts)
%!    s = parts{k};
%!    v(k) = typecast(uint32([hex2dec(s(9:16)), hex2dec(s(1:8))]), 'double');
%!  end
%!endfunction
%!function text = hex_text(values)
%!  % The 16 digit bit text of each value, as the native producer writes it.
%!  if isempty(values)
%!    text = '-';
%!    return
%!  end
%!  words = typecast(double(values(:)'), 'uint32');
%!  parts = cell(1, numel(values));
%!  for k = 1:numel(values)
%!    parts{k} = sprintf('%08x%08x', words(2 * k), words(2 * k - 1));
%!  end
%!  text = strjoin(parts, ',');
%!endfunction
%!function [r, err] = call_row(name, a)
%!  % Calls the public wrapper of one function with the arguments of one row.
%!  f = str2func(['ricemath.aerobasic.' name]);
%!  switch name
%!    case 'solve_dense'
%!      [r, err] = f(a, floor(sqrt(numel(a))));
%!    case 'lifting_line'
%!      [r, err] = f(a(1), a(2), a(3), a(4), a(5), a(6));
%!    case 'naca4_nodes'
%!      [r, err] = f(a(1), a(2), a(3), a(4), a(5) + 1);
%!    case 'hess_smith'
%!      [r, err] = f(a(2:end), a(1));
%!    case 'thwaites_theta'
%!      n = (numel(a) - 1) / 2;
%!      [r, err] = f(a(2:1+n), a(2+n:end), a(1));
%!    case 'vlm'
%!      [r, err] = f(a(1), a(2), a(3), a(4), a(5));
%!    otherwise
%!      c = num2cell(a);
%!      [r, err] = f(c{:});
%!  end
%!endfunction
%!function v = flat(r)
%!  if isstruct(r)
%!    names = fieldnames(r);
%!    v = [];
%!    for k = 1:numel(names)
%!      v = [v; r.(names{k})(:)];
%!    end
%!  else
%!    v = r(:);
%!  end
%!endfunction
%!function [diffs, rows, finish, seen] = replay()
%!  lines = strsplit(fileread(results_path()), "\n");
%!  names = function_names();
%!  diffs = {};
%!  rows = 0;
%!  finish = -1;
%!  seen = false(2, numel(names));
%!  for k = 1:numel(lines)
%!    f = strsplit(lines{k}, "\t", 'collapsedelimiters', false);
%!    if strncmp(lines{k}, 'END ', 4)
%!      finish = str2double(lines{k}(5:end));
%!      continue
%!    elseif isempty(lines{k})
%!      continue
%!    elseif ~strcmp(f{1}, 'R') || numel(f) ~= 8
%!      diffs{end + 1} = sprintf('line %d: invalid record', k);
%!      continue
%!    end
%!    rows = rows + 1;
%!    number = str2double(f{3});
%!    assert(any(strcmp(f{2}, {'f64', 'f32'})), 'line %d: invalid precision', k);
%!    assert(number >= 0 && number < numel(names) && fix(number) == number);
%!    p = 1 + strcmp(f{2}, 'f32');
%!    seen(p, number + 1) = true;
%!    a = hex_values(f{5});
%!    if p == 2
%!      a = single(a);
%!    end
%!    [r, err] = call_row(names{number + 1}, a);
%!    where = sprintf('line %d, %s', k, names{number + 1});
%!    if isempty(err)
%!      status = 0;
%!      field = '-';
%!      got = hex_text(flat(r));
%!    else
%!      status = err.status;
%!      field = '-';
%!      if isfield(err, 'field')
%!        field = err.field;
%!      end
%!      got = '-';
%!    end
%!    if status ~= str2double(f{7}) || ~strcmp(field, f{8})
%!      diffs{end + 1} = sprintf('%s: status %d %s, native %s %s', ...
%!                                 where, status, field, f{7}, f{8});
%!    elseif ~strcmp(got, f{6})
%!      diffs{end + 1} = sprintf('%s: bits %s, native %s', where, got, f{6});
%!    end
%!  end
%!endfunction
%!test
%! % Given the results file, every R line has the same status, bits and detail field.
%! [diffs, rows, finish, seen] = replay();
%! printf('replayed %d lines, END %d, %d differences\n', rows, finish, numel(diffs));
%! for k = 1:min(10, numel(diffs))
%!   printf('%s\n', diffs{k});
%! end
%! assert(numel(diffs), 0);
%! assert(rows, finish);
%! assert(all(seen(:)), true);
%! assert(sort(ricemath_aerobasic_mex('functions')), sort(function_names()'));
%!test
%! % Given the variable unset, the test fails with a message naming it.
%! saved = getenv('RICEMATH_AERO_BASIC_RESULTS');
%! setenv('RICEMATH_AERO_BASIC_RESULTS', '');
%! try
%!   results_path();
%!   setenv('RICEMATH_AERO_BASIC_RESULTS', saved);
%!   error('no error was thrown');
%! catch caught
%!   setenv('RICEMATH_AERO_BASIC_RESULTS', saved);
%!   assert(~isempty(strfind(caught.message, 'RICEMATH_AERO_BASIC_RESULTS')));
%! end
%!test
%! % A dash field is none, never a hex number.
%! assert(isempty(hex_values('-')));
%! assert(hex_text([]), '-');
