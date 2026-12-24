//! Checks the C archive workflow and rejects unsafe release and action-pin changes.

use std::path::Path;

const RELEASE_IF: &str = "    if: github.event_name == 'push' && (startsWith(github.ref, 'refs/tags/v') || startsWith(github.ref, 'refs/tags/c-v'))";
const TARGETS: [&str; 6] = [
    "x86_64-unknown-linux-gnu",
    "aarch64-unknown-linux-gnu",
    "x86_64-apple-darwin",
    "aarch64-apple-darwin",
    "x86_64-pc-windows-msvc",
    "aarch64-pc-windows-msvc",
];

fn workflow() -> String {
    std::fs::read_to_string(
        Path::new(env!("CARGO_MANIFEST_DIR")).join("../.github/workflows/c-release.yml"),
    )
    .unwrap_or_default()
}

// This check accepts the workflow's explicit YAML layout, without a YAML dependency.
fn valid(text: &str) -> bool {
    let Some((build, release)) = text.split_once("\n  release:\n") else {
        return false;
    };
    let Some((release_job, _)) = release.split_once("    steps:\n") else {
        return false;
    };
    let release_lines: Vec<_> = release_job.lines().collect();
    let uses: Vec<_> = text
        .lines()
        .filter_map(|line| line.trim().trim_start_matches("- ").strip_prefix("uses: "))
        .collect();
    let pins = !uses.is_empty()
        && uses.iter().all(|action| {
            action.split_once('@').is_some_and(|(_, suffix)| {
                let pin = suffix.split_whitespace().next().unwrap_or("");
                pin.len() == 40 && pin.bytes().all(|byte| byte.is_ascii_hexdigit())
            })
        });
    pins && text.contains("on:\n  push:\n    tags: ['v*', 'c-v*']\n  workflow_dispatch:\n")
        && text.contains("permissions:\n  contents: read\n")
        && build.contains("      fail-fast: false\n")
        && TARGETS.iter().all(|target| build.contains(target))
        && build.matches("\n          - target: ").count() == 10
        && build.matches("            level: baseline\n").count() == 6
        && ["x86-64-v3", "x86-64-v4"].iter().all(|level| {
            build.matches(&format!("            level: {level}\n            rustflags: -C target-cpu={level} -C target-feature=-fma\n")).count() == 2
        })
        && !build.contains("target-cpu=native")
        && build.contains("-arch=$arch -host_arch=$arch")
        && build.contains("Microsoft.VisualStudio.Component.VC.Tools.ARM64")
        && build.contains("built and not run")
        && build.contains("test_replay.py")
        && release.contains("-eq 10")
        && build.contains("cargo build --offline --locked --release --target")
        && text.contains("LIB_CAPI_PACKAGE: ricemath-aero-basic-capi\n")
        && build.contains("-p \"$LIB_CAPI_PACKAGE\"")
        && text.contains("LIB_HEADER: ricemath_aerobasic.h\n")
        && build.contains("capi/include/\"$LIB_HEADER\"")
        && build.contains("LICENSE-MIT LICENSE-APACHE NOTICE")
        && !build.contains("gh release")
        && !build.contains("contents: write")
        && release_lines.contains(&RELEASE_IF)
        && release_lines
            .iter()
            .filter(|line| line.trim_start().starts_with("if:"))
            .count()
            == 1
        && release_lines.contains(&"    needs: build")
        && release_job.contains("    permissions:\n      contents: write\n")
        && release.contains("sha256sum *.tar.gz *.zip > SHA256SUMS.txt")
        && release.contains("sha256sum -c SHA256SUMS.txt")
        && release.contains("${GITHUB_REF_NAME#c-}")
        && release.contains("${tag_version#v}")
        && release.contains("capi/Cargo.toml")
        && release.contains("gh release view")
        && release.contains("gh release create")
        && release.contains("gh release upload")
        && release.contains("--clobber")
        && release.contains("GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}")
}

/// Given the workflow, when checked, then all targets, pins and release protections exist.
#[test]
fn workflow_builds_five_targets_and_releases_only_tag_pushes() {
    assert!(valid(&workflow()), "C release workflow contract failed");
}

/// Given the release guard, when it admits manual runs or loses a pin, then the check fails.
#[test]
fn check_rejects_manual_release_and_unpinned_actions() {
    let original = workflow();
    assert!(valid(&original));
    for replacement in [
        "    if: github.event_name == 'workflow_dispatch'",
        "    if: startsWith(github.ref, 'refs/tags/v')",
        "    if: github.event_name == 'push' || github.event_name == 'workflow_dispatch'",
        "",
    ] {
        assert!(!valid(&original.replace(RELEASE_IF, replacement)));
    }
    let unpinned = original.replace(
        "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1",
        "actions/checkout@v7.0.1",
    );
    assert_ne!(original, unpinned);
    assert!(!valid(&unpinned));
    for target in TARGETS {
        assert!(!valid(&original.replace(target, "missing-target")));
    }
    assert!(!valid(
        &original.replace("sha256sum -c SHA256SUMS.txt", "true")
    ));
}

/// Given the C page, when read, then archive names, supported targets and verification are documented.
#[test]
fn page_documents_prebuilt_archives_and_checksums() {
    let page = include_str!("../../docs/c-api.md");
    for required in [
        "## Prebuilt archives",
        "https://github.com/ricemath/ricemath-aero-basic/releases",
        "ricemath-aero-basic-capi-<version>-<target>",
        "sha256sum -c SHA256SUMS.txt",
        ".tar.gz",
        ".zip",
    ]
    .into_iter()
    .chain(TARGETS)
    {
        assert!(page.contains(required), "C page lacks {required}");
    }
}

/// Given the workflow, when the matrix or the count changes, then the check fails.
#[test]
fn check_rejects_missing_level_entry_and_old_count() {
    let original = workflow();
    assert!(valid(&original));
    assert!(!valid(&original.replace("-eq 10", "-eq 5")));
    assert!(!valid(
        &original.replace("target-feature=-fma", "target-feature=+fma")
    ));
    assert!(!valid(
        &original.replace("level: x86-64-v4", "level: x86-64-v3")
    ));
}

/// Given the C page, when read, then the level archives and the check of a processor are documented.
#[test]
fn page_documents_level_archives() {
    let page = include_str!("../../docs/c-api.md");
    for required in [
        "-x86-64-v3",
        "-x86-64-v4",
        "/lib64/ld-linux-x86-64.so.2 --help",
        "aarch64-pc-windows-msvc",
    ] {
        assert!(page.contains(required), "C page lacks {required}");
    }
    let normal = page
        .find("| `x86_64-unknown-linux-gnu` | Linux, x86-64, glibc |")
        .unwrap_or(usize::MAX);
    let level = page.find("| x86-64-v3 |").unwrap_or(0);
    assert!(normal < level, "the normal archive must come first");
}
