//! Checks that each job of release-ci.yml tests the unpacked crate package.

use std::path::Path;

fn workflow() -> String {
    std::fs::read_to_string(
        Path::new(env!("CARGO_MANIFEST_DIR")).join("../.github/workflows/release-ci.yml"),
    )
    .unwrap_or_default()
}

/// Splits the text of the three jobs: native, musl and emulated.
fn jobs(text: &str) -> Option<[&str; 3]> {
    let (_, rest) = text.split_once("\n  native:\n")?;
    let (native, rest) = rest.split_once("\n  musl:\n")?;
    let (musl, emulated) = rest.split_once("\n  emulated:\n")?;
    Some([native, musl, emulated])
}

/// Given release-ci.yml, when reading its jobs, then each job unpacks the .crate file and tests there.
#[test]
fn each_job_tests_the_unpacked_package() {
    let text = workflow();
    let Some(jobs) = jobs(&text) else {
        panic!("release-ci.yml has no native, musl and emulated jobs");
    };
    for job in jobs {
        assert!(job.contains("cargo package --no-verify --allow-dirty --locked"));
        assert!(job.contains("tar -xzf"));
        assert!(job.contains("package-test"));
        assert!(job.contains("\"$LIB_CRATE\"-*"));
    }
    assert!(jobs[0].contains("cargo test --release)"));
    assert!(jobs[1].contains("cargo test --release)"));
    assert!(jobs[2].contains("cross test --release --target ${{ matrix.target }})"));
    assert!(jobs[2].contains("CROSS_CONFIG: ${{ github.workspace }}/.github/cross.toml"));
}

/// Given the native and Alpine jobs, when counting package files, then exactly one .crate file is required.
#[test]
fn native_and_alpine_require_exactly_one_crate_file() {
    let text = workflow();
    let Some(jobs) = jobs(&text) else {
        panic!("release-ci.yml has no native, musl and emulated jobs");
    };
    assert!(jobs[0].contains("\"${#crates[@]}\" -ne 1"));
    assert!(jobs[0].contains("expected exactly one .crate file"));
    assert!(jobs[1].contains("\"$#\" -ne 1"));
    assert!(jobs[1].contains("expected exactly one .crate file"));
    assert!(jobs[1].contains("\"${CARGO_TARGET_DIR:-target}\"/package/"));
}

/// Given the Windows runners, when making the folder, then the path goes through cygpath.
#[test]
fn windows_path_goes_through_cygpath() {
    let text = workflow();
    let Some(jobs) = jobs(&text) else {
        panic!("release-ci.yml has no native, musl and emulated jobs");
    };
    assert!(jobs[0].contains(
        "if [ \"$RUNNER_OS\" = Windows ]; then pkg_dir=\"$(cygpath -u \"$pkg_dir\")\"; fi"
    ));
}

/// Given the cross settings, when reading them, then QEMU 5.1.0 targets use the native runner.
#[test]
fn cross_settings_name_every_emulated_target() {
    let text = workflow();
    let cross = std::fs::read_to_string(
        Path::new(env!("CARGO_MANIFEST_DIR")).join("../.github/cross.toml"),
    )
    .unwrap_or_default();
    let Some(jobs) = jobs(&text) else {
        panic!("release-ci.yml has no native, musl and emulated jobs");
    };
    for line in jobs[2]
        .lines()
        .filter(|l| l.starts_with("          - ") && l.contains("-unknown-"))
    {
        let target = line.trim_start_matches("          - ").trim();
        assert!(
            cross.contains(&format!("[target.{target}]")),
            "cross.toml lacks {target}"
        );
    }
    for target in ["s390x-unknown-linux-gnu", "powerpc64le-unknown-linux-gnu"] {
        let (_, table) = cross
            .split_once(&format!("[target.{target}]\n"))
            .unwrap_or_default();
        assert!(
            table
                .lines()
                .next()
                .is_some_and(|l| l == "runner = \"native\"")
        );
    }
}
