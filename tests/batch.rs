//! Batch lanes preserve scalar bits and errors; length errors leave outputs unchanged.
mod common;

use common::Case;
use ricemath_aero_basic::{
    BatchError, Error, Float, TrailingEdge, batch_kernel, elliptic_wing, elliptic_wing_batch,
    naca4_camber, naca4_camber_batch, naca4_thickness, naca4_thickness_batch,
};

fn same<T: Float, const N: usize>(got: Result<[T; N], Error>, want: Result<[T; N], Error>) {
    // Exact widening preserves every finite f32 value and signed zero.
    let bits = |v: [T; N]| v.map(|x| x.to_f64().to_bits());
    assert_eq!(got.map(bits), want.map(bits));
}

fn thickness<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let edge = c.trailing_edge().unwrap();
    let want = naca4_thickness(c.arg::<T>(0), c.arg(1), edge);
    let mut result = Err(Error::Singular);
    for n in [0, 1, 63, 64, 65, 200] {
        let mut out = vec![Err(Error::Singular); n];
        naca4_thickness_batch(&vec![c.arg(0); n], &vec![c.arg(1); n], edge, &mut out).unwrap();
        for got in out {
            same(got.map(|v| [v]), want.map(|v| [v]));
            result = got;
        }
    }
    Ok(vec![result?])
}

macro_rules! replay_three {
    ($name:ident, $scalar:ident, $batch:ident) => {
        fn $name<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
            let want = $scalar(c.arg::<T>(0), c.arg(1), c.arg(2));
            let mut result = Err(Error::Singular);
            for n in [0, 1, 63, 64, 65, 200] {
                let args = [vec![c.arg(0); n], vec![c.arg(1); n], vec![c.arg(2); n]];
                let mut out = vec![Err(Error::Singular); n];
                $batch(&args[0], &args[1], &args[2], &mut out).unwrap();
                for got in out {
                    same(got, want);
                    result = got;
                }
            }
            Ok(result?.to_vec())
        }
    };
}
replay_three!(camber, naca4_camber, naca4_camber_batch);
replay_three!(wing, elliptic_wing, elliptic_wing_batch);

fn replay_all() {
    common::replay("naca4_thickness", thickness::<f64>);
    common::replay("naca4_thickness", thickness::<f32>);
    common::replay("naca4_camber", camber::<f64>);
    common::replay("naca4_camber", camber::<f32>);
    common::replay("elliptic_wing", wing::<f64>);
    common::replay("elliptic_wing", wing::<f32>);
}

/// Given fixture rows and boundary lengths, when batched, then scalar bits and errors match.
#[test]
fn fixture_lanes() {
    replay_all();
    #[cfg(not(all(feature = "simd", any(target_arch = "x86_64", target_arch = "aarch64"))))]
    assert_eq!(batch_kernel(), "scalar");
    #[cfg(all(feature = "simd", target_arch = "aarch64"))]
    {
        assert_eq!(batch_kernel(), "neon");
        isolated::<f64>();
        isolated::<f32>();
    }
}

/// Given the feature, when the kernel is forced scalar and then released, then both pass.
#[cfg(all(feature = "simd", target_arch = "x86_64"))]
#[test]
fn both_kernels_have_scalar_bits() {
    use ricemath_aero_basic::batch::force_scalar_kernel;
    force_scalar_kernel(false);
    let want = if is_x86_feature_detected!("avx2") {
        "avx2"
    } else {
        "scalar"
    };
    assert_eq!(batch_kernel(), want);
    replay_all();
    isolated::<f64>();
    isolated::<f32>();
    force_scalar_kernel(true);
    assert_eq!(batch_kernel(), "scalar");
    replay_all();
    force_scalar_kernel(false);
}

fn isolated<T: Float>() {
    let (t, m, p) = (T::from_f64(0.12), T::from_f64(0.02), T::from_f64(0.4));
    let edge = TrailingEdge::Closed;
    for bad in [f64::NAN, f64::INFINITY, -1.0] {
        for at in [0, 63, 64, 199] {
            let mut x: Vec<T> = (1..=200)
                .map(|i| T::from_u32(i) / T::from_f64(200.0))
                .collect();
            x[at] = T::from_f64(bad);
            let mut yt = vec![Err(Error::Singular); 200];
            let mut yc = vec![Err(Error::Singular); 200];
            let mut cl = vec![Err(Error::Singular); 200];
            naca4_thickness_batch(&[t; 200], &x, edge, &mut yt).unwrap();
            naca4_camber_batch(&[m; 200], &[p; 200], &x, &mut yc).unwrap();
            elliptic_wing_batch(&x, &[T::TWO; 200], &[T::ONE; 200], &mut cl).unwrap();
            for (i, value) in x.into_iter().enumerate() {
                same(
                    yt[i].map(|v| [v]),
                    naca4_thickness(t, value, edge).map(|v| [v]),
                );
                same(yc[i], naca4_camber(m, p, value));
                same(cl[i], elliptic_wing(value, T::TWO, T::ONE));
            }
        }
    }
}

/// Given one invalid lane, when batched, then each other lane keeps its scalar result.
#[test]
fn one_bad_lane() {
    isolated::<f64>();
    isolated::<f32>();
}

fn length_error<R: core::fmt::Debug + PartialEq>(
    got: Result<(), BatchError>,
    out: &[Result<R, Error>],
    name: &'static str,
    actual: usize,
) {
    let err = got.unwrap_err();
    assert_eq!((err.name, err.expected, err.actual), (name, 2, actual));
    assert!(out.iter().all(|lane| *lane == Err(Error::Singular)));
}

/// Given each wrong input length, when batched, then the typed error precedes all writes.
#[test]
fn wrong_lengths_write_nothing() {
    for n in [0, 1, 3] {
        let short = vec![0.2_f64; n];
        let two = [0.2; 2];
        for (t, x, field) in [(&short[..], &two[..], "t"), (&two[..], &short[..], "x")] {
            let mut out = [Err(Error::Singular); 2];
            let got = naca4_thickness_batch(t, x, TrailingEdge::Open, &mut out);
            length_error(got, &out, field, n);
        }
        for i in 0..3 {
            let mut args = [&two[..]; 3];
            args[i] = &short;
            let mut out = [Err(Error::Singular); 2];
            let got = naca4_camber_batch(args[0], args[1], args[2], &mut out);
            length_error(got, &out, ["m", "p", "x"][i], n);
            let got = elliptic_wing_batch(args[0], args[1], args[2], &mut out);
            length_error(got, &out, ["aspect_ratio", "a0", "alpha"][i], n);
        }
    }
}
