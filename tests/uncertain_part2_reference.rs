//! Replays tests/data/uncertain_reference.tsv (made by tools/oracle/uncertain_reference.py with
//! mpmath at 80 digits): each gradient entry and standard deviation agrees with the reference
//! at a relative tolerance of 1e-9.

use ricemath_aero_basic::naca6::{naca6_mean_line_g_h_propagate, naca6_mean_line_propagate};
use ricemath_aero_basic::thin_airfoil::{thin_naca4_fourier_propagate, thin_naca4_propagate};
use ricemath_aero_basic::thwaites::{
    head_entrainment_f_cb_propagate, head_h1_cb_propagate, kp_delta_star_ratio_propagate,
    kp_theta_ratio_propagate, kp_wall_shear_parameter_propagate, ludwieg_tillmann_cf_propagate,
    thwaites_h_cb_propagate, thwaites_l_cb_propagate, thwaites_lambda_propagate,
};

fn list(s: &str) -> Vec<f64> {
    s.split(',').map(|v| v.parse().unwrap()).collect()
}

fn agree(got: f64, want: f64, what: &str) {
    let tol = 1e-9 * want.abs().max(1e-12);
    assert!((got - want).abs() <= tol, "{what}: {got} vs {want}");
}

#[test]
fn the_derivatives_and_std_devs_agree_with_the_mpmath_reference() {
    let text = include_str!("data/uncertain_reference.tsv");
    let mut rows = 0;
    for line in text.lines() {
        let c: Vec<&str> = line.split('\t').collect();
        let (name, out) = (c[0], c[1].parse::<usize>().unwrap());
        let (v, s) = (list(c[2]), list(c[3]));
        let (want_g, want_sd) = (list(c[4]), c[5].parse::<f64>().unwrap());
        let (g, sd): (Vec<f64>, f64) = match name {
            "thwaites_l_cb" => one(thwaites_l_cb_propagate(&[v[0]], &[s[0]], None)),
            "thwaites_h_cb" => one(thwaites_h_cb_propagate(&[v[0]], &[s[0]], None)),
            "kp_delta_star_ratio" => one(kp_delta_star_ratio_propagate(&[v[0]], &[s[0]], None)),
            "kp_theta_ratio" => one(kp_theta_ratio_propagate(&[v[0]], &[s[0]], None)),
            "kp_wall_shear_parameter" => {
                one(kp_wall_shear_parameter_propagate(&[v[0]], &[s[0]], None))
            }
            "head_h1_cb" => one(head_h1_cb_propagate(&[v[0]], &[s[0]], None)),
            "head_entrainment_f_cb" => {
                one(head_entrainment_f_cb_propagate(&[v[0]], &[s[0]], None))
            }
            "ludwieg_tillmann_cf" => one(ludwieg_tillmann_cf_propagate(
                &[v[0], v[1]],
                &[s[0], s[1]],
                None,
            )),
            "thwaites_lambda" => one(thwaites_lambda_propagate(
                &[v[0], v[1], v[2]],
                &[s[0], s[1], s[2]],
                None,
            )),
            "naca6_mean_line_g_h" => {
                let r = naca6_mean_line_g_h_propagate(&[v[0]], &[s[0]], None).unwrap();
                one(Ok(r.into_iter().nth(out).unwrap()))
            }
            "naca6_mean_line" => {
                let r = naca6_mean_line_propagate(
                    &[v[0], v[1], v[2]],
                    &[s[0], s[1], s[2]],
                    None,
                )
                .unwrap();
                one(Ok(r.into_iter().nth(out).unwrap()))
            }
            "thin_naca4" => {
                let r = thin_naca4_propagate(&[v[0], v[1], v[2]], &[s[0], s[1], s[2]], None)
                    .unwrap();
                one(Ok(r.into_iter().nth(out).unwrap()))
            }
            n if n.starts_with("thin_naca4_fourier:") => {
                let order = n.rsplit(':').next().unwrap().parse().unwrap();
                one(thin_naca4_fourier_propagate(&[v[0], v[1]], &[s[0], s[1]], None, order))
            }
            other => panic!("unknown function {other}"),
        };
        for (k, (a, b)) in g.iter().zip(&want_g).enumerate() {
            agree(*a, *b, &format!("{name} output {out} gradient {k}"));
        }
        agree(sd, want_sd, &format!("{name} output {out} std_dev"));
        rows += 1;
    }
    assert!(rows >= 40);
}

fn one<const N: usize>(
    r: Result<
        ricemath_aero_basic::uncertain::Propagated<f64, N>,
        ricemath_aero_basic::uncertain::UncertainError,
    >,
) -> (Vec<f64>, f64) {
    let p = r.unwrap();
    (p.gradient.to_vec(), p.output.std_dev)
}
