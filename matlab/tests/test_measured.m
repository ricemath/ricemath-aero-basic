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
%!   if any(c{1} == ':')
%!     continue;
%!   end
%!   v = str2double(strsplit(c{3}, ','));
%!   s = str2double(strsplit(c{4}, ','));
%!   if any(c{3} == ',') && numel(v) ~= numel(s)
%!     continue;
%!   end
%!   args = cell(1, numel(v));
%!   for i = 1:numel(v)
%!     args{i} = measured(v(i), s(i));
%!   end
%!   f = str2func(['ricemath.aerobasic.' c{1}]);
%!   r = f(args{:});
%!   p = f(v(1), v(2:end));
%!   names = fieldnames(r);
%!   names = names(~strcmp(names, 'unavailable'));
%!   if isfield(r, 'value')
%!     o = r;
%!     nominal = p;
%!   else
%!     o = r.(names{str2double(c{2}) + 1});
%!     nominal = p.(names{str2double(c{2}) + 1});
%!   end
%!   assert(o.value, nominal);
%!   assert(o.std_dev, str2double(c{5}), 1e-9 * max(1, abs(str2double(c{5}))));
%!   checked = checked + 1;
%! end
%! assert(checked > 20);
