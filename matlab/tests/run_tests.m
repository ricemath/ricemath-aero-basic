function failures = run_tests()
    % RUN_TESTS Runs test() on every matlab/tests/test_*.m and counts the failures.
    %   failures = run_tests()
    %
    %   Copyright (c) 2026 Kevin J. Rice
    here = fileparts(mfilename('fullpath'));
    files = dir(fullfile(here, 'test_*.m'));
    failures = 0;
    for k = 1:numel(files)
        [passed, total] = test(fullfile(here, files(k).name), 'quiet');
        printf('%s: %d of %d passed\n', files(k).name, passed, total);
        failures = failures + (total - passed);
    end
end
