//! The Go module under go/ builds and vets with the default tags when it is
//! copied alone to a folder, as a user gets it. The cgo package needs the C
//! library and the tag `ricemath_capi`, so without the tag it must not be built.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{SystemTime, UNIX_EPOCH};

fn copy_tree(from: &Path, to: &Path) {
    fs::create_dir_all(to).expect("create the copy folder");
    for entry in fs::read_dir(from).expect("read the go folder") {
        let entry = entry.expect("directory entry");
        let target = to.join(entry.file_name());
        let kind = entry.file_type().expect("file type");
        if kind.is_dir() {
            copy_tree(&entry.path(), &target);
        } else {
            fs::copy(entry.path(), &target).expect("copy a file");
        }
    }
}

fn go_in(folder: &Path, args: &[&str]) -> (bool, String) {
    let output = Command::new("go")
        .args(args)
        .current_dir(folder)
        .env_remove("CGO_ENABLED")
        .env_remove("GOFLAGS")
        .env("GOTOOLCHAIN", "local")
        .env("GOPROXY", "off")
        .env("GOWORK", "off")
        .output()
        .expect("run go");
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
    (output.status.success(), text)
}

#[test]
fn go_module_builds_and_vets_alone_with_default_tags() {
    if Command::new("go").arg("version").output().is_err() {
        assert_ne!(
            std::env::var("RICEMATH_REPO_TESTS").as_deref(),
            Ok("1"),
            "MISSING TOOL: go"
        );
        eprintln!("go is not installed; the module-alone test is skipped");
        return;
    }
    let stamp = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .expect("clock")
        .as_nanos();
    let root: PathBuf =
        std::env::temp_dir().join(format!("aerobasic-go-alone-{}-{stamp}", std::process::id()));
    let folder = root.join("go");
    copy_tree(&Path::new(env!("CARGO_MANIFEST_DIR")).join("go"), &folder);

    let (built, build_log) = go_in(&folder, &["build", "./..."]);
    let (vetted, vet_log) = go_in(&folder, &["vet", "./..."]);
    let _ = fs::remove_dir_all(&root);

    assert!(
        built,
        "go build ./... fails in a copy of go/ alone:\n{build_log}"
    );
    assert!(
        vetted,
        "go vet ./... fails in a copy of go/ alone:\n{vet_log}"
    );
}

#[test]
fn cgo_package_needs_the_tag_ricemath_capi() {
    if Command::new("go").arg("version").output().is_err() {
        assert_ne!(
            std::env::var("RICEMATH_REPO_TESTS").as_deref(),
            Ok("1"),
            "MISSING TOOL: go"
        );
        eprintln!("go is not installed; the tag test is skipped");
        return;
    }
    let folder = Path::new(env!("CARGO_MANIFEST_DIR")).join("go");
    let (ok, log) = go_in(
        &folder,
        &["list", "-f", "{{join .CgoFiles \" \"}}", "./cgo"],
    );
    assert!(ok, "go list ./cgo fails:\n{log}");
    assert!(
        log.trim().is_empty(),
        "without the tag the cgo package lists cgo files: {log}"
    );
    let (ok, tagged) = go_in(
        &folder,
        &[
            "list",
            "-tags",
            "ricemath_capi",
            "-f",
            "{{join .CgoFiles \" \"}}",
            "./cgo",
        ],
    );
    assert!(ok, "go list -tags ricemath_capi ./cgo fails:\n{tagged}");
    assert!(
        tagged.contains("aerobasiccgo.go"),
        "with the tag the cgo package must list aerobasiccgo.go: {tagged}"
    );
}
