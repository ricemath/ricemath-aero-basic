//! Optional `SIMD` kernels (cargo feature `simd`). Only `x86_64` has kernels.
#[cfg(target_arch = "x86_64")]
pub(crate) mod x86_64;
