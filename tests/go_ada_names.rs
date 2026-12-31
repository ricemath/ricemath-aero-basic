//! Checks the final names and fields of the Go module (go/) and the Ada package (ada/).
//! The files are read at run time. When a folder is not in the package (the unpacked crate
//! file), the test prints a message and passes; when the folder is there and a file is
//! missing or wrong, the test fails.

use std::fs;
use std::path::{Path, PathBuf};

/// The root of the repository, or of the unpacked crate file.
fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

/// Read a file under a folder; the folder is checked by the caller.
fn read(folder: &str, file: &str) -> String {
    let path = root().join(folder).join(file);
    fs::read_to_string(&path).unwrap_or_else(|e| panic!("{} is missing: {e}", path.display()))
}

/// Return false and print a message when the folder is not in this copy of the package.
fn folder_present(folder: &str) -> bool {
    if root().join(folder).is_dir() {
        return true;
    }
    eprintln!("skipped: {folder}/ is not in this package");
    false
}

/// Given go/go.mod, when reading it, then the module is ricemath.com/aero-basic on Go 1.24.
#[test]
fn go_module_path_and_version() {
    if !folder_present("go") {
        return;
    }
    let text = read("go", "go.mod");
    assert!(
        text.lines().next() == Some("module ricemath.com/aero-basic"),
        "go.mod module line is wrong: {text}"
    );
    assert!(
        text.contains("\ngo 1.24\n"),
        "go.mod must say go 1.24: {text}"
    );
    assert!(
        !text.contains("require"),
        "go.mod must have no require line"
    );
}

/// Given go/doc.go, when reading it, then it holds the package comment with the import path,
/// the example and the place of the function list.
#[test]
fn go_doc_has_package_comment_and_example() {
    if !folder_present("go") {
        return;
    }
    let doc = read("go", "doc.go");
    assert!(
        doc.contains("// Package aerobasic "),
        "package comment missing"
    );
    assert!(
        doc.contains("go get ricemath.com/aero-basic"),
        "install line missing"
    );
    assert!(
        doc.contains("import aerobasic \"ricemath.com/aero-basic\""),
        "import line missing"
    );
    assert!(doc.contains("aerobasic.Naca4Surface("), "example missing");
    assert!(
        doc.contains("README.md"),
        "the place of the function list is missing"
    );
    assert!(
        doc.contains("\npackage aerobasic\n"),
        "package clause missing"
    );
}

/// Given go/README.md, when reading it, then it has the install line and the Functions section.
#[test]
fn go_readme_has_install_and_functions() {
    if !folder_present("go") {
        return;
    }
    let text = read("go", "README.md");
    assert!(text.contains("go get ricemath.com/aero-basic"));
    assert!(text.contains("\n## Functions\n"));
}

/// Given the Go Version constant and the Ada alire.toml, when reading both, then the versions agree.
#[test]
fn ada_package_fields_are_fixed() {
    if !folder_present("ada") {
        return;
    }
    let toml = read("ada", "alire.toml");
    for line in [
        "name = \"ricemath_aero_basic\"",
        "version = \"0.1.2\"",
        "website = \"https://ricemath.com/aerobasic\"",
        "licenses = \"MIT OR Apache-2.0\"",
        "project-files = [\"ricemath_aero_basic.gpr\"]",
        "authors = [\"Kevin J. Rice\"]",
        "maintainers-logins = [\"justanyone\"]",
    ] {
        assert!(toml.lines().any(|l| l == line), "alire.toml lacks: {line}");
    }
    let project = read("ada", "ricemath_aero_basic.gpr");
    assert!(!project.is_empty(), "the project file is empty");
}

/// Given go/aerobasic.go and ada/alire.toml, when reading both, then the version is the same.
#[test]
fn go_and_ada_versions_agree() {
    if !folder_present("go") || !folder_present("ada") {
        return;
    }
    let go = read("go", "aerobasic.go");
    let toml = read("ada", "alire.toml");
    assert!(
        go.contains("const Version = \"0.1.2\""),
        "Go Version constant differs"
    );
    assert!(toml.contains("version = \"0.1.2\""), "Ada version differs");
}
