function test_docs()
    % TEST_DOCS Checks the documented script, output and complete API table.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_docs holds only %%! blocks; run it through test()');
end

%!function compare_lines(actual, expected, label)
%!  a = strsplit(actual, "\n", 'collapsedelimiters', false);
%!  e = strsplit(expected, "\n", 'collapsedelimiters', false);
%!  for k = 1:max(numel(a), numel(e))
%!    assert(k <= numel(a) && k <= numel(e), ...
%!           sprintf('%s: line %d is missing or extra', label, k));
%!    assert(strcmp(a{k}, e{k}), sprintf('%s: line %d differs', label, k));
%!  end
%!endfunction
%!test
%! % Given the document, when the script runs, then code and output agree line by line.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! script = fullfile(root, 'matlab', 'examples', 'example.m');
%! code = regexp(doc, '```matlab\n([^`]+)```', 'tokens');
%! compare_lines(code{end}{1}, fileread(script), 'example script');
%! marker = '<!-- expected output of matlab/examples/example.m -->';
%! block = regexp(doc, [marker '\s*```text\n([^`]+)```'], 'tokens', 'once');
%! assert(~isempty(block), 'expected output marker is missing');
%! output = evalc('eval(fileread(script));');
%! compare_lines(output, block{1}, 'example output');
%!test
%! % Given generated names, when reading the API table, then each call is documented once.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! [status, names] = system('python3 -I tools/matlab/gen_mex.py --list');
%! assert(status, 0);
%! for name = strsplit(strtrim(names), "\n")
%!   call = ['`ricemath.aerobasic.' name{1} '('];
%!   assert(numel(strfind(doc, call)), 1, ['API table: ' name{1}]);
%! end
%!test
%! % Given a changed output line, when comparing it, then the diagnostic names that line.
%! try
%!   compare_lines(sprintf('first\nwrong\n'), sprintf('first\nright\n'), 'example output');
%!   error('comparison did not fail');
%! catch caught
%!   assert(~isempty(strfind(caught.message, 'example output: line 2 differs')));
%! end
