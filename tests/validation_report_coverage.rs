//! Each function with a section in `docs/pages/functions.md` is in `docs/validation-report.json`
//! or in `NOT_IN_REPORT` with a reason, and no name is in both.

use std::collections::BTreeSet;
use std::{fs, path::Path};

/// Documented functions that have no reference rows, each with the reason. A page must not say
/// that one of them is checked against reference values.
const NOT_IN_REPORT: &[(&str, &str)] = &[
    (
        "cas_from_mach_at_altitude",
        "composition of cas_from_mach and standard_atmosphere; no rows of its own",
    ),
    (
        "cas_from_tas_at_altitude",
        "composition of cas_from_tas and standard_atmosphere; no rows of its own",
    ),
    (
        "dynamic_pressure_at_altitude",
        "composition of dynamic_pressure and standard_atmosphere; no rows of its own",
    ),
    (
        "dynamic_pressure_gamma",
        "checked by one value of the task text only; no reference rows",
    ),
    (
        "eas_from_cas_at_altitude",
        "composition of eas_from_cas and standard_atmosphere; no rows of its own",
    ),
    (
        "feet_to_m",
        "exact unit factor, checked by a property; no reference rows",
    ),
    (
        "impact_pressure_at_altitude",
        "composition of impact_pressure and standard_atmosphere; no rows of its own",
    ),
    (
        "impact_pressure_gamma",
        "checked by round trip and equality with impact_pressure at gamma 1.4; no reference rows",
    ),
    (
        "knots_to_ms",
        "exact unit factor, checked by a property; no reference rows",
    ),
    (
        "mach_from_cas_at_altitude",
        "composition of mach_from_cas and standard_atmosphere; no rows of its own",
    ),
    (
        "mach_from_impact_pressure_gamma",
        "checked by round trip; no reference rows",
    ),
    (
        "static_temperature",
        "checked by the inverse of total_temperature; no reference rows",
    ),
    (
        "tas_from_cas_at_altitude",
        "composition of tas_from_cas and standard_atmosphere; no rows of its own",
    ),
    (
        "naca6_thickness",
        "checked by the printed coordinates in tests/fixtures/naca6_printed.csv; not in the validation report; no reference rows",
    ),
    (
        "naca6_thickness_max",
        "checked by the printed coordinates in tests/fixtures/naca6_printed.csv; not in the validation report; no reference rows",
    ),
    (
        "naca6_leading_edge_radius",
        "checked by the printed coordinates in tests/fixtures/naca6_printed.csv; not in the validation report; no reference rows",
    ),
    (
        "naca6_surface",
        "checked by the printed coordinates in tests/fixtures/naca6_printed.csv; not in the validation report; no reference rows",
    ),
    (
        "tas_from_eas",
        "checked by the inverse of eas_from_tas; no reference rows",
    ),
    (
        "tas_from_mach_at_altitude",
        "composition of tas_from_mach and standard_atmosphere; no rows of its own",
    ),
    (
        "kinematic_viscosity",
        "mu / density, checked by an exact value; no reference rows",
    ),
    (
        "reynolds_number",
        "product and quotient, checked by an exact value; no reference rows",
    ),
    (
        "kp_delta_star_ratio",
        "checked by the exact ratios at lambda 0 only; no reference rows",
    ),
    (
        "kp_theta_ratio",
        "checked by the exact ratios at lambda 0 only; no reference rows",
    ),
    (
        "kp_wall_shear_parameter",
        "checked by the exact value at lambda 0 only; no reference rows",
    ),
    (
        "thwaites_lambda",
        "checked by properties; no reference rows",
    ),
    ("thwaites_theta", "checked by properties; no reference rows"),
    (
        "mach_from_impact_pressure_u",
        "uncertain form; checked against finite differences of the plain function; no reference rows",
    ),
    (
        "cas_from_mach_u",
        "uncertain form; checked against finite differences of the plain function; no reference rows",
    ),
    (
        "tas_from_cas_u",
        "uncertain form; checked against finite differences of the plain function; no reference rows",
    ),
    (
        "total_temperature_u",
        "uncertain form; checked against finite differences of the plain function; no reference rows",
    ),
    (
        "naca4_thickness_batch",
        "batch form; equal to the scalar function; no reference rows of its own",
    ),
    (
        "naca4_camber_batch",
        "batch form; equal to the scalar function; no reference rows of its own",
    ),
    (
        "elliptic_wing_batch",
        "batch form; equal to the scalar function; no reference rows of its own",
    ),
    (
        "batch_kernel",
        "helper of the batch forms; no reference rows",
    ),
];

