//! Checks the SONAME of the shared C library on Linux and that a program linked with its full path needs only the short name.
#![cfg(target_os = "linux")]

use std::path::{Path, PathBuf};
use std::process::Command;

const SHORT: &str = "libricemath_aero_basic_capi.so";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

// The gate builds the release library before its tests; a debug build is also accepted.
fn shared_library() -> PathBuf {
    let candidates = [
        root().join("target/release").join(SHORT),
        root().join("target/debug").join(SHORT),
    ];
    candidates
        .into_iter()
        .find(|path| path.exists())
        .unwrap_or_else(|| panic!("build first: cargo build -p ricemath-aero-basic-capi"))
}

fn readelf(args: &[&str], file: &Path) -> String {
    let output = Command::new("readelf")
        .args(args)
        .arg(file)
        .output()
        .expect("readelf runs");
    assert!(output.status.success(), "readelf failed on {}", file.display());
    String::from_utf8_lossy(&output.stdout).into_owned()
}

// The values of the "(NEEDED)" and "(SONAME)" lines, with the brackets removed.
fn dynamic_values(text: &str, tag: &str) -> Vec<String> {
    text.lines()
        .filter(|line| line.contains(tag))
        .filter_map(|line| line.split_once('[').map(|(_, rest)| rest))
        .filter_map(|rest| rest.split_once(']').map(|(value, _)| value.to_string()))
        .collect()
}

#[test]
fn soname_is_the_short_library_name() {
    let library = shared_library();
    let text = readelf(&["-d"], &library);
    let soname = dynamic_values(&text, "(SONAME)");
    assert_eq!(soname, vec![SHORT.to_string()], "SONAME of {}", library.display());
}

#[test]
fn program_linked_with_full_path_needs_only_the_short_name() {
    let library = shared_library();
    let dir = std::env::temp_dir().join(format!("ricemath-soname-{}", std::process::id()));
    std::fs::create_dir_all(&dir).expect("temp folder");
    let program = dir.join("smoke");
    let status = Command::new("cc")
        .args(["-std=c99", "-I"])
        .arg(root().join("capi/include"))
        .arg(root().join("capi/tests/smoke.c"))
        .arg(&library)
        .args(["-lm", "-ldl", "-lpthread", "-o"])
        .arg(&program)
        .status()
        .expect("cc runs");
    assert!(status.success(), "cc failed");
    let text = readelf(&["-d"], &program);
    let needed = dynamic_values(&text, "(NEEDED)");
    let _ = std::fs::remove_dir_all(&dir);
    assert!(needed.contains(&SHORT.to_string()), "NEEDED is {needed:?}");
    assert!(
        needed.iter().all(|entry| !entry.contains('/')),
        "NEEDED has a path: {needed:?}"
    );
}

#[test]
fn release_workflow_checks_the_name_and_runs_from_a_new_folder() {
    let text = std::fs::read_to_string(root().join(".github/workflows/c-release.yml"))
        .expect("workflow is readable");
    assert!(text.contains("- name: Check the name of the staged shared library"));
    assert!(text.contains("otool -D \"$PACKAGE/lib/$SHARED\""));
    assert!(text.contains("readelf -d \"$PACKAGE/lib/$SHARED\""));
    assert!(text.contains("- name: Run the staged library from a folder with no build folder"));
    assert!(text.contains("-Wl,-rpath,\"$relocated/lib\""));
}
