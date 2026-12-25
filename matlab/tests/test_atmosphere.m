function test_atmosphere()
    % TEST_ATMOSPHERE Replays the atmosphere reference file and tests invalid input.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_atmosphere holds only %%! blocks; run it through test()');
end

%!test
%! % Given the atmosphere reference rows, when each function runs, then the Rust bounds hold.
%! count = 0;
%! fid = fopen(fullfile('tests', 'fixtures', 'atmosphere.tsv'), 'r');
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
%!   want = str2double(f{4});
%!   args = num2cell(a);
%!   r = feval(['ricemath.aerobasic.' f{1}], args{:});
%!   if strcmp(f{1}, 'standard_atmosphere')
%!     got = r.(f{2});
%!     rel = 1e-12;
%!     absolute = 0;
%!   elseif any(strcmp(f{1}, {'geopotential_altitude', 'geometric_altitude', 'prandtl_glauert'}))
%!     got = r;
%!     rel = 1e-14;
%!     absolute = 1e-9;
%!   else
%!     got = r;
%!     rel = 0;
%!     absolute = 1e-7;
%!   end
%!   assert(abs(got - want) <= max(rel * abs(want), absolute), line);
%!   count = count + 1;
%! end
%! fclose(fid);
%! assert(count > 100);

%!test
%! % Given an altitude out of range, when called, then the detail names the failed field.
%! [r, err] = ricemath.aerobasic.standard_atmosphere(90000);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
%! [r, err] = ricemath.aerobasic.prandtl_glauert(1, 1.5);
%! assert(isempty(r));
%! assert(err.kind_name, 'invalid_input');