/// The names of the `###` sections of the functions page.
fn documented() -> Result<BTreeSet<String>, std::io::Error> {
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/pages/functions.md");
    Ok(fs::read_to_string(path)?
        .lines()
        .filter_map(|l| l.strip_prefix("### "))
        .map(|n| n.trim().to_owned())
        .filter(|n| !n.is_empty() && n.chars().all(|c| c.is_ascii_alphanumeric() || c == '_'))
        .collect())
}

/// The functions of the validation report.
fn in_report() -> Result<BTreeSet<String>, std::io::Error> {
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/validation-report.json");
    Ok(fs::read_to_string(path)?
        .lines()
        .filter_map(|l| l.strip_prefix("{\"function\":\""))
        .filter_map(|l| l.split('"').next())
        .map(str::to_owned)
        .collect())
}

/// The documented functions that are neither in the report nor in the list (with a reason).
fn missing(
    docs: &BTreeSet<String>,
    report: &BTreeSet<String>,
    list: &[(&str, &str)],
) -> Vec<String> {
    docs.iter()
        .filter(|n| {
            !report.contains(*n)
                && !list
                    .iter()
                    .any(|(l, why)| l == &n.as_str() && !why.is_empty())
        })
        .cloned()
        .collect()
}

/// The names of the list that are in the report too.
fn in_both(report: &BTreeSet<String>, list: &[(&str, &str)]) -> Vec<String> {
    list.iter()
        .filter(|(n, _)| report.contains(*n))
        .map(|(n, _)| (*n).to_owned())
        .collect()
}

/// Given the functions page, when a function is neither in the report nor in the list, then it fails.
#[test]
fn every_documented_function_is_in_the_report_or_in_the_list() -> Result<(), std::io::Error> {
    let (docs, report) = (documented()?, in_report()?);
    assert!(docs.len() > 60, "the page has {} sections", docs.len());
    let lost = missing(&docs, &report, NOT_IN_REPORT);
    assert!(
        lost.is_empty(),
        "not in the report and not in NOT_IN_REPORT: {lost:?}"
    );
    Ok(())
}

/// Given the list, when a name is in the report too, then it fails.
#[test]
fn no_name_is_in_the_report_and_in_the_list() -> Result<(), std::io::Error> {
    let both = in_both(&in_report()?, NOT_IN_REPORT);
    assert!(
        both.is_empty(),
        "in the report and in NOT_IN_REPORT: {both:?}"
    );
    Ok(())
}

/// Given a function with no entry and no reason, when checked, then it is found; and a name in both is found.
#[test]
fn the_checks_find_a_missing_function_and_a_double_name() {
    let docs: BTreeSet<String> = ["a", "b", "c"].iter().map(|s| (*s).to_owned()).collect();
    let report: BTreeSet<String> = ["a", "c"].iter().map(|s| (*s).to_owned()).collect();
    assert_eq!(missing(&docs, &report, &[]), ["b"]);
    assert_eq!(missing(&docs, &report, &[("b", "")]), ["b"]);
    assert_eq!(missing(&docs, &report, &[("b", "reason")]).len(), 0);
    assert_eq!(in_both(&report, &[("a", "reason"), ("b", "reason")]), ["a"]);
}
