function test_pkg()
    % TEST_PKG Builds and installs an isolated binary Octave package.
    %   Copyright (c) 2026 Kevin J. Rice
    error('test_pkg holds only %%! blocks; run it through test()');
end

%!function restore_package(folder, old_path, prefix, arch, local_list, global_list)
%!  unwind_protect
%!    packages = pkg('list');
%!    if any(cellfun(@(p) strcmp(p.name, 'ricemath-aerobasic'), packages))
%!      pkg('unload', 'ricemath-aerobasic');
%!      pkg('uninstall', '-local', 'ricemath-aerobasic');
%!    end
%!  unwind_protect_cleanup
%!    pkg('prefix', prefix, arch);
%!    pkg('local_list', local_list);
%!    pkg('global_list', global_list);
%!    path(old_path);
%!    if isfolder(folder)
%!      rmdir(folder, 's');
%!    end
%!  end_unwind_protect
%!endfunction
%!test
%! % Given a temporary prefix, when installing the archive, then only installed files supply calls.
%! started = tic();
%! root = fileparts(fileparts(fileparts(which('test_pkg'))));
%! old_path = path();
%! [prefix, arch] = pkg('prefix');
%! local_list = pkg('local_list');
%! global_list = pkg('global_list');
%! folder = tempname();
%! mkdir(folder);
%! cleanup = onCleanup(@() restore_package(folder, old_path, prefix, arch, ...
%!                                        local_list, global_list));
%! pkg('prefix', fullfile(folder, 'install'), fullfile(folder, 'arch'));
%! pkg('local_list', fullfile(folder, 'local-list'));
%! pkg('global_list', fullfile(folder, 'global-list'));
%! addpath(fullfile(root, 'matlab', 'pkg'));
%! mex_file = which('ricemath_aerobasic_mex');
%! archive = build_pkg(fullfile(folder, 'build'), mex_file);
%! assert(isfile(archive));
%! assert(strncmp(archive, folder, numel(folder)));
%! entries = untar(archive, fullfile(folder, 'inspect'));
%! assert(~isempty(entries));
%! pkg('install', '-local', archive);
%! rmpath(fullfile(root, 'matlab', 'src'), fullfile(root, 'matlab', 'generated'), ...
%!        fileparts(mex_file));
%! clear ricemath_aerobasic_mex ricemath_aerobasic_call;
%! pkg('load', 'ricemath-aerobasic');
%! assert(strncmp(which('ricemath_aerobasic_mex'), folder, numel(folder)));
%! assert(strncmp(which('ricemath.aerobasic.naca4_thickness'), folder, numel(folder)));
%! [result, err] = ricemath.aerobasic.naca4_thickness(.12, .3, 0);
%! assert(isempty(err));
%! assert(result > 0);
%! installed = pkg('list', 'ricemath-aerobasic');
%! assert(installed{1}.version, ricemath.aerobasic.version());
%! clear cleanup;
%! assert(~isfolder(folder));
%! assert(toc(started) < 60, 'package test exceeded one minute');
