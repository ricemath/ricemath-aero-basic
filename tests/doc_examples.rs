//! Executable README and guide examples, checked against their published Rust blocks.

mod number_forms_support;
mod common;
mod tool_present;

use common::Case;
use ricemath_aero_basic::{Error, Float, TrailingEdge, naca4_surface};

/// Given the crate root exports, when reading the index, then each function has one row.
#[test]
fn readme_indexes_every_root_function() {
    let readme = include_str!("../README.md");
    let root = include_str!("../src/lib.rs");
    // Generated forms share the contract of their plain function.
    let generated = number_forms_support::generated_names();
    let mut count = 0;
    for line in root.lines().filter(|line| line.starts_with("pub use ")) {
        let Some((_, names)) = line.split_once("::") else {
            continue;
        };
        for name in names
            .trim_matches(['{', '}', ';'])
            .split(',')
            .map(str::trim)
            .filter(|name| name.starts_with(char::is_lowercase))
            .filter(|name| !generated.contains(*name))
        {
            assert_eq!(readme.matches(&format!("- [`{name}`](#{name})")).count(), 1);
            count += 1;
        }
    }
    assert_eq!(
        readme
            .lines()
            .filter(|line| line.starts_with("- [`"))
            .count(),
        count
    );
}

/// Check that every published Rust block has an executable test body.
fn check_blocks(page: &str) {
    let tests = include_str!("doc_examples.rs")
        .split_whitespace()
        .collect::<String>();
    let blocks = page.split("```rust\n").skip(1).collect::<Vec<_>>();
    assert_eq!(blocks.len(), 1, "each page has one executable example");
    for block in blocks {
        let (body, _) = block.split_once("```").expect("Rust block must close");
        assert!(tests.contains(&body.split_whitespace().collect::<String>()));
    }
}

/// Collect Rust libraries from the profile's dependency and build-output folders.
fn libraries(
    directory: &std::path::Path,
    paths: &mut Vec<std::path::PathBuf>,
) -> std::io::Result<()> {
    for entry in std::fs::read_dir(directory)? {
        let path = entry?.path();
        if path.is_file() && path.extension().is_some_and(|ext| ext == "rlib") {
            paths.push(path);
        } else if path.is_dir()
            && path.file_name().is_some_and(|name| {
                name != "incremental" && name != "examples" && name != ".fingerprint"
            })
        {
            libraries(&path, paths)?;
        }
    }
    Ok(())
}

/// Extract complete programs and their adjacent output blocks into one compilation unit.
fn readme_programs(readme: &str) -> Result<(String, Vec<&str>), Box<dyn core::error::Error>> {
    use core::fmt::Write;

    let mut source = String::new();
    let mut expected = Vec::new();
    for (index, block) in readme.split("```rust\n").skip(1).enumerate() {
        let (body, rest) = block.split_once("```").ok_or("unclosed Rust block")?;
        let rest = rest.trim_start();
        let rest = rest
            .strip_prefix("```text\n")
            .ok_or("example needs an output block")?;
        let (output, _) = rest.split_once("```").ok_or("unclosed output block")?;
        expected.push(output);
        writeln!(
            source,
            "mod example_{index} {{ {} }}",
            body.replace("fn main()", "pub fn main()")
        )?;
    }
    source.push_str("fn main() -> Result<(), ricemath_aero_basic::Error> { match std::env::args().nth(1).as_deref() {");
    for index in 0..expected.len() {
        write!(source, "Some(\"{index}\") => example_{index}::main(),")?;
    }
    source.push_str("_ => Ok(()) } }");
    Ok((source, expected))
}

/// Given incomplete example blocks, when extracting programs, then a missing output is rejected.
#[test]
fn readme_examples_require_closed_blocks_and_output() {
    for page in [
        "```rust\nfn main() {}",
        "```rust\nfn main() {}\n```",
        "```rust\nfn main() {}\n```\n\n```text\nmissing close",
    ] {
        assert!(readme_programs(page).is_err());
    }
}

