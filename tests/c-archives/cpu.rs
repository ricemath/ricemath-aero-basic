// Copyright (c) 2026 Kevin J. Rice
//! Says whether this processor has an x86-64 level: `cpu x86-64-v3` or `cpu x86-64-v4`.
//! Exit code 0: the level is present. Exit code 1: it is not. Exit code 2: bad call.

#[cfg(target_arch = "x86_64")]
fn v3() -> bool {
    is_x86_feature_detected!("avx")
        && is_x86_feature_detected!("avx2")
        && is_x86_feature_detected!("bmi1")
        && is_x86_feature_detected!("bmi2")
        && is_x86_feature_detected!("f16c")
        && is_x86_feature_detected!("fma")
        && is_x86_feature_detected!("lzcnt")
        && is_x86_feature_detected!("movbe")
}

#[cfg(target_arch = "x86_64")]
fn v4() -> bool {
    v3() && is_x86_feature_detected!("avx512f")
        && is_x86_feature_detected!("avx512bw")
        && is_x86_feature_detected!("avx512cd")
        && is_x86_feature_detected!("avx512dq")
        && is_x86_feature_detected!("avx512vl")
}

#[cfg(not(target_arch = "x86_64"))]
fn v3() -> bool {
    false
}

#[cfg(not(target_arch = "x86_64"))]
fn v4() -> bool {
    false
}

fn main() {
    let level = std::env::args().nth(1).unwrap_or_default();
    let present = match level.as_str() {
        "x86-64-v3" => v3(),
        "x86-64-v4" => v4(),
        _ => {
            eprintln!("usage: cpu x86-64-v3|x86-64-v4");
            std::process::exit(2);
        }
    };
    println!("{level}: {}", if present { "present" } else { "absent" });
    std::process::exit(if present { 0 } else { 1 });
}
