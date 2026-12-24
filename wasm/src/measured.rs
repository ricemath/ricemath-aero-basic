//! Measured calls of the WebAssembly module: the `_propagate` exports of the C library, called
//! on the stored argument list. No formula of its own.
use crate::{State, STATE};
use core::ffi::c_char;
use ricemath_aero_basic_capi::uncertain::Out;
use ricemath_aero_basic_capi::uncertain::exports as e;
use ricemath_aero_basic_capi::{RmAerobasicErrorDetail, Fault as _Unused};

/// Layout per function number: (lead exact count, measured count, tail exact count, outputs); all zero when the function has no measured form.
#[rustfmt::skip]
pub const SHAPES: [(u32, u32, u32, u32); 35] = [
    (0,0,0,0), (0,2,1,1), (0,3,0,2), (0,4,1,4), (0,1,1,2), (0,3,0,2), (0,3,0,3), (0,4,0,1),
    (0,0,0,0), (0,3,0,2), (0,2,0,2), (0,3,0,2), (0,4,1,4), (0,0,0,0), (0,0,0,0), (0,3,0,4),
    (0,2,1,1), (0,0,0,0), (0,0,0,0), (0,3,0,1), (0,1,0,1), (0,1,0,1), (0,1,0,1), (0,1,0,1),
    (0,1,0,1), (0,1,0,1), (0,1,0,1), (0,2,0,1), (0,0,0,0), (0,0,0,0), (0,0,0,0), (1,2,0,2),
    (1,3,1,4), (0,3,0,2), (0,1,0,2),
];