/// Map a target triple to the operating system name of `std::env::consts::OS`.
fn triple_os(triple: &str) -> &'static str {
    if triple.contains("darwin") {
        "macos"
    } else if triple.contains("linux") {
        "linux"
    } else if triple.contains("windows") {
        "windows"
    } else {
        "other"
    }
}

/// Compare the `host:` line of `rustc -vV` with the running program.
/// Returns `Ok(true)` when rustc builds for this processor and system, and an error when there is no host line.
fn rustc_builds_for_this_system(verbose: &str, arch: &str, os: &str) -> Result<bool, &'static str> {
    let host = verbose
        .lines()
        .find_map(|line| line.strip_prefix("host: "))
        .ok_or("rustc -vV has no host line")?
        .trim();
    let host_arch = host.split('-').next().unwrap_or_default();
    Ok(host_arch == arch && triple_os(host) == os)
}

/// Given rustc -vV output and a running system, when compared, then only a matching host is yes.
#[test]
fn rustc_host_comparison_decides_skip() {
    let linux = "release: 1.100.1\nhost: x86_64-unknown-linux-gnu\n";
    let darwin = "host: x86_64-apple-darwin\n";
    assert_eq!(
        rustc_builds_for_this_system(linux, "x86_64", "linux"),
        Ok(true)
    );
    assert_eq!(
        rustc_builds_for_this_system(linux, "aarch64", "linux"),
        Ok(false)
    );
    assert_eq!(
        rustc_builds_for_this_system(darwin, "x86_64", "linux"),
        Ok(false)
    );
    assert_eq!(
        rustc_builds_for_this_system(darwin, "x86_64", "macos"),
        Ok(true)
    );
    assert!(rustc_builds_for_this_system("release: 1.100.1\n", "x86_64", "linux").is_err());
}

/// Return true when rustc builds for this processor and system; otherwise print the skip line,
/// or fail when `RICEMATH_REPO_TESTS=1` is set.
fn native_system() -> Result<bool, Box<dyn core::error::Error>> {
    use std::process::Command;
    let verbose = Command::new("rustc").arg("-vV").output()?;
    let verbose = String::from_utf8(verbose.stdout)?;
    if !rustc_builds_for_this_system(&verbose, std::env::consts::ARCH, std::env::consts::OS)? {
        let host = verbose
            .lines()
            .find_map(|line| line.strip_prefix("host: "))
            .unwrap_or_default();
        if std::env::var_os("RICEMATH_REPO_TESTS").is_some_and(|value| value == "1") {
            return Err(
                format!("examples skipped under RICEMATH_REPO_TESTS=1 (host {host})").into(),
            );
        }
        println!(
            "skipped: rustc builds for {host}; this program runs on {} {}",
            std::env::consts::ARCH,
            std::env::consts::OS
        );
        return Ok(false);
    }
    Ok(true)
}

/// Given every README example, when compiled and run, then stdout equals its next output block.
#[test]
fn readme_examples_print_documented_results() -> Result<(), Box<dyn core::error::Error>> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    if !native_system()? {
        return Ok(());
    }

    let (source, expected) = readme_programs(include_str!("../README.md"))?;
    assert_eq!(expected.len(), 21, "two quick starts and 19 functions");
    run_documented(source, &expected, "readme")
}

