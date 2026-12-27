//! Checks the packaged uncertainty header, the example and the "Numbers with an uncertainty" page.

use std::path::{Path, PathBuf};
use std::process::Command;

mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn read(path: &str) -> String {
    std::fs::read_to_string(root().join(path)).unwrap_or_default()
}

fn temp(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rm_release_{name}_{}", std::process::id()));
    assert!(std::fs::create_dir_all(&dir).is_ok());
    dir
}

/// Given the stage steps of the archive workflow, when they are read, then both headers are copied.
#[test]
fn archive_stages_both_headers() {
    let text = read(".github/workflows/c-release.yml");
    assert!(text.contains("capi/include/\"$LIB_HEADER\""));
    assert!(text.contains("LIB_UNCERTAIN_HEADER: ricemath_aero_basic_uncertain.h"));
    assert!(text.contains("capi/include/\"$LIB_UNCERTAIN_HEADER\""));
}

/// Given a staged include folder with only the two headers, when C99 and C++ consumers include them,
/// then they compile; a plain-only consumer sees no uncertainty declaration.
#[test]
fn packaged_consumers_compile() {
    let dir = temp("pack");
    let inc = dir.join("include");
    std::fs::create_dir_all(&inc).unwrap();
    for h in ["ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h"] {
        std::fs::copy(root().join("capi/include").join(h), inc.join(h)).unwrap();
    }
    let plain_only = "#include \"ricemath_aerobasic.h\"\n#ifdef RICEMATH_AERO_BASIC_UNCERTAIN_H\n#error uncertain\n#endif\n#ifdef RM_MEASURED_TYPES_DEFINED\n#error measured\n#endif\nint main(void) { return 0; }\n";
    let both = "#include \"ricemath_aerobasic.h\"\n#include \"ricemath_aero_basic_uncertain.h\"\n#include \"second.h\"\nint main(void) { rm_measured a = {1.0, 0.5}; return a.value > 2.0; }\n";
    let second = "#include \"ricemath_aero_basic_uncertain.h\"\n";
    std::fs::write(dir.join("second.h"), second).unwrap();
    for (cc, std, ext) in [("cc", "-std=c99", "c"), ("c++", "-std=c++11", "cpp")] {
        if !tool_present(cc, "--version") {
            continue;
        }
        for (name, body) in [("plain", plain_only), ("both", both)] {
            let src = dir.join(format!("{name}.{ext}"));
            std::fs::write(&src, body).unwrap();
            let out = Command::new(cc)
                .args([std, "-Wall", "-Wextra", "-Werror", "-fsyntax-only", "-I"])
                .arg(&inc)
                .arg("-I")
                .arg(&dir)
                .arg(&src)
                .output()
                .unwrap();
            assert!(
                out.status.success(),
                "{cc} {name}: {}",
                String::from_utf8_lossy(&out.stderr)
            );
        }
    }
}

/// Given the example program, when it is built with C99 and run, then it shows the note checks.
#[test]
fn example_checks_status_and_note() {
    if !tool_present("cc", "--version") {
        return;
    }
    let lib = root().join("target/debug/libricemath_aero_basic_capi.a");
    if !lib.exists() {
        let status = Command::new(env!("CARGO"))
            .args(["build", "--offline", "--lib"])
            .current_dir(root().join("capi"))
            .status()
            .unwrap();
        assert!(status.success());
    }
    let dir = temp("example");
    let bin = dir.join("note");
    let out = Command::new("cc")
        .args(["-std=c99", "-Wall", "-Wextra", "-Werror", "-pedantic", "-I"])
        .arg(root().join("capi/include"))
        .arg(root().join("capi/examples/uncertain_note.c"))
        .arg(&lib)
        .args(["-lm", "-ldl", "-lpthread", "-o"])
        .arg(&bin)
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let run = Command::new(&bin).output().unwrap();
    let text = String::from_utf8_lossy(&run.stdout).to_string();
    assert!(run.status.success(), "{text}");
    assert!(text.contains("plain: yc"), "{text}");
    assert!(text.contains("yc: "), "{text}");
    assert!(
        text.contains("bad std_dev: code 264 field std_dev"),
        "{text}"
    );
    let src = read("capi/examples/uncertain_note.c");
    for word in [
        "note",
        "NEAR_LIMIT",
        "UNAVAILABLE",
        "rm_aero_basic_note_text",
    ] {
        assert!(src.contains(word), "{word}");
    }
}

/// Given the page, when it is read, then plain calls precede uncertainty and technical notes end it.
#[test]
fn page_section_order_and_content() {
    let page = read("docs/c-api.md");
    let title = "## Numbers with an uncertainty";
    let at = page.find(title).expect("section");
    assert_eq!(page.matches(title).count(), 1);
    assert!(page.find("## Quick start").unwrap() < at);
    assert!(page.find("## Errors").unwrap() < at);
    let (sec, rest) = page[at..]
        .split_once("\n## Release notes\n")
        .expect("release notes follow the uncertainty section");
    assert!(
        !sec[title.len()..].contains("\n## "),
        "the uncertainty section ends at the release notes"
    );
    let (_, technical) = rest
        .split_once("\n## Technical notes\n")
        .expect("technical notes follow the release notes");
    assert!(!technical.contains("\n## "), "technical notes are last");
    assert!(
        technical.contains("\n---\n"),
        "the footer follows the notes"
    );
    for word in [
        "rm_aerobasic_naca4_camber(",
        "rm_aero_basic_naca4_camber_u(",
        "standard deviation",
        "near_limit",
        "unavailable",
        "note",
        "status",
        "row-major",
        "corr",
        "out_grad",
        "full derivative",
        "exact",
        "_propagate",
    ] {
        assert!(sec.contains(word), "missing {word}");
    }
    let last = sec
        .rfind("### The propagation form")
        .expect("propagation heading");
    assert!(sec.find("### Checking the note").unwrap() < last);
    assert!(sec[last..].contains("_propagate"));
    assert!(!sec[last + 5..].contains("\n### "));
}
