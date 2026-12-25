function test_measured()
    % TEST_MEASURED Measured struct inputs, run through test() by run_tests.
    %   The reference rows are read from tests/data/uncertain_reference.tsv.
    %   Run from the repository root.
    %
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_measured holds only %%! blocks; run it through test()');
end

%!function r = measured(v, s)
%!  r = struct('value', v, 'std_dev', s);
%!endfunction

%!test
%! % Given plain numbers, when a function runs, then the result is a plain number.
%! r = ricemath.aerobasic.thwaites_l_cb(0.03);
%! assert(isnumeric(r) && isscalar(r));
%! [r, err] = ricemath.aerobasic.thwaites_l_cb(5);
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));
%! assert(ischar(ricemath.aerobasic.version()));

%!test
%! % Given the reference file, when measured calls run, then value, std_dev and gradient agree.
%! rows = strsplit(strtrim(fileread('tests/data/uncertain_reference.tsv')), "\n");
%! checked = 0;
%! for k = 1:numel(rows)
%!   c = strsplit(rows{k}, "\t");
%!   parts = strsplit(c{1}, ':');
%!   v = str2double(strsplit(c{3}, ','));
%!   s = str2double(strsplit(c{4}, ','));
%!   plain = num2cell(v);
%!   args = cell(1, numel(v));
%!   for i = 1:numel(v)
%!     args{i} = measured(v(i), s(i));
%!   end
%!   if numel(parts) > 1
%!     plain{end + 1} = str2double(parts{2});
%!     args{end + 1} = str2double(parts{2});
%!   end
%!   f = str2func(['ricemath.aerobasic.' parts{1}]);
%!   r = f(args{:});
%!   p = f(plain{:});
%!   if isfield(r, 'value')
%!     o = r;
%!     nominal = p;
%!   else
%!     names = fieldnames(r);
%!     name = names{str2double(c{2}) + 1};
%!     o = r.(name);
%!     nominal = p.(name);
%!   end
%!   sd = str2double(c{6});
%!   assert(o.value, nominal);
%!   assert(o.std_dev, sd, 1e-9 * max(1, abs(sd)));
%!   g = str2double(strsplit(c{5}, ','));
%!   assert(o.gradient, g, 1e-8 * max(1, max(abs(g))));
%!   checked = checked + 1;
%! end
%! assert(checked > 20);

%!test
%! % Given mixed inputs and zero deviations, then exact inputs give zero deviation.
%! r = ricemath.aerobasic.naca4_camber(measured(0.02, 0), 0.4, 0.3);
%! assert(r.yc.std_dev, 0);
%! plain = ricemath.aerobasic.naca4_camber(0.02, 0.4, 0.3);
%! assert(r.yc.value, plain.yc);
%! m = ricemath.aerobasic.naca4_camber(measured(0.02, 0.001), 0.4, 0.3);
%! assert(m.yc.std_dev > 0);
%! assert(numel(m.yc.gradient), 3);

%!test
%! % Given invalid measured inputs, then the gateway rejects them.
%! bad = {-1, Inf, NaN};
%! for i = 1:3
%!   [r, err] = ricemath.aerobasic.thwaites_l_cb(measured(0.03, bad{i}));
%!   assert(isempty(r));
%!   assert(strcmp(err.kind_name, 'bad_std_dev'));
%!   assert(! isempty(strfind(err.message, 'std_dev')));
%! end
%! [r, err] = ricemath.aerobasic.thwaites_l_cb(struct('value', {1, 2}));
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));
%! [r, err] = ricemath.aerobasic.thwaites_l_cb(measured(5, 0.01));
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));
%! [r, err] = ricemath.aerobasic.thwaites_l_cb('x');
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));

%!test
%! % Given a point near its limit, then the result comes with the near_limit warning.
%! lastwarn('');
%! r = ricemath.aerobasic.thwaites_l_cb(measured(0.099, 0.004));
%! [msg, id] = lastwarn();
%! assert(id, 'ricemath:aerobasic:near_limit');
%! assert(! isempty(strfind(msg, 'lambda')));
%! assert(r.value, ricemath.aerobasic.thwaites_l_cb(0.099));

%!test
%! % Given a corner, then the result is finite and zero deviations give zero.
%! lastwarn('');
%! r = ricemath.aerobasic.naca4_camber(0.02, measured(0.4, 0.01), measured(0.4, 0.001));
%! [msg, id] = lastwarn();
%! assert(id, 'ricemath:aerobasic:near_limit');
%! assert(isfinite(r.slope.std_dev) && all(isfinite(r.slope.gradient)));
%! z = ricemath.aerobasic.naca4_camber(0.02, measured(0.4, 0), measured(0.4, 0));
%! assert(z.slope.std_dev, 0);
%! assert(isfinite(z.yc.value));

%!test
%! % Given a jump that removes every output, then an unavailable error is raised.
%! [r, err] = ricemath.aerobasic.head_h1_cb(measured(1.6, 0.01));
%! assert(isempty(r) && strcmp(err.kind_name, 'unavailable'));
%! assert(! isempty(err.reason));
%! [r, err] = ricemath.aerobasic.naca4_thickness(0.12, measured(0, 0.001), 0);
%! assert(isempty(r) && strcmp(err.kind_name, 'unavailable'));

%!test
%! % Given an exact argument that is a struct, then the gateway rejects it.
%! [r, err] = ricemath.aerobasic.naca4_thickness(0.12, 0.3, measured(0, 0));
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));

%!test
%! % Given the four uncertain airspeed functions, then values match plain and invalid inputs fail.
%! a = {measured(13861.45, 30.0), measured(26436.0, 40.0)};
%! r1 = ricemath.aerobasic.mach_from_impact_pressure(a{:});
%! assert(r1.value, ricemath.aerobasic.mach_from_impact_pressure(13861.45, 26436.0));
%! assert(r1.std_dev > 0);
%! r2 = ricemath.aerobasic.cas_from_mach(measured(0.8, 0.01), measured(26436.0, 50.0));
%! assert(r2.value, ricemath.aerobasic.cas_from_mach(0.8, 26436.0));
%! assert(r2.std_dev > 0);
%! a = {measured(150.0, 1.0), measured(26436.0, 100.0), measured(223.15, 1.0)};
%! r3 = ricemath.aerobasic.tas_from_cas(a{:});
%! assert(r3.value, ricemath.aerobasic.tas_from_cas(150.0, 26436.0, 223.15));
%! assert(r3.std_dev > 0);
%! a = {measured(223.15, 0.5), measured(0.8, 0.01), measured(0.9, 0.02)};
%! r4 = ricemath.aerobasic.total_temperature(a{:});
%! assert(r4.value, ricemath.aerobasic.total_temperature(223.15, 0.8, 0.9));
%! assert(r4.std_dev > 0);
%! a = {measured(-1.0, 1.0), measured(26436.0, 1.0)};
%! [r, err] = ricemath.aerobasic.mach_from_impact_pressure(a{:});
%! assert(isempty(r) && strcmp(err.kind_name, 'invalid_input'));
%! a = {measured(0.0, 1.0), measured(26436.0, 1.0)};
%! [r, err] = ricemath.aerobasic.mach_from_impact_pressure(a{:});
%! assert(isempty(r) && strcmp(err.kind_name, 'unavailable'));