/// Compile the example programs and compare each printed result with its documented block.
fn run_documented(
    source: String,
    expected: &[&str],
    label: &str,
) -> Result<(), Box<dyn core::error::Error>> {
    use std::process::Command;
    let executable = std::env::current_exe()?;
    let profile = executable
        .ancestors()
        .find(|path| path.join("incremental").is_dir())
        .ok_or("missing Cargo profile directory")?;
    let mut paths = Vec::new();
    libraries(profile, &mut paths)?;
    let library = paths
        .iter()
        .find(|path| {
            path.file_name().is_some_and(|name| {
                let name = name.to_string_lossy();
                name.starts_with("libricemath_aero_basic-") && name.ends_with(".rlib")
            })
        })
        .ok_or("missing crate library")?;
    let directory = std::env::temp_dir().join(format!("aero-{label}-{}", std::process::id()));
    std::fs::create_dir_all(&directory)?;
    let input = directory.join("examples.rs");
    let binary = directory.join(format!("examples{}", std::env::consts::EXE_SUFFIX));
    std::fs::write(&input, source)?;
    let mut command = Command::new("rustc");
    command
        .arg("--edition=2024")
        .arg(&input)
        .arg("--extern")
        .arg(format!("ricemath_aero_basic={}", library.display()))
        .arg("-o")
        .arg(&binary);
    for path in &paths {
        if let Some(parent) = path.parent() {
            command
                .arg("-L")
                .arg(format!("dependency={}", parent.display()));
        }
    }
    let compiled = command.output()?;
    assert!(
        compiled.status.success(),
        "{}",
        String::from_utf8_lossy(&compiled.stderr)
    );
    for (index, expected) in expected.iter().enumerate() {
        let output = Command::new(&binary).arg(index.to_string()).output()?;
        assert!(
            output.status.success(),
            "example {index}: {}",
            String::from_utf8_lossy(&output.stderr)
        );
        let actual = String::from_utf8(output.stdout)?;
        if actual != *expected {
            return Err(
                format!("example {index} prints {actual:?}, page says {expected:?}").into(),
            );
        }
    }
    Ok(())
}

/// Read the examples page when the package is tested from the repository checkout.
fn examples_page() -> Result<Option<String>, Box<dyn core::error::Error>> {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let folder = root.join("docs/pages");
    if !folder.is_dir() {
        println!("skipped: docs/pages is not present in the unpacked crate");
        return Ok(None);
    }
    Ok(Some(std::fs::read_to_string(folder.join("examples.md"))?))
}

/// Split the examples page into one program per `##` section: its Rust block and its printed result.
fn page_programs(page: &str) -> Result<(String, Vec<&str>), Box<dyn core::error::Error>> {
    use core::fmt::Write;

    let mut source = String::new();
    let mut expected = Vec::new();
    for (index, section) in page.split("\n## ").skip(1).enumerate() {
        let (_, after_open) = section
            .split_once("```rust\n")
            .ok_or("example needs a Rust block")?;
        let (body, rest) = after_open.split_once("```").ok_or("unclosed Rust block")?;
        let (_, after_text) = rest
            .split_once("```text\n")
            .ok_or("example needs a printed result")?;
        let (output, _) = after_text
            .split_once("```")
            .ok_or("unclosed printed result")?;
        expected.push(output);
        writeln!(
            source,
            "mod example_{index} {{ {} }}",
            body.replace("fn main()", "pub fn main()")
        )?;
    }
    if expected.is_empty() {
        return Err("examples page has no examples".into());
    }
    source.push_str("fn main() -> Result<(), ricemath_aero_basic::Error> { match std::env::args().nth(1).as_deref() {");
    for index in 0..expected.len() {
        write!(source, "Some(\"{index}\") => example_{index}::main(),")?;
    }
    source.push_str("_ => Ok(()) } }");
    Ok((source, expected))
}

/// Given the examples page, when each example is compiled and run, then each printed result matches.
#[test]
fn examples_page_prints_documented_results() -> Result<(), Box<dyn core::error::Error>> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    if !native_system()? {
        return Ok(());
    }
    let Some(page) = examples_page()? else {
        return Ok(());
    };
    let (source, expected) = page_programs(&page)?;
    assert!(
        (3..=6).contains(&expected.len()),
        "the page has three to six worked examples"
    );
    run_documented(source, &expected, "page")
}

/// Given the examples page with one wrong printed number, when run, then the check fails.
#[test]
fn examples_page_wrong_number_fails() -> Result<(), Box<dyn core::error::Error>> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    if !native_system()? {
        return Ok(());
    }
    let Some(page) = examples_page()? else {
        return Ok(());
    };
    let wrong = page.replacen("\nupper ", "\nupper 9", 1);
    let (source, expected) = page_programs(&wrong)?;
    assert!(run_documented(source, &expected, "wrong").is_err());
    Ok(())
}

