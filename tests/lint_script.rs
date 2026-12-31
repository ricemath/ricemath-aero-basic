//! Checks language selection and lint failures with isolated tools and a temporary repository.
#![cfg(unix)]

use std::fs;
use std::os::unix::fs::{PermissionsExt, symlink};
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

struct Tree(PathBuf);

impl Drop for Tree {
    fn drop(&mut self) {
        fs::remove_dir_all(&self.0).unwrap();
    }
}

fn git(root: &Path, args: &[&str]) {
    let out = Command::new("/usr/bin/git")
        .args(args)
        .current_dir(root)
        .env("GIT_CONFIG_NOSYSTEM", "1")
        .env("GIT_CONFIG_GLOBAL", "/dev/null")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

fn tree(name: &str) -> Option<Tree> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("tools").is_dir() {
        eprintln!("lint script: tools/ is absent from the crate package");
        return None;
    }
    let script = root.join("tools/lint.sh");
    assert!(script.is_file(), "tools/lint.sh is missing");
    let temp = std::env::temp_dir().join(format!("aero-lint-{name}-{}", std::process::id()));
    fs::create_dir(&temp).unwrap();
    let tree = Tree(temp);
    for folder in ["tools", "wasm", "cobol", "bin", "home"] {
        fs::create_dir(tree.0.join(folder)).unwrap();
    }
    fs::copy(script, tree.0.join("tools/lint.sh")).unwrap();
    fs::write(tree.0.join("wasm/base.mjs"), "// base\n").unwrap();
    fs::write(tree.0.join("cobol/base.cob"), "base\n").unwrap();
    for name in [
        "git", "dirname", "mktemp", "rm", "cut", "sort", "grep", "cat", "touch", "find", "sed",
    ] {
        symlink(format!("/usr/bin/{name}"), tree.0.join("bin").join(name)).unwrap();
    }
    git(&tree.0, &["init", "-q"]);
    git(&tree.0, &["add", "."]);
    git(
        &tree.0,
        &[
            "-c",
            "user.name=Lint Test",
            "-c",
            "user.email=lint@example.invalid",
            "commit",
            "-qm",
            "initial",
        ],
    );
    git(&tree.0, &["update-ref", "refs/remotes/origin/main", "HEAD"]);
    Some(tree)
}

fn linter(tree: &Tree, name: &str, code: i32) {
    let path = tree.0.join("bin").join(name);
    fs::write(&path, format!("#!/bin/sh\nexit {code}\n")).unwrap();
    fs::set_permissions(path, fs::Permissions::from_mode(0o755)).unwrap();
}

fn run(tree: &Tree, args: &[&str]) -> Output {
    Command::new("/bin/sh")
        .arg(tree.0.join("tools/lint.sh"))
        .args(args)
        .env_clear()
        .env("PATH", tree.0.join("bin"))
        .env("HOME", tree.0.join("home"))
        .output()
        .unwrap()
}

fn text(out: &Output) -> String {
    String::from_utf8_lossy(&[out.stdout.as_slice(), out.stderr.as_slice()].concat()).into_owned()
}

#[test]
fn clean_branch_names_no_language() {
    let Some(tree) = tree("clean") else { return };
    let out = run(&tree, &[]);
    assert!(out.status.success(), "{}", text(&out));
    assert!(!text(&out).contains("lint:"), "{}", text(&out));
}

#[test]
fn untracked_modified_and_committed_files_select_only_their_language() {
    let Some(tree) = tree("select") else { return };
    linter(&tree, "node", 0);
    linter(&tree, "tsc", 0);
    fs::write(tree.0.join("wasm/new.mjs"), "// untracked\n").unwrap();
    for stage in 0..3 {
        if stage == 1 {
            git(&tree.0, &["add", "wasm/new.mjs"]);
            git(
                &tree.0,
                &[
                    "-c",
                    "user.name=Lint Test",
                    "-c",
                    "user.email=lint@example.invalid",
                    "commit",
                    "-qm",
                    "change",
                ],
            );
        } else if stage == 2 {
            fs::write(tree.0.join("wasm/base.mjs"), "// modified\n").unwrap();
        }
        let out = run(&tree, &[]);
        assert!(out.status.success(), "{}", text(&out));
        assert_eq!(text(&out).trim(), "lint: wasm is done");
    }
}

#[test]
fn finding_exits_one_and_names_language() {
    let Some(tree) = tree("finding") else { return };
    linter(&tree, "node", 1);
    linter(&tree, "tsc", 0);
    fs::write(tree.0.join("wasm/new.mjs"), "invalid\n").unwrap();
    let out = run(&tree, &[]);
    assert_eq!(out.status.code(), Some(1), "{}", text(&out));
    assert!(text(&out).contains("lint: wasm has findings"));
    assert!(!text(&out).contains("lint: cobol"));
}

#[test]
fn missing_tool_fails_and_all_continues_with_the_other_language() {
    let Some(tree) = tree("missing") else { return };
    linter(&tree, "cobc", 0);
    let out = run(&tree, &["--all"]);
    assert_eq!(out.status.code(), Some(1), "{}", text(&out));
    assert!(text(&out).contains("node"), "{}", text(&out));
    assert!(text(&out).contains("lint: wasm has findings"));
    assert!(text(&out).contains("lint: cobol is done"));
    let out = run(&tree, &["--list"]);
    assert!(out.status.success());
    assert_eq!(text(&out), "wasm\ncobol\n");
}
