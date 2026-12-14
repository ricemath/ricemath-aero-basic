function archive = build_pkg(out_dir, mex_file)
    % BUILD_PKG Stages an Octave binary package entirely under out_dir.
    %   archive = build_pkg(out_dir, mex_file)
    %   mex_file must be a gateway built for the installing Octave and platform.
    %   Copyright (c) 2026 Kevin J. Rice
    root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    out_dir = make_output(out_dir, root);
    if ~isfile(mex_file)
        error('ricemath:package:mex', 'MEX gateway does not exist: %s', mex_file);
    end
    description = fileread(fullfile(root, 'matlab', 'pkg', 'DESCRIPTION'));
    version = regexp(description, '(?m)^Version: ([^\n]+)', 'tokens', 'once');
    cargo = fileread(fullfile(root, 'Cargo.toml'));
    crate_version = regexp(cargo, '(?m)^version = "([^"]+)"', 'tokens', 'once');
    assert(strcmp(version{1}, crate_version{1}), 'Package and crate versions differ');
    stage = tempname(out_dir);
    mkdir(stage);
    cleanup = onCleanup(@() rmdir(stage, 's'));
    name = ['ricemath-aerobasic-' version{1}];
    package = fullfile(stage, name);
    inst = fullfile(package, 'inst');
    mkdir(inst);
    copyfile(fullfile(root, 'matlab', 'src', '*'), inst);
    copyfile(fullfile(root, 'matlab', 'generated', '+ricemath'), fullfile(inst, '+ricemath'));
    copyfile(mex_file, fullfile(inst, ['ricemath_aerobasic_mex.' mexext()]));
    copyfile(fullfile(root, 'matlab', 'pkg', 'DESCRIPTION'), package);
    for license = {'LICENSE-MIT', 'LICENSE-APACHE'}
        copyfile(fullfile(root, license{1}), package);
    end
    copyfile(fullfile(root, 'LICENSE-MIT'), fullfile(package, 'COPYING'));
    write_index(root, fullfile(package, 'INDEX'));
    archive = fullfile(out_dir, [name '.tar.gz']);
    tar(archive, {name}, stage);
end

function out_dir = make_output(out_dir, root)
    % Refuse output inside the checkout, including symbolic links into it.
    root = canonicalize_file_name(root);
    if isfolder(out_dir)
        resolved = canonicalize_file_name(out_dir);
    else
        [parent, name] = fileparts(make_absolute_filename(out_dir));
        parent = canonicalize_file_name(parent);
        assert(~isempty(parent), 'Output parent directory must exist');
        resolved = fullfile(parent, name);
    end
    if strcmp(resolved, root) || strncmp(resolved, [root filesep()], numel(root) + 1)
        error('ricemath:package:output', 'Package output must be outside the checkout');
    end
    if ~isfolder(resolved)
        [ok, message] = mkdir(resolved);
        assert(ok, message);
    end
    out_dir = resolved;
end

function write_index(root, destination)
    % Use the generator's complete list rather than a second list of exports.
    previous = pwd();
    cleanup = onCleanup(@() cd(previous));
    cd(root);
    [status, listed] = system('python3 -I tools/matlab/gen_mex.py --list');
    assert(status == 0, 'Cannot list generated wrappers');
    fid = fopen(destination, 'w');
    assert(fid >= 0, 'Cannot write package INDEX');
    close_file = onCleanup(@() fclose(fid));
    fprintf(fid, 'ricemath-aerobasic >> Basic aerodynamics\nAerodynamics\n');
    names = [{'version'}, strsplit(strtrim(listed), "\n")];
    for k = 1:numel(names)
        fprintf(fid, ' ricemath.aerobasic.%s\n', names{k});
    end
end
