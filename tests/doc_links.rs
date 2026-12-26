//! Link check of the README and the guide against the whole repository (not in the crates.io package).

/// Given README and all guide pages, when resolving links, then each target stays inside this repository and exists.
#[test]
fn readme_and_guide_links_resolve() -> Result<(), Box<dyn core::error::Error>> {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).canonicalize()?;
    let mut pages = vec![root.join("README.md")];
    for entry in std::fs::read_dir(root.join("docs/guide"))? {
        let path = entry?.path();
        if path.extension().is_some_and(|extension| extension == "md") {
            pages.push(path);
        }
    }
    for page in pages {
        let text = std::fs::read_to_string(&page)?;
        for link in text.split("](").skip(1) {
            let (target, _) = link.split_once(')').ok_or("unclosed Markdown link")?;
            let target = target.split('#').next().ok_or("missing link target")?;
            if target.starts_with("https://")
                && !target.starts_with("https://github.com/ricemath/ricemath-aero-basic/blob/main/")
            {
                continue;
            }
            let path = if let Some(relative) =
                target.strip_prefix("https://github.com/ricemath/ricemath-aero-basic/blob/main/")
            {
                root.join(relative)
            } else {
                assert!(
                    page != root.join("README.md")
                        || target.is_empty()
                        || target == "docs/matlab.md",
                    "README link must be absolute: {target}"
                );
                page.parent().ok_or("missing page parent")?.join(target)
            };
            assert!(path.exists(), "broken link in {}: {target}", page.display());
            assert!(
                path.canonicalize()?.starts_with(&root),
                "link leaves repository: {target}"
            );
        }
    }
    Ok(())
}
