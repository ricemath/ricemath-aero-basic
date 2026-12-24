//! Tests of the module `atmosphere` against the independent mpmath values of
//! `tests/fixtures/atmosphere.tsv` (made by `tools/oracle/gen_atmosphere.py`), the check values of
//! the 1976 standard, the continuity at the layer bases, the inverses and the input errors.

use ricemath_aero_basic::atmosphere::{
    density_altitude, geometric_altitude, geopotential_altitude, prandtl_glauert,
    pressure_altitude, standard_atmosphere,
};
use ricemath_aero_basic::{Error, Float};

struct Row {
    function: String,
    case: String,
    args: Vec<f64>,
    value: f64,
}

fn rows() -> Vec<Row> {
    let text = include_str!("fixtures/atmosphere.tsv");
    text.lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function"))
        .map(|l| {
            let f: Vec<&str> = l.split('\t').collect();
            Row {
                function: f[0].to_owned(),
                case: f[1].to_owned(),
                args: f[2].split(',').map(|a| a.parse().unwrap()).collect(),
                value: f[3].parse().unwrap(),
            }
        })
        .collect()
}

fn close(got: f64, want: f64, rel: f64) -> bool {
    (got - want).abs() <= rel * want.abs().max(1e-300)
}

#[test]
fn fixture_rows_agree_in_f64() {
    let all = rows();
    assert!(all.len() > 100);
    for r in &all {
        let a = &r.args;
        match r.function.as_str() {
            "standard_atmosphere" => {
                let k = ["T", "P", "rho", "a"]
                    .iter()
                    .position(|n| *n == r.case)
                    .unwrap();
                let got = standard_atmosphere(a[0]).unwrap()[k];
                assert!(
                    close(got, r.value, 1e-12),
                    "{} {} {got} {}",
                    r.case,
                    a[0],
                    r.value
                );
            }
            "geopotential_altitude" => {
                let got = geopotential_altitude(a[0], a[1]).unwrap();
                assert!(close(got, r.value, 1e-14) || (got - r.value).abs() < 1e-9);
            }
            "geometric_altitude" => {
                let got = geometric_altitude(a[0], a[1]).unwrap();
                assert!(close(got, r.value, 1e-14) || (got - r.value).abs() < 1e-9);
            }
            "pressure_altitude" => {
                let got = pressure_altitude(a[0]).unwrap();
                assert!((got - r.value).abs() < 1e-7, "p {} {got} {}", a[0], r.value);
            }
            "density_altitude" => {
                let got = density_altitude(a[0]).unwrap();
                assert!(
                    (got - r.value).abs() < 1e-7,
                    "rho {} {got} {}",
                    a[0],
                    r.value
                );
            }
            "prandtl_glauert" => {
                assert!(close(prandtl_glauert(a[0], a[1]).unwrap(), r.value, 1e-14));
            }
            other => panic!("unknown function {other}"),
        }
    }
}

#[test]
fn fixture_rows_agree_in_f32() {
    for r in rows()
        .iter()
        .filter(|r| r.function == "standard_atmosphere")
    {
        let k = ["T", "P", "rho", "a"]
            .iter()
            .position(|n| *n == r.case)
            .unwrap();
        let got = f64::from(standard_atmosphere(<f32 as Float>::from_f64(r.args[0])).unwrap()[k]);
        assert!(close(got, r.value, 1e-5), "{} {}", r.case, r.args[0]);
    }
}

#[test]
fn base_pressures_of_the_standard() {
    let checks: [(f64, f64, f64); 7] = [
        (11_000.0, 22632.06, 0.005),
        (20_000.0, 5474.889, 5e-4),
        (32_000.0, 868.0187, 5e-5),
        (47_000.0, 110.9063, 5e-5),
        (51_000.0, 66.9389, 5e-5),
        (71_000.0, 3.9564, 5e-5),
        (84_852.0, 0.3734, 5e-5),
    ];
    for (h, p, tol) in checks {
        let got = standard_atmosphere(h).unwrap()[1];
        assert!((got - p).abs() <= tol, "{h}: {got} vs {p}");
    }
}

#[test]
fn p_and_t_are_continuous_at_each_base() {
    for h in [
        11_000.0_f64,
        20_000.0,
        32_000.0,
        47_000.0,
        51_000.0,
        71_000.0,
    ] {
        let below = standard_atmosphere(h - 1e-6).unwrap();
        let at = standard_atmosphere(h).unwrap();
        assert!(
            close(below[0], at[0], 1e-9) && close(below[1], at[1], 1e-9),
            "{h}"
        );
    }
}

#[test]
fn inverses_give_back_the_altitude_in_each_layer() {
    for h in [
        -4000.0_f64,
        3000.0,
        11_000.0,
        15_000.0,
        25_000.0,
        40_000.0,
        49_000.0,
        60_000.0,
        80_000.0,
    ] {
        let [_, p, rho, _] = standard_atmosphere(h).unwrap();
        assert!((pressure_altitude(p).unwrap() - h).abs() < 1e-6, "p {h}");
        assert!((density_altitude(rho).unwrap() - h).abs() < 1e-5, "rho {h}");
    }
    let z = geometric_altitude(
        geopotential_altitude(12_345.0_f64, 6_356_766.0).unwrap(),
        6_356_766.0,
    );
    assert!((z.unwrap() - 12_345.0).abs() < 1e-8);
}

#[test]
fn one_invalid_input_per_limited_argument() {
    let bad = |e: Result<_, Error>, n: &str| match e {
        Err(Error::InvalidInput { name, .. }) => assert_eq!(name, n),
        other => panic!("expected an error for {n}: {other:?}"),
    };
    bad(standard_atmosphere(-5000.1_f64).map(|_| ()), "h");
    bad(standard_atmosphere(84_852.1_f64).map(|_| ()), "h");
    bad(standard_atmosphere(f64::NAN).map(|_| ()), "h");
    bad(
        geopotential_altitude(-7e6_f64, 6_356_766.0).map(|_| ()),
        "z",
    );
    bad(geopotential_altitude(1.0_f64, 0.0).map(|_| ()), "r0");
    bad(geometric_altitude(7e6_f64, 6_356_766.0).map(|_| ()), "h");
    bad(geometric_altitude(1.0_f64, -1.0).map(|_| ()), "r0");
    bad(pressure_altitude(1e6_f64).map(|_| ()), "p");
    bad(pressure_altitude(0.1_f64).map(|_| ()), "p");
    bad(pressure_altitude(f64::INFINITY).map(|_| ()), "p");
    bad(density_altitude(5.0_f64).map(|_| ()), "rho");
    bad(density_altitude(1e-9_f64).map(|_| ()), "rho");
    bad(prandtl_glauert(1.0_f64, 1.0).map(|_| ()), "mach");
    bad(prandtl_glauert(1.0_f64, -0.1).map(|_| ()), "mach");
    bad(prandtl_glauert(1.0_f64, 1.5).map(|_| ()), "mach");
    bad(prandtl_glauert(f64::NAN, 0.5).map(|_| ()), "value");
}
