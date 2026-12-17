//! Given the C exports of the x38 boundary-layer functions, when each is called with valid and with
//! bad inputs, then the value bits and the failure agree with the Rust core (f64 and f32).
#![cfg(test)]

use core::ptr;
use ricemath_aero_basic::thwaites as t;
use ricemath_aero_basic::{Error, Float};
use ricemath_aero_basic_capi as c;

type Detail = c::RmAerobasicErrorDetail;

const SENTINEL: u8 = 99;
const SWEEP: [f64; 18] = [
    -0.2,
    -0.09,
    -0.05,
    0.0,
    0.05,
    0.1,
    0.11,
    1.0,
    1.1,
    1.3,
    1.6,
    2.5,
    3.0,
    4.0,
    11.9,
    12.0,
    12.5,
    f64::NAN,
];

/// Checks one call: a value has the core bits, a failure has a non-zero code and leaves `out`.
fn same<T: Float + Bits>(code: i32, detail: &Detail, out: T, want: Result<T, Error>, what: &str) {
    match want {
        Ok(v) => assert!(
            code == 0 && out.to_bits_u64() == v.to_bits_u64(),
            "{what}: value"
        ),
        Err(_) => assert!(
            code != 0
                && detail.code == code
                && out.to_bits_u64() == T::from_f64(99.0).to_bits_u64(),
            "{what}: failure"
        ),
    }
}

trait Bits {
    fn to_bits_u64(self) -> u64;
}
impl Bits for f64 {
    fn to_bits_u64(self) -> u64 {
        self.to_bits()
    }
}
impl Bits for f32 {
    fn to_bits_u64(self) -> u64 {
        u64::from(self.to_bits())
    }
}

macro_rules! call {
    ($ty:ty, $o:ident, $d:ident, $export:ident($($a:expr),*), $core:expr, $what:literal) => {{
        $o[0] = <$ty>::from(SENTINEL);
        // SAFETY: out holds one writable value and detail is writable.
        let code = unsafe { c::$export($($a,)* $o.as_mut_ptr(), &raw mut $d) };
        same(code, &$d, $o[0], $core, $what);
    }};
}

macro_rules! agree {
    ($name:ident, $ty:ty, $theta:ident, $lam:ident, $l:ident, $h:ident, $ds:ident, $tr:ident,
     $ws:ident, $h1:ident, $f:ident, $cf:ident) => {
        #[test]
        fn $name() {
            let mut d = Detail::default();
            let mut o = [<$ty>::from(SENTINEL)];
            let g = |v: f64| <$ty as Float>::from_f64(v);
            for v in SWEEP {
                let x = g(v);
                let re = g(1000.0);
                call!($ty, o, d, $l(x), t::thwaites_l_cb(x), "l");
                call!($ty, o, d, $h(x), t::thwaites_h_cb(x), "h");
                call!($ty, o, d, $ds(x), t::kp_delta_star_ratio(x), "ds");
                call!($ty, o, d, $tr(x), t::kp_theta_ratio(x), "tr");
                call!($ty, o, d, $ws(x), t::kp_wall_shear_parameter(x), "ws");
                call!($ty, o, d, $h1(x), t::head_h1_cb(x), "h1");
                call!($ty, o, d, $f(x), t::head_entrainment_f_cb(x), "f");
                call!($ty, o, d, $cf(x, re), t::ludwieg_tillmann_cf(x, re), "cf");
                call!(
                    $ty,
                    o,
                    d,
                    $lam(g(0.001), g(1.5e-5), x),
                    t::thwaites_lambda(g(0.001), g(1.5e-5), x),
                    "lambda"
                );
            }
            let runs = [
                (vec![0.0, 0.5, 1.0, 2.0], vec![1.0, 1.1, 1.2, 1.3]),
                (vec![0.0], vec![1.0]),
                (vec![0.1, 0.5], vec![1.0, 1.0]),
                (vec![0.0, 0.5], vec![1.0, -1.0]),
            ];
            for (xs, us) in runs {
                let x: Vec<$ty> = xs.iter().map(|v| g(*v)).collect();
                let u: Vec<$ty> = us.iter().map(|v| g(*v)).collect();
                let nu = g(1.5e-5);
                let want = t::thwaites_theta(&x, &u, nu);
                call!(
                    $ty,
                    o,
                    d,
                    $theta(x.as_ptr(), u.as_ptr(), x.len(), nu),
                    want,
                    "theta"
                );
            }
            // A null input is a fault and leaves the output alone.
            call!(
                $ty,
                o,
                d,
                $theta(ptr::null(), ptr::null(), 2, g(1.5e-5)),
                Err(Error::InvalidInput {
                    name: "x",
                    reason: "null"
                }),
                "theta null"
            );
        }
    };
}

agree!(
    boundary_layer_f64_agrees_with_rust,
    f64,
    rm_aerobasic_thwaites_theta,
    rm_aerobasic_thwaites_lambda,
    rm_aerobasic_thwaites_l_cb,
    rm_aerobasic_thwaites_h_cb,
    rm_aerobasic_kp_delta_star_ratio,
    rm_aerobasic_kp_theta_ratio,
    rm_aerobasic_kp_wall_shear_parameter,
    rm_aerobasic_head_h1_cb,
    rm_aerobasic_head_entrainment_f_cb,
    rm_aerobasic_ludwieg_tillmann_cf
);
agree!(
    boundary_layer_f32_agrees_with_rust,
    f32,
    rm_aerobasic_thwaites_theta_f32,
    rm_aerobasic_thwaites_lambda_f32,
    rm_aerobasic_thwaites_l_cb_f32,
    rm_aerobasic_thwaites_h_cb_f32,
    rm_aerobasic_kp_delta_star_ratio_f32,
    rm_aerobasic_kp_theta_ratio_f32,
    rm_aerobasic_kp_wall_shear_parameter_f32,
    rm_aerobasic_head_h1_cb_f32,
    rm_aerobasic_head_entrainment_f_cb_f32,
    rm_aerobasic_ludwieg_tillmann_cf_f32
);
