//! Proves that the npm package, the C archive and the wheel each carry the root NOTICE.
//! Standard library only: reads the root NOTICE and the build scripts as text.
use std::fs;
use std::path::Path;

fn read(rel: &str) -> String {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    fs::read_to_string(root.join(rel)).unwrap_or_else(|e| panic!("cannot read {rel}: {e}"))
}

#[test]
fn root_notice_has_the_compiled_crate_licence_texts() {
    let notice = read("NOTICE");
    assert!(notice.contains("==== Licence texts of the code that compiled packages contain ===="));
    assert!(notice.contains("---- libm 0.2.16 (MIT) ----"));
    assert!(notice.contains("7. libm (Rust crate), the only dependency, MIT"));
}

#[test]
fn npm_package_copies_and_lists_notice() {
    let script = read("wasm/build-npm.sh");
    assert!(script.contains("cp LICENSE-MIT LICENSE-APACHE NOTICE wasm/js/"));
    let package = read("wasm/js/package.json");
    assert!(package.contains("\"NOTICE\""));
}

#[test]
fn c_archive_copies_notice() {
    let release = read(".github/workflows/c-release.yml");
    assert!(release.contains("cp LICENSE-MIT LICENSE-APACHE NOTICE \"$package/\""));
}

#[test]
fn wheel_copies_notice_and_names_it() {
    let wheels = read(".github/workflows/wheels.yml");
    assert_eq!(
        wheels
            .matches("cp LICENSE-MIT LICENSE-APACHE NOTICE python/")
            .count(),
        3
    );
    let pyproject = read("python/pyproject.toml");
    assert!(
        pyproject.contains("license-files = [\"LICENSE-MIT\", \"LICENSE-APACHE\", \"NOTICE\"]")
    );
}