/// Given NACA 2412 parameters, when computing surface points, then upper lies above lower.
#[test]
fn readme_quick_start_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, naca4_surface};

    // NACA 2412: camber, camber position, thickness and sample position in chord units.
    let m = 0.02_f64;
    let p = 0.4;
    let t = 0.12;
    let x = 0.3;
    let [xu, yu, xl, yl] = naca4_surface(m, p, t, x, TrailingEdge::Open)?;
    assert!(xu < xl && yu > yl);
    Ok::<(), Error>(())
}

/// Replay all surface fixture methods for the API used in the quick start.
fn surface<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    Ok(naca4_surface(
        c.arg(0),
        c.arg(1),
        c.arg(2),
        c.arg(3),
        c.trailing_edge().unwrap_or(TrailingEdge::Open),
    )?
    .to_vec())
}

/// Given both float types, when replaying the example API, then O and X bounds hold.
#[test]
fn readme_surface_fixture_routes() {
    common::replay::<f64, _>("naca4_surface", surface);
    common::replay::<f32, _>("naca4_surface", surface);
}

/// Given all task guides, when Rust blocks are read, then each body runs below.
#[test]
fn guide_rust_blocks_match_tests() {
    let guides = [
        include_str!("../docs/guide/naca-airfoil-coordinates.md"),
        include_str!("../docs/guide/thin-airfoil-lift-and-moment.md"),
        include_str!("../docs/guide/joukowski-airfoil-lift-and-pressure.md"),
        include_str!("../docs/guide/hess-smith-airfoil-pressure.md"),
        include_str!("../docs/guide/wing-lift-and-induced-drag.md"),
        include_str!("../docs/guide/solve-dense-linear-system.md"),
    ];
    for guide in guides {
        check_blocks(guide);
    }
}

/// Given valid naca airfoil coordinates inputs, when called, then results satisfy the model checks.
#[test]
fn naca_airfoil_coordinates_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, naca4_nodes, naca4_surface, naca5_surface};
    use std::io::Write;
    let (m, p, t, x) = (0.02_f64, 0.4, 0.12, 0.3); // Chord fractions: NACA 2412.
    let four = naca4_surface(m, p, t, x, TrailingEdge::Closed)?;
    let five = naca5_surface(0.3, 0.15, t, x, TrailingEdge::Closed)?;
    let mut nodes = [[0.0; 2]; 25]; // 24 panels; coordinates in chord units.
    naca4_nodes(m, p, t, TrailingEdge::Closed, &mut nodes)?;
    assert!(four[1] > four[3] && five[1] > five[3]);
    assert!(nodes.iter().flatten().all(|value| value.is_finite()));
    let output = (four, five, nodes);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given valid thin airfoil lift and moment inputs, when called, then results satisfy the model checks.
#[test]
fn thin_airfoil_lift_and_moment_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, thin_naca4, thin_naca4_fourier};
    use std::io::Write;
    let (m, p, alpha) = (0.02_f64, 0.4, 0.1); // Camber fractions; incidence in rad.
    let [alpha_l0, cl, cm_le, cm_c4] = thin_naca4(m, p, alpha)?;
    let a1 = thin_naca4_fourier(m, p, 1)?;
    assert!((cm_le - (cm_c4 - cl / 4.0)).abs() <= f64::EPSILON);
    let output = (alpha_l0, cl, cm_le, cm_c4, a1);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given valid joukowski airfoil lift and pressure inputs, when called, then results satisfy the model checks.
#[test]
fn joukowski_airfoil_lift_and_pressure_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, joukowski_cp, joukowski_lift, joukowski_point};
    use std::io::Write;
    let (mux, muy) = (0.1_f64, 0.05); // Offsets in map length units.
    let (alpha, theta) = (0.1, core::f64::consts::FRAC_PI_2); // Radians.
    let point = joukowski_point(mux, muy, theta)?;
    let [cl, chord, gamma] = joukowski_lift(mux, muy, alpha)?;
    let cp = joukowski_cp(mux, muy, alpha, theta)?;
    assert!((cl - 2.0 * gamma / chord).abs() <= f64::EPSILON);
    let output = (point, cl, chord, gamma, cp);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given valid hess smith airfoil pressure inputs, when called, then results satisfy the model checks.
