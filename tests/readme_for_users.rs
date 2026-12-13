//! Checks that README.md, the crates.io page of the crate, is written for users of the crate.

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
    assert!(intro.contains("calculates"), "the introduction: {intro}");
}

/// Given the README, when finding the main headings, then they come in the user order.
#[test]
fn main_headings_are_in_order() {
    let install = heading("## Install");
    let example = heading("## Example");
    let citations = heading("## Citations and licence");
    assert!(install.is_some() && example.is_some() && citations.is_some());
    assert!(install < example && example < citations);
    if let Some(languages) = heading("## Other languages") {
        assert!(example < Some(languages));
    }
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
        "Nothing is published",
        "publish = false",
        "path/to/",
        "ready for the",
    ] {
        assert!(!README.contains(text), "README contains {text:?}");
    }
}

/// Given the README, when reading other languages, then each one has a header, a status and a link.
#[test]
fn other_languages_have_status_and_link() {
    let (_, languages) = README
        .split_once("\n## Other languages\n")
        .unwrap_or_default();
    let (languages, _) = languages.split_once("\n## ").unwrap_or_default();
    let mut found = Vec::new();
    for section in languages.split("\n### ").skip(1) {
        let (name, body) = section.split_once('\n').unwrap_or_default();
        let has_status = body.contains("Status: complete, not yet published.")
            || body.contains("Status: complete. ")
            || body.contains("Status: partial.");
        assert!(has_status, "no status for {name}");
        assert!(body.contains("See [docs/"), "no document link for {name}");
        found.push(name);
    }
    assert_eq!(found, ["Python", "C", "WebAssembly and JavaScript"]);
}
