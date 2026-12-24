//! Checks that the Python and R pages give the plain call first and the uncertainty section later.

/// Give the byte position of a text in a page, or fail with the page name.
fn at(page: &str, name: &str, text: &str) -> usize {
    page.find(text)
        .unwrap_or_else(|| panic!("{name} lacks {text}"))
}

/// Given the three pages, when comparing section order, then plain calls come first and the later section keeps the sentence.
#[test]
fn plain_calls_come_first() {
    let pages = [
        (
            "python/README.md",
            include_str!("../python/README.md"),
            "## Numbers with a standard deviation",
        ),
        (
            "docs/python.md",
            include_str!("../docs/python.md"),
            "## Numbers with a standard deviation",
        ),
        (
            "r/README.md",
            include_str!("../r/README.md"),
            "## Uncertain numbers",
        ),
    ];
    for (name, page, heading) in pages {
        let section = at(page, name, heading);
        let plain = at(page, name, "```");
        assert!(plain < section, "{name}: plain example after the section");
        assert!(
            page[section..].contains("Plain calls do not change."),
            "{name}"
        );
    }
}
