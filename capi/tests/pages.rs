//! Runs the C examples of docs/c-api.md and compares each printed result with the text block after it.
#![cfg(test)]

use std::path::{Path, PathBuf};
use std::process::Command;

const PAGE: &str = include_str!("../../docs/c-api.md");

/// Remove the two-space list indent of a block and join the lines.
fn unindent(block: &str) -> String {
    block
        .lines()
        .map(|l| l.strip_prefix("  ").unwrap_or(l))
        .collect::<Vec<_>>()
        .join("\n")
}

/// Give the fenced block of `lang` that starts at `from` and the text after its end.
fn fenced<'a>(text: &'a str, fence: &str) -> Option<(&'a str, &'a str)> {
    let start = text.find(fence)? + fence.len();
    let end = text[start..]
        .find("\n  ```")
        .or_else(|| text[start..].find("\n```"))?
        + start;
    Some((&text[start..end], &text[end..]))
}

/// The root of the repository.
fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

/// Build the static library once and give its path.
fn library() -> PathBuf {
    let status = Command::new("cargo")
        .args([
            "build",
            "--offline",
            "--locked",
            "--release",
            "--manifest-path",
            "capi/Cargo.toml",
        ])
        .current_dir(root())
        .status();
    assert!(
        matches!(status, Ok(s) if s.success()),
        "cargo build of the C library failed"
    );
    root().join("target/release/libricemath_aero_basic_capi.a")
}

/// Compile a C source with the static library and give what the program prints.
fn run_c(name: &str, source: &str) -> Vec<String> {
    let dir = std::env::temp_dir().join(format!("capi-pages-{}-{name}", std::process::id()));
    assert!(
        std::fs::create_dir_all(&dir).is_ok(),
        "cannot make a folder"
    );
    let src = dir.join("main.c");
    let exe = dir.join("main");
    assert!(
        std::fs::write(&src, source).is_ok(),
        "cannot write the source"
    );
    let lib = library();
    let built = Command::new("cc")
        .args(["-std=c99", "-Wall", "-Wextra", "-Werror", "-pedantic", "-I"])
        .arg(root().join("capi/include"))
        .arg(&src)
        .arg(&lib)
        .args(["-ldl", "-lpthread", "-lm", "-o"])
        .arg(&exe)
        .output();
    let built = match built {
        Ok(o) => o,
        Err(e) => panic!("cc did not start: {e}"),
    };
    assert!(
        built.status.success(),
        "{name}: {}",
        String::from_utf8_lossy(&built.stderr)
    );
    let run = match Command::new(&exe).output() {
        Ok(o) => o,
        Err(e) => panic!("the program did not start: {e}"),
    };
    assert!(run.status.success(), "{name}: the program failed");
    let _ = std::fs::remove_dir_all(&dir);
    String::from_utf8_lossy(&run.stdout)
        .lines()
        .map(str::to_owned)
        .collect()
}

/// Given the Quick start of the page, when each complete program runs, then it prints the block after it.
#[test]
fn quick_start_programs_print_the_page_output() {
    let quick = PAGE
        .split("\n## Quick start\n")
        .nth(1)
        .and_then(|s| s.split("\n## ").next());
    let Some(mut rest) = quick else {
        panic!("no Quick start section")
    };
    let mut count = 0;
    while let Some((code, after)) = fenced(rest, "```c\n") {
        let Some((want, next)) = fenced(after, "```text\n") else {
            panic!("no output block")
        };
        let got = run_c(&format!("quick{count}"), code);
        let want: Vec<&str> = want.lines().collect();
        assert_eq!(got, want, "Quick start program {count}");
        rest = next.get(4..).unwrap_or("");
        count += 1;
    }
    assert_eq!(
        count, 2,
        "Quick start needs a program with a result and one with an error"
    );
}

/// Given each function section, when its example runs inside `main`, then it prints the block after it.
#[test]
fn function_examples_print_the_page_output() {
    let functions = PAGE
        .split("\n## Functions\n")
        .nth(1)
        .and_then(|s| s.split("\n## ").next());
    let Some(functions) = functions else {
        panic!("no Functions section")
    };
    let mut source = String::from("#include <stdio.h>\n#include \"ricemath_aerobasic.h\"\n");
    let callback = PAGE
        .split("## Wing section callback")
        .nth(1)
        .unwrap()
        .split("## Functions")
        .next()
        .unwrap();
    source.push_str(fenced(callback, "```c\n").unwrap().0);
    source.push('\n');
    let mut main = String::from("int main(void)\n{\n");
    let mut want: Vec<String> = Vec::new();
    for part in functions.split("\n### `").skip(1) {
        let name = part.split('`').next().unwrap_or("");
        for label in [
            "**In plain words:**",
            "**Call:**",
            "**Inputs:**",
            "**Result:**",
            "**Errors:**",
            "**Example:**",
            "**Method:**",
        ] {
            assert!(part.contains(label), "{name} lacks {label}");
        }
        let Some((code, after)) = fenced(part.split("**Example:**").nth(1).unwrap_or(""), "```c\n")
        else {
            panic!("{name} has no example")
        };
        let Some((expected, _)) = fenced(after, "```text\n") else {
            panic!("{name} has no printed result")
        };
        for piece in [
            "static void ex_",
            name,
            "(void)\n{\n",
            &unindent(code),
            "\n}\n",
        ] {
            source.push_str(piece);
        }
        for piece in ["  puts(\"@@", name, "\");\n  ex_", name, "();\n"] {
            main.push_str(piece);
        }
        want.push(format!("@@{name}"));
        want.extend(unindent(expected).lines().map(str::to_owned));
    }
    assert_eq!(
        want.iter().filter(|l| l.starts_with("@@")).count(),
        21,
        "one example for each function"
    );
    source.push_str(&main);
    source.push_str("  return 0;\n}\n");
    assert_eq!(run_c("functions", &source), want);
}
