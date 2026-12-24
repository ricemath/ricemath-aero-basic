function test_naca_families()
    % TEST_NACA_FAMILIES Replays independent NACA reference files in both precisions.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_naca_families holds only %%! blocks; run it through test()');
end

%!test
%! % Given NACA references, when each precision runs, then every bound holds.
%! count = 0;
%! for file = {'naca5_reflexed', 'naca6'}
%!   fid = fopen(fullfile('tests', 'data', [file{1} '.tsv']), 'r');
%!   assert(fid >= 0);
%!   while true
%!     line = fgetl(fid);
%!     if ~ischar(line)
%!       break;
%!     end
%!     if line(1) == '#' || strncmp(line, 'function', 8)
%!       continue;
%!     end
%!     f = strsplit(line, char(9));
%!     a = sscanf(strrep(f{3}, ',', ' '), '%f')';
%!     fn = str2func(['ricemath.aerobasic.' f{1}]);
%!     for precision = {'double', 'single'}
%!       args = num2cell(cast(a, precision{1}));
%!       r = fn(args{:});
%!       fields = fieldnames(r);
%!       got = double(r.(fields{str2double(f{4}) + 1}));
%!       want = str2double(f{5});
%!       bound = str2double(f{6}) * double(eps(precision{1})) * max(0.01, abs(want));
%!       assert(abs(got - want) <= bound, line);
%!       count = count + 1;
%!     end
%!   end
%!   fclose(fid);
%! end
%! assert(count > 600);

%!test
%! % Given invalid family inputs, when called, then the detail names the failed field.
%! cases = {'naca5_reflex_constants', {210}, 'designation'; ...
%!          'naca5_reflex_camber', {221, 0, 0.5}, 'design_cl'; ...
%!          'naca5_reflex_surface', {221, 0.3, 0, 0.5, 0}, 't'; ...
%!          'naca6_mean_line', {0.5, 0.3, 0}, 'x'; ...
%!          'naca6_mean_line_g_h', {1}, 'a'};
%! for k = 1:rows(cases)
%!   fn = str2func(['ricemath.aerobasic.' cases{k, 1}]);
%!   args = cases{k, 2};
%!   [r, err] = fn(args{:});
%!   assert(isempty(r));
%!   assert(err.kind_name, 'invalid_input');
%!   assert(err.field, cases{k, 3});
%! end
