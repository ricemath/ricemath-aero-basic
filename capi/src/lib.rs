//! Stateless C boundary for basic aerodynamics.
#![cfg_attr(not(feature = "std"), no_std)]

#[cfg(test)]
mod tests {
    use super::*;
    use core::{ffi::CStr, mem::{offset_of, size_of}, ptr};

    macro_rules! boundary_test {
        ($test:ident, $float:ty, $export:ident) => {
            #[test]
            fn $test() {
                let row = include_str!("../../tests/fixtures/cases.tsv").lines()
                    .find(|s| s.starts_with("solve_dense\t-\ta1\t")).unwrap();
                let mut a = [0.0 as $float; 6];
                for (v, s) in a.iter_mut().zip(row.split('\t').nth(3).unwrap().split(',')) {
                    *v = s.parse::<$float>().unwrap();
                }
                let mut expected = a;
                ricemath_aero_basic::solve_dense(&mut expected, 2).unwrap();
                let mut out = [99.0 as $float; 2];
                let mut detail = RmAerobasicErrorDetail::default();
                // SAFETY: all buffers are valid, aligned, sized and disjoint.
                assert_eq!(unsafe { $export(a.as_mut_ptr(), a.len(), 2, out.as_mut_ptr(), &raw mut detail) }, 0);
                for (v, row) in out.iter().zip(expected.chunks_exact(3)) {
                    assert_eq!(v.to_bits(), row[2].to_bits());
                }
                assert_eq!(detail, RmAerobasicErrorDetail::default());
                let saved = out;
                // SAFETY: buffers remain valid; invalid n does not access output.
                let code = unsafe { $export(a.as_mut_ptr(), a.len(), 0, out.as_mut_ptr(), &raw mut detail) };
                assert_eq!(code, 1 + 256 * 3);
                assert_eq!(detail.code, code);
                // SAFETY: detail texts have a terminating zero.
                assert_eq!(unsafe { CStr::from_ptr(detail.field.as_ptr()) }.to_bytes(), b"n");
                // SAFETY: detail texts have a terminating zero.
                assert_eq!(unsafe { CStr::from_ptr(detail.reason.as_ptr()) }.to_bytes(), b"must be at least 1");
                assert_eq!(out.map(<$float>::to_bits), saved.map(<$float>::to_bits));
                // SAFETY: null detail is permitted; other buffers are valid.
                assert_eq!(unsafe { $export(a.as_mut_ptr(), a.len(), 0, out.as_mut_ptr(), ptr::null_mut()) }, code);
                // SAFETY: null output is detected before the invalid n.
                assert_eq!(unsafe { $export(a.as_mut_ptr(), a.len(), 0, ptr::null_mut(), &raw mut detail) }, 5 + 256 * 4);
                // SAFETY: null pointers are checked before any buffer access.
                assert_eq!(unsafe { $export(ptr::null_mut(), 0, 0, ptr::null_mut(), &raw mut detail) }, 5 + 256);
            }
        };
    }
    boundary_test!(double_boundary, f64, rm_aerobasic_solve_dense);
    boundary_test!(single_boundary, f32, rm_aerobasic_solve_dense_f32);

    #[test]
    fn detail_layout() {
        assert_eq!(size_of::<RmAerobasicErrorDetail>(), 208);
        assert_eq!([offset_of!(RmAerobasicErrorDetail, code), offset_of!(RmAerobasicErrorDetail, set),
            offset_of!(RmAerobasicErrorDetail, expected), offset_of!(RmAerobasicErrorDetail, found),
            offset_of!(RmAerobasicErrorDetail, index), offset_of!(RmAerobasicErrorDetail, expected_value),
            offset_of!(RmAerobasicErrorDetail, found_value), offset_of!(RmAerobasicErrorDetail, field),
            offset_of!(RmAerobasicErrorDetail, reason)], [0,4,8,16,24,32,40,48,80]);
    }
}
