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
    addpath(fullfile(root, 'matlab', 'src'), fullfile(root, 'matlab', 'generated'));
    expected = ricemath.aerobasic.naca4_thickness(.12, .3, 0);
    mex_file = which('ricemath_aerobasic_mex');
    forbidden = tempname(fullfile(root, 'matlab'));
    try
        build_pkg(forbidden, mex_file);
        error('Package builder accepted output inside the checkout');
    catch caught
        assert(caught.identifier, 'ricemath:package:output');
    end
    assert(~isfolder(forbidden));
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
    assert(result, expected);
    installed = pkg('list', 'ricemath-aerobasic');
    assert(installed{1}.version, ricemath.aerobasic.version());
    clear cleanup;
    assert(~isfolder(folder));
    assert(toc(started) < 60, 'package test exceeded one minute');
end

function remove_package(folder)
    % Remove only this test's package and temporary directories, even on failure.
    cleanup = onCleanup(@() rmdir(folder, 's'));
    packages = pkg('list');
    if any(cellfun(@(p) strcmp(p.name, 'ricemath-aerobasic'), packages))
        pkg('unload', 'ricemath-aerobasic');
        pkg('uninstall', '-local', 'ricemath-aerobasic');
    end
end

%!test
%! % Given an isolated process, when installing and loading, then the package works.
%! here = fileparts(which('test_pkg'));
%! root = fileparts(fileparts(here));
%! command = sprintf(['octave --no-gui --no-window-system --norc --quiet --eval ' ...
%!                    '"addpath(''%s'', ''%s''); test_pkg()"'], ...
%!                   strrep(here, char(39), repmat(char(39), 1, 2)), ...
%!                   strrep(fullfile(root, 'target', 'matlab'), char(39), repmat(char(39), 1, 2)));
%! [status, output] = system(command);
%! assert(status == 0, 'Package subprocess failed: %s', output);
