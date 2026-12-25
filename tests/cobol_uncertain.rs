//! Checks of the COBOL -U copybook: the COBOL test program and the example (compiled with cobc and
//! linked to the C library, skipped when either is absent), the COBOL user page, and the coverage
//! of every in-scope function that the COBOL binding has.

use std::path::{Path, PathBuf};
use std::process::Command;

mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn read(path: &str) -> String {
    std::fs::read_to_string(root().join(path)).unwrap_or_else(|e| panic!("{path}: {e}"))
}

/// Compiles `source` with cobc and runs it from the repository root; returns the standard output.
fn build_and_run(source: &str, name: &str, extra: &[&str], lib: &Path) -> String {
    let work = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("cobol_uncertain");
    std::fs::create_dir_all(&work).expect("work folder");
    let exe = work.join(name);
    let mut cmd = Command::new("cobc");
    cmd.args(["-x", "-free", "-I"])
        .arg(root().join("cobol/copy"))
        .arg("-o")
        .arg(&exe)
        .arg(root().join(source));
    for file in extra {
        cmd.arg(root().join(file));
    }
    let build = cmd
        .arg(lib)
        .args(["-ldl", "-lpthread", "-lm"])
        .output()
        .expect("cobc starts");
    assert!(
        build.status.success(),
        "cobc {source}: {}",
        String::from_utf8_lossy(&build.stderr)
    );
    let run = Command::new(&exe)
        .current_dir(root())
        .output()
        .expect("program runs");
    let text = String::from_utf8_lossy(&run.stdout).into_owned();
    assert!(run.status.success(), "{name}: {text}");
    text
}

fn library() -> Option<PathBuf> {
    let lib = root().join("target/release/libricemath_aero_basic_capi.a");
    (tool_present("cobc", "--version") && lib.exists()).then_some(lib)
}

/// Given the -U copybook and the C library, when the COBOL test program runs, then every in-scope
/// function, the plain bits, the covariance cases, the errors, the near-limit note and the
/// reference file pass.
#[test]
fn the_cobol_measured_calls_pass_their_program() {
    let Some(lib) = library() else {
        let _ = std::io::Write::write_all(
            &mut std::io::stderr(),
            "skipped: cobc or the C library is not available\n".as_bytes(),
        );
        return;
    };
    let text = build_and_run(
        "cobol/tests/rm-uncertain.cob",
        "rm-uncertain",
        &["cobol/src/scan.c", "cobol/src/note.c"],
        &lib,
    );
    assert!(text.contains("COBOL UNCERTAIN PASSED"), "{text}");
    assert!(text.contains("reference rows 00043"), "{text}");
}

/// Given the new -U example, when it is compiled and run, then it calls the C function by
/// reference and shows the note text.
#[test]
fn the_cobol_uncertain_example_shows_the_note_text() {
    let Some(lib) = library() else {
        let _ = std::io::Write::write_all(
            &mut std::io::stderr(),
            "skipped: cobc or the C library is not available\n".as_bytes(),
        );
        return;
    };
    let text = build_and_run("cobol/examples/uncertain.cob", "uncertain", &[], &lib);
    assert!(text.contains("half thickness 0.06001"), "{text}");
    assert!(text.contains("within 2 standard deviations"), "{text}");
}

/// Given the COBOL user page, when its text is read, then plain usage comes first and a later
/// section pairs the calls, explains the note text and says plain calls do not change.
#[test]
fn the_cobol_page_puts_plain_usage_first() {
    let page = read("cobol/README.md");
    let at = |needle: &str| {
        page.find(needle)
            .unwrap_or_else(|| panic!("missing: {needle}"))
    };
    let paired = at("## Measured inputs: paired calls");
    let notes = at("### Note access");
    let unchanged = at("## Plain calls do not change");
    assert!(at("## Quick start") < paired && paired < notes && notes < unchanged);
    let before = &page[..paired];
    assert!(!before.contains("std_dev") && !before.contains("_propagate"));
    assert!(page[notes..unchanged].contains("rm_aero_basic_note_text"));
    assert!(page[unchanged..].contains("plain call keeps its arguments"));
}

/// Given the in-scope inventory, when the copybook is read, then each in-scope function that the
/// COBOL binding has appears in it with its input and output counts and has a call in the test.
#[test]
fn every_in_scope_cobol_function_has_a_u_entry() {
    let copy = read("cobol/copy/rm-aerobasic-u.cpy");
    let test = read("cobol/tests/rm-uncertain.cob");
    let plain = read("capi/include/ricemath_aerobasic.h");
    let scope = read("docs/uncertainty-scope.md");
    let mut seen = 0;
    for line in scope.lines().filter(|l| l.contains("| In scope |")) {
        let name = line.split('`').nth(1).unwrap().rsplit("::").next().unwrap();
        if !plain.contains(&format!("rm_aerobasic_{name}(")) {
            continue; // not in the COBOL binding (none today)
        }
        seen += 1;
        let entry = name.to_uppercase().replace('_', "-");
        assert!(copy.contains(&format!("RM-{entry}-IN-U ")), "{name} inputs");
        assert!(
            copy.contains(&format!("RM-{entry}-OUT-U ")),
            "{name} outputs"
        );
        assert!(
            test.contains(&format!("rm_aerobasic_{name}_propagate")),
            "{name} call"
        );
    }
    assert_eq!(seen, 26);
}
