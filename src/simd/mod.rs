//! Optional `SIMD` kernels (cargo feature `simd`). `x86_64` and `aarch64` have kernels.
#[cfg(target_arch = "aarch64")]
pub(crate) mod aarch64;
#[cfg(target_arch = "x86_64")]
pub(crate) mod x86_64;