#[test]
fn hess_smith_airfoil_pressure_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, TrailingEdge, hess_smith, naca4_nodes};
    use std::io::Write;
    let mut nodes = [[0.0_f64; 2]; 25]; // 24 panels in chord units.
    naca4_nodes(0.02, 0.4, 0.12, TrailingEdge::Closed, &mut nodes)?;
    let mut work = [0.0; 25 * 26];
    let mut cp = [0.0; 24];
    let alpha = 0.0698; // Radians.
    let [cl_circulation, cl_pressure, cm_origin] = hess_smith(&nodes, alpha, &mut work, &mut cp)?;
    assert!(cp.iter().all(|value| value.is_finite()));
    let output = (cl_circulation, cl_pressure, cm_origin, cp);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given valid wing lift and induced drag inputs, when called, then results satisfy the model checks.
#[test]
fn wing_lift_and_induced_drag_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, elliptic_wing, lifting_line, vlm};
    use std::io::Write;
    let (aspect_ratio, taper, alpha) = (8.0_f64, 0.4, 0.1); // Ratios; incidence in rad.
    let a0 = 2.0 * core::f64::consts::PI; // Section lift slope per radian.
    let elliptic = elliptic_wing(aspect_ratio, a0, alpha)?;
    let mut work = [0.0; 8 * 9]; // n = 8 for both solvers; overwritten on each call.
    let [cl, cdi, e] = lifting_line(aspect_ratio, taper, alpha, 0.0, a0, 8, &mut work)?;
    let swept = vlm(aspect_ratio, taper, 0.2, alpha, 8, &mut work)?; // Sweep in rad.
    assert!(cl > 0.0 && cdi > 0.0 && e > 0.0 && e <= 1.0);
    let output = (elliptic, [cl, cdi, e], swept);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given documented edge inputs, when evaluated, then invalid inputs and undefined results are reported.
#[test]
fn guide_edge_inputs_return_documented_results() -> Result<(), Error> {
    use ricemath_aero_basic::{hess_smith, joukowski_cp, lifting_line, naca4_nodes, naca5_surface};
    assert!(matches!(
        naca5_surface(0.3_f64, 0.0, 0.12, 0.3, TrailingEdge::Closed),
        Err(Error::InvalidInput { name: "p", .. })
    ));
    assert!(matches!(
        joukowski_cp(0.0_f64, 0.0, 0.0, 0.0),
        Err(Error::NotFinite)
    ));
    let mut nodes = [[0.0_f64; 2]; 5];
    naca4_nodes(0.0, 0.0, 0.12, TrailingEdge::Closed, &mut nodes)?;
    assert!(matches!(
        hess_smith(&nodes, 0.1, &mut [], &mut [0.0; 4]),
        Err(Error::InvalidInput { name: "work", .. })
    ));
    let mut work = [0.0_f64; 6];
    let a0 = 2.0 * core::f64::consts::PI;
    assert!(matches!(
        lifting_line(8.0, 0.4, 0.0, 0.0, a0, 2, &mut work),
        Err(Error::NotFinite)
    ));
    Ok(())
}

/// Given README task groups, when following the guide index, then every group has a page and a question mapping.
#[test]
fn guide_index_covers_readme_task_groups() -> Result<(), Box<dyn core::error::Error>> {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let index = std::fs::read_to_string(root.join("docs/guide/index.md"))?;
    let (_, questions) = index
        .split_once("## Which function do I need?")
        .ok_or("missing question map")?;
    let readme = include_str!("../README.md");
    let (_, tasks) = readme
        .split_once("### What you can calculate")
        .ok_or("missing task groups")?;
    let (tasks, _) = tasks.split_once("\n### ").ok_or("missing next section")?;
    for line in tasks.lines().filter(|line| line.starts_with("- [")) {
        let (_, target) = line
            .split_once("](https://github.com/ricemath/ricemath-aero-basic/blob/main/docs/guide/")
            .ok_or("missing guide link")?;
        let (page, _) = target.split_once(')').ok_or("unclosed guide link")?;
        assert!(
            root.join("docs/guide").join(page).is_file(),
            "missing guide: {page}"
        );
        assert!(
            index.contains(&format!("]({page})")),
            "unlisted guide: {page}"
        );
        assert!(
            questions.contains(&format!("]({page})")),
            "missing question mapping: {page}"
        );
    }
    Ok(())
}

