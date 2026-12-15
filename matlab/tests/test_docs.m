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
%!function [code, expected] = marked_block(doc, marker)
%!  % One-line justification: both marked example blocks use the same extraction.
%!  tok = regexp(doc, [marker '\s*```matlab\n(.*?)```'], 'tokens', 'once');
%!  assert(~isempty(tok), ['marker is missing: ' marker]);
%!  code = tok{1};
%!  tok = regexp(doc, ['<!-- expected output of ' marker(6:end) '\s*```text\n(.*?)```'], ...
%!               'tokens', 'once');
%!  assert(~isempty(tok), ['expected output marker is missing: ' marker]);
%!  expected = tok{1};
%!endfunction
%!test
%! % Given the page, when the quick start script runs, then code and output agree line by line.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! script = fullfile(root, 'matlab', 'examples', 'example.m');
%! pat = '<!-- example script: matlab/examples/example.m -->\s*```matlab\n(.*?)```';
%! code = regexp(doc, pat, ...
%!               'tokens', 'once');
%! assert(~isempty(code), 'example script marker is missing');
%! compare_lines(code{1}, fileread(script), 'example script');
%! marker = '<!-- expected output of matlab/examples/example.m -->';
%! block = regexp(doc, [marker '\s*```text\n(.*?)```'], 'tokens', 'once');
%! assert(~isempty(block), 'expected output marker is missing');
%! output = evalc('eval(fileread(script));');
%! compare_lines(output, block{1}, 'example output');
%!test
%! % Given the error program of the page, when it runs, then it prints the error identifier.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! code = regexp(doc, '<!-- example catch -->\s*```matlab\n(.*?)```', 'tokens', 'once');
%! assert(~isempty(code), 'catch example marker is missing');
%! block = regexp(doc, '<!-- expected output of example catch -->\s*```text\n(.*?)```', ...
%!                'tokens', 'once');
%! assert(~isempty(block), 'catch output marker is missing');
%! compare_lines(evalc('eval(code{1});'), block{1}, 'catch example');
%!test
%! % Given generated names, when reading the page, then each function has one section.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! [status, names] = system('python3 -I tools/matlab/gen_mex.py --list');
%! assert(status, 0);
%! for name = strsplit(strtrim(names), "\n")
%!   if strcmp(name{1}, 'version')
%!     continue;
%!   end
%!   assert(numel(strfind(doc, ['### `' name{1} '`' "\n"])), 1, ['section: ' name{1}]);
%! end
%!test
%! % Given the page, when each function section is read, then it has seven fields
%! % and its example runs.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! fields = {'In plain words', 'Call', 'Inputs', 'Result', 'Errors', 'Example', 'Method'};
%! secs = regexp(doc, '(?m)^### `(\w+)`\n(.*?)(?=^#{1,3} )', 'tokens');
%! assert(numel(secs) >= 19, 'fewer than 19 function sections');
%! for k = 1:numel(secs)
%!   name = secs{k}{1};
%!   body = secs{k}{2};
%!   for f = 1:numel(fields)
%!     assert(~isempty(strfind(body, ['**' fields{f} ':**'])), [name ': no field ' fields{f}]);
%!   end
%!   pat = ['\*\*Example:\*\*\s*```matlab\n(.*?)```', ...
%!          '\s*Printed output:\s*```text\n(.*?)```'];
%!   tok = regexp(body, pat, ...
%!                'tokens', 'once');
%!   assert(~isempty(tok), [name ': example or printed output is missing']);
%!   compare_lines(evalc('eval(tok{1});'), tok{2}, ['example of ' name]);
%! end
%!test
%! % Given the page, when it is read, then it has the page mark and no internal heading.
%! root = fileparts(fileparts(fileparts(which('test_docs'))));
%! doc = fileread(fullfile(root, 'docs', 'matlab.md'));
%! assert(~isempty(strfind(doc, '<!-- user-page -->')));
%! for h = {'## Status', '## Why this route', '## Lint and tests'}
%!   assert(isempty(strfind(doc, h{1})), ['internal heading: ' h{1}]);
%! end
%!test
%! % Given a changed output line, when comparing it, then the diagnostic names that line.
%! try
%!   compare_lines(sprintf('first\nwrong\n'), sprintf('first\nright\n'), 'example output');
%!   error('comparison did not fail');
%! catch caught
%!   assert(~isempty(strfind(caught.message, 'example output: line 2 differs')));
%! end
