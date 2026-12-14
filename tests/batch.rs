//! Batch lanes preserve scalar bits and errors; length errors leave outputs unchanged.
mod common;

use common::Case;
use ricemath_aero_basic::{
    BatchError, Error, Float, TrailingEdge, batch_kernel, elliptic_wing, elliptic_wing_batch,
    naca4_camber, naca4_camber_batch, naca4_thickness, naca4_thickness_batch,
};

fn same<T: Float, const N: usize>(got: Result<[T; N], Error>, want: Result<[T; N], Error>) {
    match (got, want) {
        (Ok(g), Ok(w)) => {
            for (a, b) in g.into_iter().zip(w) {
                if T::MANTISSA_DIGITS == 24 {
                    let a32: f32 = Float::from_f64(a.to_f64());
                    let b32: f32 = Float::from_f64(b.to_f64());
                    assert_eq!(a32.to_bits(), b32.to_bits());
                } else {
                    assert_eq!(a.to_f64().to_bits(), b.to_f64().to_bits());
                }
            }
        }
        (g, w) => assert_eq!(g, w),
    }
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

fn camber<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let want = naca4_camber(c.arg::<T>(0), c.arg(1), c.arg(2));
    let mut result = Err(Error::Singular);
    for n in [0, 1, 63, 64, 65, 200] {
        let mut out = vec![Err(Error::Singular); n];
        naca4_camber_batch(
            &vec![c.arg(0); n],
            &vec![c.arg(1); n],
            &vec![c.arg(2); n],
            &mut out,
        )
        .unwrap();
        for got in out {
            same(got, want);
            result = got;
        }
    }
    Ok(result?.to_vec())
}

fn wing<T: Float>(c: &Case) -> Result<Vec<T>, Error> {
    let want = elliptic_wing(c.arg::<T>(0), c.arg(1), c.arg(2));
    let mut result = Err(Error::Singular);
    for n in [0, 1, 63, 64, 65, 200] {
        let mut out = vec![Err(Error::Singular); n];
        elliptic_wing_batch(
            &vec![c.arg(0); n],
            &vec![c.arg(1); n],
            &vec![c.arg(2); n],
            &mut out,
        )
        .unwrap();
        for got in out {
            same(got, want);
            result = got;
        }
    }
    Ok(result?.to_vec())
}

/// Given fixture rows and boundary lengths, when batched, then scalar bits and errors match.
#[test]
fn fixture_lanes() {
    common::replay("naca4_thickness", thickness::<f64>);
    common::replay("naca4_thickness", thickness::<f32>);
    common::replay("naca4_camber", camber::<f64>);
    common::replay("naca4_camber", camber::<f32>);
    common::replay("elliptic_wing", wing::<f64>);
    common::replay("elliptic_wing", wing::<f32>);
    assert_eq!(batch_kernel(), "scalar");
}

fn isolated<T: Float>() {
    for bad in [f64::NAN, f64::INFINITY, -1.0] {
        for at in [0, 63, 64, 199] {
            let mut x: Vec<T> = (1..=200)
                .map(|i| T::from_u32(i) / T::from_f64(200.0))
                .collect();
            x[at] = T::from_f64(bad);
            let mut yt = vec![Err(Error::Singular); 200];
            let mut yc = vec![Err(Error::Singular); 200];
            let mut cl = vec![Err(Error::Singular); 200];
            naca4_thickness_batch(&[T::from_f64(0.12); 200], &x, TrailingEdge::Closed, &mut yt)
                .unwrap();
            naca4_camber_batch(
                &[T::from_f64(0.02); 200],
                &[T::from_f64(0.4); 200],
                &x,
                &mut yc,
            )
            .unwrap();
            elliptic_wing_batch(&x, &[T::TWO; 200], &[T::ONE; 200], &mut cl).unwrap();
            for (i, value) in x.into_iter().enumerate() {
                same(
                    yt[i].map(|v| [v]),
                    naca4_thickness(T::from_f64(0.12), value, TrailingEdge::Closed).map(|v| [v]),
                );
                same(
                    yc[i],
                    naca4_camber(T::from_f64(0.02), T::from_f64(0.4), value),
                );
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

/// Given each wrong input length, when batched, then the typed error precedes all writes.
#[test]
fn wrong_lengths_write_nothing() {
    for n in [0, 1, 3] {
        let short = vec![0.2_f64; n];
        let two = [0.2; 2];
        for (t, x, field) in [(&short[..], &two[..], "t"), (&two[..], &short[..], "x")] {
            let mut out = [Err(Error::Singular); 2];
            assert_eq!(
                naca4_thickness_batch(t, x, TrailingEdge::Open, &mut out),
                Err(BatchError {
                    name: field,
                    expected: 2,
                    actual: n
                })
            );
            assert_eq!(out, [Err(Error::Singular); 2]);
        }
        for i in 0..3 {
            let mut args = [&two[..]; 3];
            args[i] = &short;
            let mut out = [Err(Error::Singular); 2];
            assert_eq!(
                naca4_camber_batch(args[0], args[1], args[2], &mut out),
                Err(BatchError {
                    name: ["m", "p", "x"][i],
                    expected: 2,
                    actual: n
                })
            );
            assert_eq!(out, [Err(Error::Singular); 2]);
            assert_eq!(
                elliptic_wing_batch(args[0], args[1], args[2], &mut out),
                Err(BatchError {
                    name: ["aspect_ratio", "a0", "alpha"][i],
                    expected: 2,
                    actual: n
                })
            );
            assert_eq!(out, [Err(Error::Singular); 2]);
        }
    }
}
