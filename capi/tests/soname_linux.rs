//! Checks the SONAME of the shared C library on Linux and that a program linked with its full path needs only the short name.
#![cfg(target_os = "linux")]

use std::path::{Path, PathBuf};
use std::process::Command;

const SHORT: &str = "libricemath_aero_basic_capi.so";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

// The gate builds the release library before its tests; a debug build is also accepted.
fn shared_library() -> Option<PathBuf> {
    let candidates = [
        root().join("target/release").join(SHORT),
        root().join("target/debug").join(SHORT),
    ];
    candidates.into_iter().find(|path| path.exists())
}

fn readelf(file: &Path) -> String {
    let output = Command::new("readelf").arg("-d").arg(file).output();
    match output {
        Ok(output) if output.status.success() => {
            String::from_utf8_lossy(&output.stdout).into_owned()
        }
        _ => String::new(),
    }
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
    assert!(
        library.is_some(),
        "build first: cargo build -p ricemath-aero-basic-capi"
    );
    let library = library.unwrap_or_default();
    let soname = dynamic_values(&readelf(&library), "(SONAME)");
    assert_eq!(
        soname,
        vec![SHORT.to_string()],
        "SONAME of {}",
        library.display()
    );
}

#[test]
fn program_linked_with_full_path_needs_only_the_short_name() {
    let library = shared_library();
    assert!(
        library.is_some(),
        "build first: cargo build -p ricemath-aero-basic-capi"
    );
    let library = library.unwrap_or_default();
    let dir = std::env::temp_dir().join(format!("ricemath-soname-{}", std::process::id()));
    let _ = std::fs::create_dir_all(&dir);
    let program = dir.join("smoke");
    let status = Command::new("cc")
        .args(["-std=c99", "-I"])
        .arg(root().join("capi/include"))
        .arg(root().join("capi/tests/smoke.c"))
        .arg(&library)
        .args(["-lm", "-ldl", "-lpthread", "-o"])
        .arg(&program)
        .status();
    assert!(matches!(status, Ok(s) if s.success()), "cc failed");
    let needed = dynamic_values(&readelf(&program), "(NEEDED)");
    let _ = std::fs::remove_dir_all(&dir);
    assert!(needed.contains(&SHORT.to_string()), "NEEDED is {needed:?}");
    assert!(
        needed.iter().all(|entry| !entry.contains('/')),
        "NEEDED has a path: {needed:?}"
    );
}

#[test]
fn release_workflow_checks_the_name_and_runs_from_a_new_folder() {
    let text =
        std::fs::read_to_string(root().join(".github/workflows/c-release.yml")).unwrap_or_default();
    assert!(text.contains("- name: Check the name of the staged shared library"));
    assert!(text.contains("otool -D \"$PACKAGE/lib/$SHARED\""));
    assert!(text.contains("readelf -d \"$PACKAGE/lib/$SHARED\""));
    assert!(text.contains("- name: Run the staged library from a folder with no build folder"));
    assert!(text.contains("-Wl,-rpath,\"$relocated/lib\""));
}
