function test_naca6_thickness()
    % TEST_NACA6_THICKNESS Replays tests/data/naca6_thickness.tsv through the 6-series wrappers.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_naca6_thickness holds only %%! blocks; run it through test()');
end

%!test
%! % Given the reference file, when each row runs in both precisions, then the half thickness is inside the bound.
%! count = 0;
%! fid = fopen(fullfile('tests', 'data', 'naca6_thickness.tsv'), 'r');
%! assert(fid >= 0);
%! while true
%!   line = fgetl(fid);
%!   if ~ischar(line)
%!     break;
%!   end
%!   if line(1) == '#' || strncmp(line, 'function', 8)
%!     continue;
%!   end
%!   f = strsplit(line, char(9));
%!   a = sscanf(strrep(f{3}, ',', ' '), '%f')';
%!   want = str2double(f{5});
%!   bound = str2double(f{6}) * 1e-5;
%!   r = ricemath.aerobasic.naca6_thickness(a(1), a(2) / 100, a(3) / 100);
%!   assert(abs(r.y - want) <= bound, line);
%!   rs = ricemath.aerobasic.naca6_thickness(single(a(1)), single(a(2) / 100), single(a(3) / 100));
%!   assert(abs(double(rs.y) - want) <= bound + 1e-6, line);
%!   count = count + 1;
%! end
%! fclose(fid);
%! assert(count > 600);

%!test
%! % Given valid inputs, when the other forms run, then the values are positive.
%! assert(ricemath.aerobasic.naca6_thickness_max(64).value > 0.3);
%! assert(ricemath.aerobasic.naca6_leading_edge_radius(63, 0.09).value > 0);
%! s = ricemath.aerobasic.naca6_surface(64, 0.12, 1, 0.4, 0.5);
%! assert(s.yu > 0);

%!test
%! % Given an unknown family, when called, then the detail names the field.
%! [r, err] = ricemath.aerobasic.naca6_thickness(62, 0.12, 0.5);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
%! assert(err.field, 'family');
