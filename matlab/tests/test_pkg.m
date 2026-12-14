function test_pkg()
    % TEST_PKG Builds and installs a package in an isolated Octave process.
    %   The child process keeps package registry settings out of the parent session.
    %   Copyright (c) 2026 Kevin J. Rice
    started = tic();
    root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    folder = tempname();
    mkdir(folder);
    cleanup = onCleanup(@() remove_package(folder));
    pkg('prefix', fullfile(folder, 'install'), fullfile(folder, 'arch'));
    pkg('local_list', fullfile(folder, 'local-list'));
    pkg('global_list', fullfile(folder, 'global-list'));
    addpath(fullfile(root, 'matlab', 'pkg'));
    mex_file = which('ricemath_aerobasic_mex');
    archive = build_pkg(fullfile(folder, 'build'), mex_file);
    assert(isfile(archive));
    assert(strncmp(archive, folder, numel(folder)));
    entries = untar(archive, fullfile(folder, 'inspect'));
    assert(~isempty(entries));
    pkg('install', '-local', archive);
    rmpath(fullfile(root, 'matlab', 'src'), fullfile(root, 'matlab', 'generated'), ...
           fileparts(mex_file));
    clear ricemath_aerobasic_mex ricemath_aerobasic_call;
    pkg('load', 'ricemath-aerobasic');
    assert(strncmp(which('ricemath_aerobasic_mex'), folder, numel(folder)));
    assert(strncmp(which('ricemath.aerobasic.naca4_thickness'), folder, numel(folder)));
    [result, err] = ricemath.aerobasic.naca4_thickness(.12, .3, 0);
    assert(isempty(err));
    assert(result > 0);
    installed = pkg('list', 'ricemath-aerobasic');
    assert(installed{1}.version, ricemath.aerobasic.version());
    clear cleanup;
    assert(~isfolder(folder));
    assert(toc(started) < 60, 'package test exceeded one minute');
end

function remove_package(folder)
    % Remove only this test's package and temporary directories, even on failure.
    unwind_protect
        packages = pkg('list');
        if any(cellfun(@(p) strcmp(p.name, 'ricemath-aerobasic'), packages))
            pkg('unload', 'ricemath-aerobasic');
            pkg('uninstall', '-local', 'ricemath-aerobasic');
        end
    unwind_protect_cleanup
        if isfolder(folder)
            rmdir(folder, 's');
        end
    end_unwind_protect
end

%!test
%! % Given an isolated process, when installing and loading, then the package works under one minute.
%! here = fileparts(which('test_pkg'));
%! root = fileparts(fileparts(here));
%! command = sprintf(['octave --no-gui --no-window-system --norc --quiet --eval ' ...
%!                    '"addpath(''%s'', ''%s''); test_pkg()"'], ...
%!                   strrep(here, , ''), ...
%!                   strrep(fullfile(root, 'target', 'matlab'), , ''));
%! [status, output] = system(command);
%! assert(status == 0, output);
