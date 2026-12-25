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
%!           'ludwieg_tillmann_cf', 'naca5_reflex_constants', ...
%!           'naca5_reflex_camber', 'naca5_reflex_surface', ...
%!           'naca6_mean_line', 'naca6_mean_line_g_h'};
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
%!    % Wasm reserves two expanded wing slots before the new section families.
%!    if number >= 30
%!      number = number - 2;
%!    end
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
%! % Expanded wing references are replayed in test_general.m.
<<<<<<< HEAD
%! % The atmosphere functions are replayed in test_atmosphere.m.
%! expected = [function_names(), {'vlm_general', 'lifting_line_general', ...
%!             'lifting_line_nonlinear', 'standard_atmosphere', ...
%!             'geopotential_altitude', 'geometric_altitude', 'pressure_altitude', ...
%!             'density_altitude', 'prandtl_glauert'}];
=======
%! airspeed = {...
%!   'cas_from_mach', 'cas_from_mach_at_altitude', 'cas_from_tas', 'cas_from_tas_at_altitude',...
%!   'compressibility_ratio', 'dynamic_pressure', 'dynamic_pressure_at_altitude',...
%!   'dynamic_pressure_from_tas', 'dynamic_pressure_gamma', 'eas_from_cas',...
%!   'eas_from_cas_at_altitude', 'eas_from_mach', 'eas_from_tas', 'feet_to_m',...
%!   'impact_pressure', 'impact_pressure_at_altitude', 'impact_pressure_gamma',...
%!   'kinematic_viscosity', 'knots_to_ms', 'mach_from_cas', 'mach_from_cas_at_altitude',...
%!   'mach_from_impact_pressure', 'mach_from_impact_pressure_gamma', 'mach_from_tas',...
%!   'reynolds_number', 'reynolds_per_length', 'static_temperature', 'sutherland_viscosity',...
%!   'tas_from_cas', 'tas_from_cas_at_altitude', 'tas_from_eas', 'tas_from_mach',...
%!   'tas_from_mach_at_altitude', 'total_temperature'}';
%! expected = [function_names(), ...
%!             {'vlm_general', 'lifting_line_general', 'lifting_line_nonlinear'}, ...
%!             airspeed(:)'];
>>>>>>> df7cd2faf97f9a41b4609edb21787399ff6c9da8
%! assert(sort(ricemath_aerobasic_mex('functions')), sort(expected'));
%!function rows = bl_rows()
%!  % Oracle rows of the boundary-layer functions, as {function, args, value}; the fixture is the
%!  % mpmath reference that the Rust tests of this part compare with (relative 1e-12).
%!  rows = {};
%!  lines = strsplit(fileread('tests/fixtures/x38_boundary_layer.tsv'), "\n");
%!  for k = 1:numel(lines)
%!    f = strsplit(lines{k}, "\t");
%!    if isempty(lines{k}) || lines{k}(1) == '#' || numel(f) ~= 4 || strcmp(f{1}, 'function')
%!      continue
%!    end
%!    rows(end + 1, :) = {f{1}, str2double(strsplit(f{3}, ',')), str2double(f{4})};
%!  end
%!  % Closed forms of tests/thwaites_kph.rs and the documented points of src/thwaites.rs.
%!  rows(end + 1, :) = {'kp_delta_star_ratio', 0, 3 / 10};
%!  rows(end + 1, :) = {'kp_theta_ratio', 0, 37 / 315};
%!  rows(end + 1, :) = {'kp_wall_shear_parameter', 0, 2};
%!  rows(end + 1, :) = {'kp_wall_shear_parameter', -12, 0};
%!  rows(end + 1, :) = {'thwaites_lambda', [sqrt(0.075 * 1e-5 / 2), 1e-5, 2], 0.075};
%!  rows(end + 1, :) = {'thwaites_h_cb', 0, 2.59};
%!endfunction
%!test
%! % Given the ten boundary-layer functions, each has a row and agrees with the Rust result.
%! ten = {'thwaites_theta', 'thwaites_lambda', 'thwaites_l_cb', 'thwaites_h_cb', ...
%!        'kp_delta_star_ratio', 'kp_theta_ratio', 'kp_wall_shear_parameter', ...
%!        'head_h1_cb', 'head_entrainment_f_cb', 'ludwieg_tillmann_cf'};
%! seen = false(1, numel(ten));
%! rows = bl_rows();
%! for k = 1:size(rows, 1)
%!   name = rows{k, 1};
%!   a = rows{k, 2};
%!   want = rows{k, 3};
%!   [r, err] = call_row(name, a);
%!   assert(isempty(err), name);
%!   tol = 1e-12 * abs(want) + 1e-15;
%!   if strcmp(name, 'thwaites_h_cb')
%!     tol = 0.02;
%!   end
%!   assert(abs(r - want) <= tol, sprintf('%s row %d: %.17g, want %.17g', name, k, r, want));
%!   seen(strcmp(name, ten)) = true;
%! end
%! % Flat plate: Blasius theta = 0.664 sqrt(nu x / U) within 2 percent, as the Rust doc test.
%! [th, err] = ricemath.aerobasic.thwaites_theta([0, 0.5, 1], [10, 10, 10], 1.5e-5);
%! assert(isempty(err));
%! assert(abs(th / (0.664 * sqrt(1.5e-5 / 10)) - 1) < 0.02);
%! seen(1) = true;
%! missing = ten(~seen);
%! assert(isempty(missing), ['no replay row for ' strjoin(missing, ', ')]);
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
%!test
%! % Given the reference file of the airspeed and viscosity functions, when each row is replayed
%! % through the wrapper, then the result agrees with the mpmath value to a relative 1e-12.
%! lines = strsplit(fileread('tests/fixtures/airspeed.tsv'), "\n");
%! rows = 0;
%! for k = 1:numel(lines)
%!   f = strsplit(lines{k}, "\t");
%!   if isempty(lines{k}) || lines{k}(1) == '#' || numel(f) ~= 4 || strcmp(f{1}, 'function')
%!     continue
%!   end
%!   want = str2double(f{4});
%!   [r, err] = call_row(f{1}, str2double(strsplit(f{3}, ',')));
%!   assert(isempty(err), f{1});
%!   assert(abs(r - want) <= 1e-12 * abs(want) + 1e-300, sprintf('%s row %d', f{1}, k));
%!   rows = rows + 1;
%! end
%! assert(rows > 1000);
%!test
%! % Given a negative pressure, when impact_pressure is called,
%! % then an invalid_input error is returned.
%! [r, err] = ricemath.aerobasic.impact_pressure(0.8, -1);
%! assert(isempty(r));
%! assert(err.status ~= 0);
%! assert(strcmp(err.kind_name, 'invalid_input'));
