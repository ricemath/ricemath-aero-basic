//! Checks of the complete program on the Fortran user page: the program in the `## Example`
//! section is the file `fortran/example/quickstart.f90`, it compiles with gfortran against the C
//! library, runs, and prints exactly the output block that the page shows below it (skipped when
//! gfortran or the C library is absent, as the other Fortran tests are).

use std::path::{Path, PathBuf};
use std::process::Command;

mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

/// Returns each fenced block of the page as (info string, body without the fence lines).
fn fenced_blocks(page: &str) -> Vec<(String, String)> {
    let mut blocks = Vec::new();
    let mut open: Option<(String, String)> = None;
    for line in page.lines() {
        match open.as_mut() {
            None => {
                if let Some(info) = line.strip_prefix("```") {
                    open = Some((info.trim().to_string(), String::new()));
                }
            }
            Some((info, body)) => {
                if line.trim_end() == "```" {
                    blocks.push((info.clone(), body.clone()));
                    open = None;
                } else {
                    body.push_str(line);
                    body.push('\n');
                }
            }
        }
    }
    blocks
}

/// Returns the blocks that follow the `## Example` heading and come before the next `## ` heading.
fn example_blocks(page: &str) -> Vec<(String, String)> {
    let start = page
        .find("\n## Example\n")
        .expect("the page has a ## Example section")
        + "\n## Example\n".len();
    let rest = &page[start..];
    let end = rest.find("\n## ").unwrap_or(rest.len());
    fenced_blocks(&rest[..end])
}

/// The crate that `cargo package` makes does not ship `fortran/`; there the checks are skipped.
fn page_in_checkout() -> bool {
    let present = root().join("fortran/README.md").exists();
    if !present {
        let _ = std::io::Write::write_all(
            &mut std::io::stderr(),
            "skipped: fortran/ is not in this package\n".as_bytes(),
        );
    }
    present
}

fn same_lines(a: &str, b: &str) -> bool {
    let lines = |s: &str| -> Vec<String> { s.lines().map(|l| l.trim_end().to_string()).collect() };
    lines(a) == lines(b)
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

/// Given the Fortran user page, when its `## Example` section is read, then it has a Fortran
/// program of 10 to 30 lines that equals fortran/example/quickstart.f90, then the output block.
#[test]
fn the_example_section_shows_the_example_file() {
    if !page_in_checkout() {
        return;
    }
    let page = std::fs::read_to_string(root().join("fortran/README.md")).expect("page");
    let blocks = example_blocks(&page);
    let (info, program) = blocks.first().expect("the example has a program block");
    assert_eq!(info, "fortran", "the program block is Fortran");
    let lines = program.lines().count();
    assert!((10..=30).contains(&lines), "program has {lines} lines");
    let file = std::fs::read_to_string(root().join("fortran/example/quickstart.f90"))
        .expect("the example file");
    assert!(
        same_lines(program, &file),
        "page program differs from the example file"
    );
    assert!(blocks.len() >= 2, "the example has an output block");
}

/// Given the complete program on the page, when gfortran compiles it against the C library and it
/// runs, then its standard output equals the output block the page shows.
#[test]
fn the_example_program_prints_the_output_the_page_shows() {
    let lib = root().join("target/release/libricemath_aero_basic_capi.a");
    if !page_in_checkout() {
        return;
    }
    if !tool_present("gfortran", "--version") || !lib.exists() {
        let _ = std::io::Write::write_all(
            &mut std::io::stderr(),
            "skipped: gfortran or the C library is not available\n".as_bytes(),
        );
        return;
    }
    let page = std::fs::read_to_string(root().join("fortran/README.md")).expect("page");
    let blocks = example_blocks(&page);
    let (_, program) = blocks.first().expect("the example has a program block");
    let (_, expected) = blocks.get(1).expect("the example has an output block");

    let work = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("fortran_readme_example");
    std::fs::create_dir_all(&work).expect("work folder");
    std::fs::write(work.join("quickstart.f90"), program).expect("write the program");
    let module_src = root().join("fortran/src/ricemath_aerobasic.f90");
    let flags = ["-std=f2018", "-Wall", "-Wextra", "-Werror"];
    let mut args = flags.to_vec();
    args.extend([
        "-c",
        module_src.to_str().unwrap(),
        "-o",
        "module.o",
        "-I",
        ".",
    ]);
    gfortran(&args, &work);
    let mut args = flags.to_vec();
    args.extend([
        "quickstart.f90",
        "module.o",
        "-I",
        ".",
        "-o",
        "quickstart",
        lib.to_str().unwrap(),
        "-ldl",
        "-lpthread",
        "-lm",
    ]);
    gfortran(&args, &work);
    let run = Command::new(work.join("quickstart"))
        .output()
        .expect("the program runs");
    let text = String::from_utf8_lossy(&run.stdout).to_string();
    assert!(
        run.status.success(),
        "the program stops: {}",
        String::from_utf8_lossy(&run.stderr)
    );
    assert!(
        same_lines(&text, expected),
        "printed:\n{text}\npage shows:\n{expected}"
    );
}
