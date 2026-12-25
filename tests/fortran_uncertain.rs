//! Checks of the Fortran measured procedures: the Fortran test program (compiled with gfortran and
//! linked to the C library, skipped when either is absent) and the Fortran user page.

use std::path::{Path, PathBuf};
use std::process::Command;

mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn gfortran(args: &[&str], dir: &Path) {
    let out = Command::new("gfortran")
        .args(args)
        .current_dir(dir)
        .output()
        .expect("gfortran starts");
    assert!(
        out.status.success(),
        "gfortran {args:?}: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

/// Given the Fortran sources, when the test program is built and run, then every check passes
/// (plain resolution, bits, gradients, correlation, errors, notes, seams and the reference file).
#[test]
fn the_fortran_measured_procedures_pass_their_program() {
    let lib = root().join("target/release/libricemath_aero_basic_capi.a");
    if !tool_present("gfortran", "--version") || !lib.exists() {
        let _ = std::io::Write::write_all(
            &mut std::io::stderr(),
            "skipped: gfortran or the C library is not available\n".as_bytes(),
        );
        return;
    }
    let work = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("fortran_uncertain");
    std::fs::create_dir_all(&work).expect("work folder");
    let src = root().join("fortran/src");
    let flags = [
        "-std=f2018",
        "-Wall",
        "-Wextra",
        "-Werror",
        "-ffp-contract=off",
    ];
    let plain_src = src.join("ricemath_aerobasic.f90");
    let measured_src = src.join("ricemath_aerobasic_uncertain.f90");
    let test_src = root().join("fortran/test/uncertain.f90");
    for (file, object) in [(&plain_src, "plain.o"), (&measured_src, "measured.o")] {
        let mut args = flags.to_vec();
        args.extend(["-c", file.to_str().unwrap(), "-o", object, "-I", "."]);
        gfortran(&args, &work);
    }
    let mut args = flags.to_vec();
    args.extend([
        test_src.to_str().unwrap(),
        "plain.o",
        "measured.o",
        "-I",
        ".",
        "-o",
        "uncertain_test",
        lib.to_str().unwrap(),
        "-ldl",
        "-lpthread",
        "-lm",
    ]);
    gfortran(&args, &work);
    let run = Command::new(work.join("uncertain_test"))
        .current_dir(root().join("fortran"))
        .output()
        .expect("the test program runs");
    let text = String::from_utf8_lossy(&run.stdout);
    assert!(
        run.status.success(),
        "{text}{}",
        String::from_utf8_lossy(&run.stderr)
    );
    assert!(text.contains("all checks passed"), "{text}");
}

/// Given the Fortran user page, when its text is read, then plain usage comes first and a later
/// separate section pairs the calls, explains the note text and says plain calls do not change.
#[test]
fn the_fortran_page_puts_plain_usage_first() {
    let page = std::fs::read_to_string(root().join("fortran/README.md")).expect("page");
    let at = |needle: &str| {
        page.find(needle)
            .unwrap_or_else(|| panic!("missing: {needle}"))
    };
    let plain = at("## Plain usage");
    let paired = at("## Measured inputs: paired calls");
    let notes = at("### Note access");
    let unchanged = at("## Plain calls do not change");
    assert!(plain < paired && paired < notes && notes < unchanged);
    let before = &page[..paired];
    assert!(!before.contains("std_dev") && !before.contains("measured"));
    assert!(page[notes..unchanged].contains("aerobasic_note_text"));
    assert!(page[unchanged..].contains("plain call keeps its arguments"));
}

/// Given the in-scope inventory, when the module source is read, then each Fortran function that
/// the scope document marks in scope has a same-name generic with its plain specific procedure.
#[test]
fn every_in_scope_fortran_function_has_a_generic() {
    let module =
        std::fs::read_to_string(root().join("fortran/src/ricemath_aerobasic.f90")).unwrap();
    let measured =
        std::fs::read_to_string(root().join("fortran/src/ricemath_aerobasic_uncertain.f90"))
            .unwrap();
    let scope = std::fs::read_to_string(root().join("docs/uncertainty-scope.md")).unwrap();
    let mut seen = 0;
    for line in scope.lines().filter(|l| l.contains("| In scope |")) {
        let name = line.split('`').nth(1).unwrap().rsplit("::").next().unwrap();
        if !module.contains(&format!("subroutine plain_{name}(")) {
            continue; // not in the Fortran binding
        }
        seen += 1;
        let generic = format!("interface aerobasic_{name}\n    module procedure ");
        assert!(module.contains(&generic), "plain generic of {name}");
        assert!(measured.contains(&generic), "measured generic of {name}");
    }
    assert_eq!(seen, 26); // 22 earlier + 4 airspeed/viscosity functions added to the binding
}
