//! Checks that README.md, the crates.io page of the crate, is written for users of the crate.

mod number_forms_support;

const README: &str = include_str!("../README.md");

/// Give the byte position of a heading line in the README.
fn heading(text: &str) -> Option<usize> {
    let line = format!("\n{text}\n");
    README.find(&line)
}

/// Given the README, when reading the first line, then it is the crate name only.
#[test]
fn first_line_is_the_crate_name() {
    assert_eq!(README.lines().next(), Some("# ricemath-aero-basic"));
}

/// Given the README, when reading the introduction, then it describes the calculations first.
#[test]
fn introduction_describes_the_crate() {
    let intro = README
        .lines()
        .skip(1)
        .find(|line| !line.trim().is_empty())
        .unwrap_or_default();
    assert!(!intro.starts_with('#'), "the introduction is missing");
    assert!(
        intro.starts_with("**Languages:**"),
        "the introduction: {intro}"
    );
    let install = heading("## Install").expect("Install heading");
    assert!(README[..install].contains("This library does basic math"));
}

/// Given the README, when finding the main headings, then they come in the user order.
#[test]
fn main_headings_are_in_order() {
    let mut previous = 0;
    for title in [
        "Install",
        "Quick start",
        "Functions",
        "Errors",
        "Number types",
        "Accuracy",
        "Sources",
        "Release notes",
        "Help",
    ] {
        let position = heading(&format!("## {title}")).expect(title);
        assert!(position > previous, "heading out of order: {title}");
        previous = position;
    }
    assert!(!README.contains("## Other languages"));
}

/// Given the README, when reading the install section, then it has the cargo add command.
#[test]
fn install_uses_cargo_add() {
    let (_, install) = README.split_once("\n## Install\n").unwrap_or_default();
    let (install, _) = install.split_once("\n## ").unwrap_or_default();
    assert!(install.contains("cargo add ricemath-aero-basic"));
    assert!(install.contains("ricemath-aero-basic = \"0.1\""));
}

/// Given the README, when searching it, then it has no text about the work on the repository.
#[test]
fn no_repository_work_text() {
    for text in [
        "factory-progress",
        "Factory progress",
        "dev-0",
        "Commits main..",
        "owner",
        "publish = false",
        "path/to/",
        "ready for the",
    ] {
        assert!(!README.contains(text), "README contains {text:?}");
    }
}

/// Given the page, when reading release notes and the footer, then dates and licence are present.
#[test]
fn releases_and_footer_are_present() {
    for text in [
        "0.1.1 (2026-12-08)",
        "0.1.0 (2026-12-07)",
        "https://justanyone.com",
        "Copyright (c) 2026 Kevin J. Rice.",
        "MIT licence",
        "Apache Licence 2.0",
    ] {
        assert!(README.contains(text), "missing {text}");
    }
    assert!(README.trim_end().ends_with("<!-- user-page -->"));
}

/// Given all public functions, when reading their sections, then each contract is complete.
#[test]
fn every_function_has_a_contract() {
    let root = include_str!("../src/lib.rs");
    // Generated forms share the contract of their plain function.
    let generated = number_forms_support::generated_names();
    for line in root.lines().filter(|line| line.starts_with("pub use ")) {
        let (_, names) = line.split_once("::").expect("re-export");
        for name in names
            .trim_matches(['{', '}', ';'])
            .split(',')
            .map(str::trim)
            .filter(|name| name.starts_with(char::is_lowercase))
            .filter(|name| !generated.contains(*name))
        {
            let title = format!("\n### `{name}`\n");
            assert_eq!(README.matches(&title).count(), 1, "section for {name}");
            let (_, body) = README.split_once(&title).expect("function section");
            let body = body.split("\n##").next().unwrap_or_default();
            for label in [
                "In plain words",
                "Call",
                "Inputs",
                "Result",
                "Errors",
                "Example",
                "Method",
            ] {
                assert!(body.contains(&format!("**{label}:**")), "{name}: {label}");
            }
            let (_, inputs) = body.split_once("**Inputs:**\n\n").expect("Inputs");
            let mut items = inputs.lines().take_while(|line| !line.is_empty());
            assert!(
                items.all(|line| line.starts_with("- `")
                    && line.contains("`: type `")
                    && line.contains("; unit ")
                    && line.contains("; limits ")),
                "{name}: input list"
            );
            assert!(inputs.starts_with("- `"), "{name}: no input item");
            assert!(README.contains(&format!("](#{name})")));
        }
    }
}

/// Given the README, when listing its tables, then none has four or more columns.
#[test]
fn tables_fit_a_narrow_column() {
    for line in README.lines().filter(|line| line.starts_with('|')) {
        assert!(line.matches('|').count() <= 4, "wide table: {line}");
    }
}

/// Given the README code blocks of Rust, when measuring lines, then none is over 72 characters.
#[test]
fn rust_code_lines_fit_a_narrow_column() {
    for (index, block) in README.split("```").enumerate() {
        let is_rust = block.starts_with("rust\n") || block.contains("\npub fn ");
        if index % 2 == 1 && is_rust {
            for line in block.lines() {
                assert!(line.chars().count() <= 72, "long line: {line}");
            }
        }
    }
}

/// Given a user page with a registry absence claim, when checked, then it reports the page.
#[test]
fn registry_absence_claims_are_rejected_with_the_page_name() {
    let sample = "The package is not on NuGet yet.";
    let page = "sample/README.md";
    let finding = registry_absence_finding(page, sample);
    assert_eq!(
        finding.as_deref(),
        Some("sample/README.md: The package is not on NuGet yet.")
    );
}

/// Return a named finding for a user-facing registry absence claim.
fn registry_absence_finding(page: &str, text: &str) -> Option<String> {
    let registries = ["nuget", "maven central", "npm", "cpan", "pypi", "crates.io"];
    let absence = [
        "not on",
        "not yet on",
        "not in",
        "not published",
        "nothing is published",
    ];
    text.lines().find_map(|line| {
        let lower = line.to_ascii_lowercase();
        let contains_registry = registries.iter().any(|registry| lower.contains(registry));
        let claims_absence = absence.iter().any(|phrase| lower.contains(phrase));
        (contains_registry && claims_absence).then(|| format!("{page}: {}", line.trim()))
    })
}

/// Given the user pages of the repository, when checked, then none says a package is absent from its registry.
///
/// The pages outside the crate are read at run time, never with `include_str!`, so the test
/// still builds from the unpacked crate, where those folders are absent; it then reports a skip.
#[test]
fn user_pages_have_no_registry_absence_claims() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let pages = [
        "README.md",
        "csharp/README.md",
        "java/README.md",
        "perl/README.md",
        "docs/perl.md",
        "vb/README.md",
        "docs/go.md",
        "docs/ada.md",
    ];
    let repository_checkout = root.join("csharp").is_dir();
    if !repository_checkout {
        eprintln!("skipped: the repository folders are absent from this package");
    }
    for path in pages {
        if !repository_checkout && path != "README.md" {
            continue;
        }
        let Ok(page) = std::fs::read_to_string(root.join(path)) else {
            continue;
        };
        assert!(
            registry_absence_finding(path, &page).is_none(),
            "registry claim in {path}"
        );
    }
}
