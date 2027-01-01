//! The release workflows run to their end: each program a job calls is installed in that job,
//! each `$LIB_` name is defined, and the tag check of the CPAN workflow accepts the right tags.
//! The files are read at run time. Where `.github/` is absent (the unpacked crate file) the
//! tests print a message and pass.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

fn workflows_dir() -> Option<PathBuf> {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join(".github");
    if !dir.is_dir() {
        println!("no .github folder here; workflow checks skipped");
        return None;
    }
    Some(dir.join("workflows"))
}

/// One job: its name and its text.
fn jobs(text: &str) -> Vec<(String, String)> {
    let mut out: Vec<(String, String)> = Vec::new();
    let mut in_jobs = false;
    for line in text.lines() {
        if line.starts_with("jobs:") {
            in_jobs = true;
            continue;
        }
        if !in_jobs {
            continue;
        }
        if line.starts_with("  ") && !line.starts_with("   ") && line.trim_end().ends_with(':') {
            out.push((line.trim().trim_end_matches(':').to_string(), String::new()));
        } else if let Some(last) = out.last_mut() {
            last.1.push_str(line);
            last.1.push('\n');
        }
    }
    out
}

fn defined_libs(text: &str) -> Vec<String> {
    text.lines()
        .filter_map(|l| {
            let t = l.trim_start();
            t.strip_prefix("LIB_")
                .and_then(|r| r.split(':').next().map(|n| format!("LIB_{n}")))
                .filter(|_| t.contains(':'))
        })
        .collect()
}

fn used_libs(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    let bytes: Vec<char> = text.chars().collect();
    let mut i = 0;
    while i + 4 <= bytes.len() {
        let word_start = i == 0 || !(bytes[i - 1].is_ascii_alphanumeric() || bytes[i - 1] == '_');
        if word_start && bytes[i..i + 4] == ['L', 'I', 'B', '_'] {
            let mut j = i;
            while j < bytes.len()
                && (bytes[j].is_ascii_uppercase() || bytes[j] == '_' || bytes[j].is_ascii_digit())
            {
                j += 1;
            }
            out.push(bytes[i..j].iter().collect());
            i = j;
        } else {
            i += 1;
        }
    }
    out
}

fn files() -> Vec<(String, String)> {
    let Some(dir) = workflows_dir() else {
        return Vec::new();
    };
    let mut out = Vec::new();
    for entry in fs::read_dir(&dir).expect("read the workflows folder") {
        let path = entry.expect("entry").path();
        if path.extension().is_some_and(|e| e == "yml") {
            let text = fs::read_to_string(&path).expect("read a workflow");
            out.push((
                path.file_name().unwrap().to_string_lossy().into_owned(),
                text,
            ));
        }
    }
    out
}

/// Names that a use of a program must find in an earlier part of the same job.
fn missing_in(job: &str) -> Vec<String> {
    let mut missing = Vec::new();
    let find = |needle: &str| job.find(needle);
    let first_call = |word: &str| -> Option<usize> {
        job.lines()
            .scan(0usize, |pos, l| {
                let at = *pos;
                *pos += l.len() + 1;
                Some((at, l))
            })
            .find(|(_, l)| {
                let t = l.trim_start();
                !t.starts_with('#')
                    && !t.starts_with("- name:")
                    && t.split_whitespace().any(|w| w == word)
                    && !t.contains("pip install")
                    && !t.contains("install -y")
            })
            .map(|(at, _)| at)
    };
    if let Some(call) = first_call("cpanm") {
        let ok = find("install -y cpanminus").is_some_and(|p| p < call)
            && find("PERL5LIB=$HOME/perl5/lib/perl5\" >> \"$GITHUB_ENV\"")
                .is_some_and(|p| p < call);
        if !ok {
            missing.push("cpanm (with PERL5LIB in GITHUB_ENV)".to_string());
        }
    }
    if let Some(call) = first_call("pytest") {
        if !find("install").is_some_and(|p| p < call && job[p..call].contains("pytest")) {
            missing.push("pytest".to_string());
        }
    }
    for tool in ["javac", "java", "mvn"] {
        if let Some(call) = first_call(tool) {
            if find("actions/setup-java@").is_none_or(|p| p >= call) {
                missing.push(format!("{tool} (no setup-java step)"));
            }
        }
    }
    missing
}