/// Given an augmented matrix, when solving in place, then its last column contains the solution.
#[test]
fn solve_dense_linear_system_block_1() -> Result<(), Error> {
    use ricemath_aero_basic::{Error, solve_dense};
    use std::io::Write;
    // 2 x + y = 3, x + 3 y = 5. Each row ends with its right-hand side.
    let mut a = [2.0_f64, 1.0, 3.0, 1.0, 3.0, 5.0];
    solve_dense(&mut a, 2)?;
    let (x, y) = (a[2], a[5]); // The last column now contains the solution.
    assert!((x - 0.8).abs() < 1e-15 && (y - 1.4).abs() < 1e-15);
    let output = (x, y);
    assert!(writeln!(std::io::stdout(), "{output:?}").is_ok());
    Ok::<(), Error>(())
}

/// Given invalid or degenerate dense systems, when solving, then the guide's error cases are returned.
#[test]
fn dense_solve_guide_errors() {
    use ricemath_aero_basic::solve_dense;
    assert!(matches!(
        solve_dense(&mut [1.0_f64, 2.0], 0),
        Err(Error::InvalidInput { name: "n", .. })
    ));
    assert!(matches!(
        solve_dense(&mut [1.0_f64, 2.0], 2),
        Err(Error::InvalidInput { name: "a", .. })
    ));
    assert!(matches!(
        solve_dense(&mut [f64::NAN, 2.0], 1),
        Err(Error::InvalidInput { name: "a", .. })
    ));
    assert_eq!(solve_dense(&mut [0.0_f64, 2.0], 1), Err(Error::Singular));
    assert_eq!(
        solve_dense(&mut [1e-300_f64, 1e300], 1),
        Err(Error::NotFinite)
    );
}

/// Given each numerical public function, when its docs are read, then the f32 policy is explicit.
#[test]
fn numerical_public_docs_state_precision() {
    let sources = [
        include_str!("../src/naca4.rs"),
        include_str!("../src/naca5.rs"),
        include_str!("../src/joukowski.rs"),
        include_str!("../src/thin_airfoil.rs"),
        include_str!("../src/nodes.rs"),
        include_str!("../src/panel.rs"),
        include_str!("../src/lifting_line.rs"),
        include_str!("../src/vlm.rs"),
        include_str!("../src/linalg.rs"),
    ];
    let mut functions = 0;
    let mut sections = 0;
    for source in sources {
        functions += source
            .lines()
            .filter(|line| line.starts_with("pub fn ") && line.contains("<T: Float>"))
            .count();
        sections += source.matches("/// # Precision").count();
    }
    assert_eq!(functions, 18);
    assert_eq!(sections, functions);
}

/// Given Float, Error, `TrailingEdge` and VERSION, when docs are read, then each records provenance.
#[test]
fn shared_items_record_provenance() {
    for (source, item) in [
        (include_str!("../src/float.rs"), "pub trait Float"),
        (include_str!("../src/error.rs"), "pub enum Error"),
        (include_str!("../src/naca4.rs"), "pub enum TrailingEdge"),
        (include_str!("../src/lib.rs"), "pub const VERSION"),
    ] {
        let (head, _) = source.split_once(item).expect("item is present");
        let doc = head
            .lines()
            .rev()
            .take_while(|line| line.starts_with("///") || line.starts_with("#["))
            .collect::<String>();
        assert!(doc.contains("Provenance"), "{item}");
        assert!(doc.contains("```"), "{item}");
    }
}
