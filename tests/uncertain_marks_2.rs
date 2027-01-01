//! Number-form reasons for the functions assigned to uncertainty task 2.
#![cfg(test)]

use std::fs;
use std::path::Path;

#[test]
fn assigned_functions_have_no_open_uncertainty_reason() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let lists = root.join("docs/number-forms");
    if !lists.is_dir() {
        eprintln!("SKIP: number-form lists are absent in the unpacked package");
        return;
    }
    for (module, name) in [("nodes", "naca4_nodes")] {
        let text = fs::read_to_string(lists.join(format!("{module}.tsv"))).unwrap();
        let mut lines = text.lines();
        let columns: Vec<_> = lines.next().unwrap().split('\t').collect();
        let reason = columns.iter().position(|column| *column == "reason").unwrap();
        let row = lines
            .map(|line| line.split('\t').collect::<Vec<_>>())
            .find(|cells| cells.first() == Some(&name))
            .unwrap_or_else(|| panic!("{module}::{name}: missing number-form row"));
        let reason = row.get(reason).unwrap();
        assert!(
            !reason.contains("to do"),
            "{module}::{name}: open reason: {reason}"
        );
        assert!(
            reason.contains("uncertain: matrix or state") && reason.contains("correlations"),
            "{module}::{name}: missing correlated-output reason: {reason}"
        );
    }
}