#[test]
fn every_lib_name_that_is_used_is_defined() {
    for (name, text) in files() {
        let defined = defined_libs(&text);
        for used in used_libs(&text) {
            assert!(
                defined.contains(&used),
                "{name}: {used} is used and not defined"
            );
        }
    }
}

#[test]
fn every_program_a_job_calls_is_installed_in_that_job() {
    for (name, text) in files() {
        for (job, body) in jobs(&text) {
            let missing = missing_in(&body);
            assert!(
                missing.is_empty(),
                "{name} job {job}: not installed: {missing:?}"
            );
        }
    }
}

#[test]
fn the_checker_names_an_undefined_lib_and_a_missing_install() {
    assert_eq!(used_libs("x: ${LIB_A} $LIB_B"), ["LIB_A", "LIB_B"]);
    assert_eq!(defined_libs("  env:\n    LIB_A: 1\n"), ["LIB_A"]);
    assert_eq!(missing_in("    steps:\n      - run: cpanm Foo\n").len(), 1);
    assert_eq!(
        missing_in("    steps:\n      - run: javac X.java\n").len(),
        1
    );
    assert_eq!(
        missing_in("    steps:\n      - uses: actions/setup-java@abc\n      - run: javac X\n")
            .len(),
        0
    );
}

fn tag_check_script() -> Option<String> {
    let dir = workflows_dir()?;
    let text = fs::read_to_string(dir.join("cpan.yml")).expect("read cpan.yml");
    let at = text
        .find("- name: Check tag version")
        .expect("the tag check step");
    let rest = &text[at..];
    let run = rest.find("        run: |\n").expect("its run text") + "        run: |\n".len();
    let mut script = String::new();
    for line in rest[run..].lines() {
        if let Some(l) = line.strip_prefix("          ") {
            script.push_str(l);
            script.push('\n');
        } else if line.trim().is_empty() {
            script.push('\n');
        } else {
            break;
        }
    }
    Some(script)
}

fn run_tag_check(script: &str, tag: &str) -> bool {
    let root = std::env::temp_dir().join(format!("wf-tag-{}-{}", std::process::id(), tag));
    let _ = fs::remove_dir_all(&root);
    fs::create_dir_all(root.join("work/dist")).expect("make folders");
    fs::create_dir_all(root.join("bin")).expect("make bin");
    fs::write(
        root.join("work/dist/Math-RiceMath-AeroBasic-v0.2.0.tar.gz"),
        "",
    )
    .expect("tarball");
    fs::write(root.join("bin/curl"), "#!/bin/sh\necho 200\n").expect("curl stub");
    let _ = Command::new("chmod")
        .arg("+x")
        .arg(root.join("bin/curl"))
        .status();
    let path = format!(
        "{}:{}",
        root.join("bin").display(),
        std::env::var("PATH").unwrap_or_default()
    );
    let status = Command::new("bash")
        .arg("-c")
        .arg(script)
        .current_dir(root.join("work"))
        .env("PATH", path)
        .env("GITHUB_REF_NAME", tag)
        .status()
        .expect("run bash");
    let _ = fs::remove_dir_all(&root);
    status.success()
}

#[test]
fn the_tag_check_takes_the_v_from_both_sides() {
    let Some(script) = tag_check_script() else {
        return;
    };
    if Command::new("bash").arg("-c").arg("true").status().is_err() {
        assert_ne!(
            std::env::var("RICEMATH_REPO_TESTS").as_deref(),
            Ok("1"),
            "MISSING TOOL: bash"
        );
        println!("no bash; skipped");
        return;
    }
    assert!(run_tag_check(&script, "v0.2.0"));
    assert!(run_tag_check(&script, "perl-v0.2.0"));
    assert!(!run_tag_check(&script, "v0.2.1"));
}
