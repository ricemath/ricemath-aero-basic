//! The float trait of the crate: the operations that the functions need, for `f32` and `f64`.
//!
//! Design point D1 (`PLAN.md`): the trait is sealed, so only `f32` and `f64` implement it.
//! Every function that is not exact in IEEE 754 arithmetic goes through the crate `libm`, so
//! a function gives the same bits on every platform.

use core::fmt::{Debug, Display};
use core::ops::{Add, Div, Mul, Neg, Sub};

mod private {
    pub trait Sealed {}
    impl Sealed for f32 {}
    impl Sealed for f64 {}
}

/// A binary floating-point type that the functions accept: `f32` or `f64`.
///
/// The trait is sealed: other crates cannot implement it.
///
/// Precision: `f32` and `f64` each evaluate in their own arithmetic; `from_f64` rounds to the
/// nearest value of the type. Provenance: the trait is crate design (design point D1); no
/// external source was read for it.
///
/// # Examples
///
/// ```
/// use ricemath_aero_basic::Float;
/// fn half<T: Float>() -> T { T::from_f64(0.5) }
/// assert_eq!(half::<f32>(), 0.5_f32);
/// assert_eq!(half::<f64>(), 0.5_f64);
/// assert_eq!(<f32 as Float>::MANTISSA_DIGITS, 24);
/// ```
pub trait Float:
    Copy
    + Debug
    + Display
    + PartialOrd
    + Add<Output = Self>
    + Sub<Output = Self>
    + Mul<Output = Self>
    + Div<Output = Self>
    + Neg<Output = Self>
    + private::Sealed
    + num_core::measured::MeasuredFloat
{
    /// 0.
    const ZERO: Self;
    /// 1.
    const ONE: Self;
    /// 2.
    const TWO: Self;
    /// 1/2.
    const HALF: Self;
    /// The number pi.
    const PI: Self;
    /// pi / 2.
    const FRAC_PI_2: Self;
    /// pi / 4.
    const FRAC_PI_4: Self;
    /// A quiet NaN.
    const NAN: Self;
    /// Positive infinity.
    const INFINITY: Self;
    /// The machine epsilon (the distance from 1 to the next larger value).
    const EPSILON: Self;
    /// The largest finite value.
    const MAX: Self;
    /// The smallest positive normal value.
    const MIN_POSITIVE: Self;
    /// The number of significand bits, the hidden bit included (24 or 53).
    const MANTISSA_DIGITS: u32;

    /// The value nearest to `v`.
    fn from_f64(v: f64) -> Self;
    /// The value nearest to `v`.
    fn from_u32(v: u32) -> Self;
    /// The value as `f64` (exact).
    fn to_f64(self) -> f64;
    /// The absolute value.
    #[must_use]
    fn abs(self) -> Self;
    /// The smaller of two values (`other` when `self` is NaN).
    #[must_use]
    fn min(self, other: Self) -> Self;
    /// The larger of two values (`other` when `self` is NaN).
    #[must_use]
    fn max(self, other: Self) -> Self;
    /// The square root (libm).
    #[must_use]
    fn sqrt(self) -> Self;
    /// `sqrt(self^2 + y^2)` without overflow or underflow of the squares (libm).
    #[must_use]
    fn hypot(self, y: Self) -> Self;
    /// The sine (libm).
    #[must_use]
    fn sin(self) -> Self;
    /// The cosine (libm).
    #[must_use]
    fn cos(self) -> Self;
    /// The tangent (libm).
    #[must_use]
    fn tan(self) -> Self;
    /// The angle of the point `(x, self)` in `[-pi, pi]` (libm `atan2(self, x)`).
    #[must_use]
    fn atan2(self, x: Self) -> Self;
    /// The natural logarithm (libm).
    #[must_use]
    fn ln(self) -> Self;
    /// True for NaN.
    fn is_nan(self) -> bool;
    /// True when the value is neither infinite nor NaN.
    fn is_finite(self) -> bool;
}

fn f64_to_f32(v: f64) -> f32 {
    let bits = v.to_bits();
    let sign = (bits >> 32) & 0x8000_0000;
    let exponent = (bits >> 52) & 0x7ff;
    let fraction = bits & 0x000f_ffff_ffff_ffff;
    let magnitude = f32_magnitude(exponent, fraction);
    // The constructed encoding has exactly 32 bits; take its four low bytes.
    let [a, b, c, d, _, _, _, _] = (sign | magnitude).to_le_bytes();
    f32::from_bits(u32::from_le_bytes([a, b, c, d]))
}

/// Narrow the magnitude with round-to-nearest, ties-to-even, using integer bits only.
fn f32_magnitude(exponent: u64, fraction: u64) -> u64 {
    if exponent == 0x7ff {
        // Preserve the high payload bits and quiet NaNs, as in primitive narrowing.
        return 0x7f80_0000
            | if fraction == 0 {
                0
            } else {
                (fraction >> 29) | 0x0040_0000
            };
    }
    if exponent > 1150 {
        return 0x7f80_0000;
    }
    if exponent < 873 {
        return 0;
    }
    let significand = fraction | (1 << 52);
    // Normal results discard 29 bits; subnormal results discard additional bits.
    let shift = if exponent < 897 { 926 - exponent } else { 29 };
    let retained = significand >> shift;
    let discarded = significand & ((1 << shift) - 1);
    let halfway = 1 << (shift - 1);
    let rounded =
        retained + u64::from(discarded > halfway || (discarded == halfway && retained & 1 != 0));
    // Addition carries a rounded significand into the next binade, including infinity.
    if exponent < 897 {
        rounded
    } else {
        ((exponent - 897) << 23) + rounded
    }
}

fn f64_to_f64(v: f64) -> f64 {
    v
}

macro_rules! impl_float {
    ($t:ty, $bits:ty, $from:path, $to:path, $sqrt:path, $hypot:path, $sin:path, $cos:path, $tan:path, $atan2:path, $ln:path, $pi:expr, $half_pi:expr, $quarter_pi:expr) => {
        impl Float for $t {
            const ZERO: Self = 0.0;
            const ONE: Self = 1.0;
            const TWO: Self = 2.0;
            const HALF: Self = 0.5;
            const PI: Self = $pi;
            const FRAC_PI_2: Self = $half_pi;
            const FRAC_PI_4: Self = $quarter_pi;
            const NAN: Self = <$t>::NAN;
            const INFINITY: Self = <$t>::INFINITY;
            const EPSILON: Self = <$t>::EPSILON;
            const MAX: Self = <$t>::MAX;
            const MIN_POSITIVE: Self = <$t>::MIN_POSITIVE;
            const MANTISSA_DIGITS: u32 = <$t>::MANTISSA_DIGITS;

            #[inline]
            fn from_f64(v: f64) -> Self {
                $from(v)
            }
            #[inline]
            fn from_u32(v: u32) -> Self {
                $from(f64::from(v))
            }
            #[inline]
            fn to_f64(self) -> f64 {
                $to(self)
            }
            #[inline]
            fn abs(self) -> Self {
                <$t>::from_bits(self.to_bits() & !(1 << (<$bits>::BITS - 1)))
            }
            #[inline]
            fn min(self, other: Self) -> Self {
                if self < other { self } else { other }
            }
            #[inline]
            fn max(self, other: Self) -> Self {
                if self > other { self } else { other }
            }
            #[inline]
            fn sqrt(self) -> Self {
                $sqrt(self)
            }
            #[inline]
            fn hypot(self, y: Self) -> Self {
                $hypot(self, y)
            }
            #[inline]
            fn sin(self) -> Self {
                $sin(self)
            }
            #[inline]
            fn cos(self) -> Self {
                $cos(self)
            }
            #[inline]
            fn tan(self) -> Self {
                $tan(self)
            }
            #[inline]
            fn atan2(self, x: Self) -> Self {
                $atan2(self, x)
            }
            #[inline]
            fn ln(self) -> Self {
                $ln(self)
            }
            #[inline]
            fn is_nan(self) -> bool {
                <$t>::is_nan(self)
            }
            #[inline]
            fn is_finite(self) -> bool {
                <$t>::is_finite(self)
            }
        }
    };
}

impl_float!(
    f32,
    u32,
    f64_to_f32,
    f64::from,
    libm::sqrtf,
    libm::hypotf,
    libm::sinf,
    libm::cosf,
    libm::tanf,
    libm::atan2f,
    libm::logf,
    core::f32::consts::PI,
    core::f32::consts::FRAC_PI_2,
    core::f32::consts::FRAC_PI_4
);
impl_float!(
    f64,
    u64,
    f64_to_f64,
    f64_to_f64,
    libm::sqrt,
    libm::hypot,
    libm::sin,
    libm::cos,
    libm::tan,
    libm::atan2,
    libm::log,
    core::f64::consts::PI,
    core::f64::consts::FRAC_PI_2,
    core::f64::consts::FRAC_PI_4
);

#[cfg(test)]
mod tests {
    use super::Float;

    #[test]
    fn narrowing_rounds_at_binade_and_subnormal_boundaries() {
        // Given adjacent f32 values across every finite exponent, when narrowing
        // around their midpoint, then ties choose the even significand.
        for exponent in 0..255_u32 {
            for fraction in [0, 1, 2, 0x003f_ffff, 0x007f_fffe, 0x007f_ffff] {
                let lower_bits = (exponent << 23) | fraction;
                let upper_bits = lower_bits + 1;
                let lower = f64::from(f32::from_bits(lower_bits));
                let upper = if upper_bits == 0x7f80_0000 {
                    f64::from_bits(1151 << 52) // 2^128: overflow rounding boundary.
                } else {
                    f64::from(f32::from_bits(upper_bits))
                };
                let midpoint = lower + (upper - lower) * 0.5;
                let even_bits = lower_bits + (lower_bits & 1);
                for (input, expected) in [
                    (lower, lower_bits),
                    (f64::from_bits(midpoint.to_bits() - 1), lower_bits),
                    (midpoint, even_bits),
                    (f64::from_bits(midpoint.to_bits() + 1), upper_bits),
                ] {
                    assert_eq!(<f32 as Float>::from_f64(input).to_bits(), expected);
                    assert_eq!(
                        <f32 as Float>::from_f64(-input).to_bits(),
                        expected | 0x8000_0000
                    );
                }
            }
        }
    }

    #[test]
    fn narrowing_preserves_special_value_classes_and_signs() {
        // Given underflow, overflow and special values, when narrowing, then
        // signed zero, signed infinity and NaN classifications are preserved.
        for input in [0.0, f64::from_bits(1), f64::MIN_POSITIVE] {
            assert_eq!(<f32 as Float>::from_f64(input).to_bits(), 0);
            assert_eq!(<f32 as Float>::from_f64(-input).to_bits(), 0x8000_0000);
        }
        for input in [f64::MAX, f64::INFINITY] {
            assert_eq!(<f32 as Float>::from_f64(input).to_bits(), 0x7f80_0000);
            assert_eq!(<f32 as Float>::from_f64(-input).to_bits(), 0xff80_0000);
        }
        for bits in [0x7ff0_0000_0000_0001, 0x7ff8_0000_0000_0000, u64::MAX] {
            assert!(Float::is_nan(<f32 as Float>::from_f64(f64::from_bits(
                bits
            ))));
        }
    }

    #[test]
    fn libm_functions_are_used() {
        assert_eq!(Float::sqrt(4.0_f64).to_bits(), 2.0_f64.to_bits());
        assert_eq!(Float::sqrt(9.0_f32).to_bits(), 3.0_f32.to_bits());
        assert_eq!(Float::hypot(3.0_f32, 4.0).to_bits(), 5.0_f32.to_bits());
        assert_eq!(Float::hypot(3.0_f64, 4.0).to_bits(), 5.0_f64.to_bits());
        assert_eq!(Float::sin(0.0_f64).to_bits(), 0.0_f64.to_bits());
        assert_eq!(Float::cos(0.0_f32).to_bits(), 1.0_f32.to_bits());
        assert_eq!(Float::tan(0.0_f64).to_bits(), 0.0_f64.to_bits());
        assert_eq!(Float::tan(0.0_f32).to_bits(), 0.0_f32.to_bits());
        assert_eq!(
            Float::atan2(1.0_f64, 0.0).to_bits(),
            core::f64::consts::FRAC_PI_2.to_bits()
        );
        assert_eq!(
            Float::atan2(0.0_f32, -1.0).to_bits(),
            core::f32::consts::PI.to_bits()
        );
        assert_eq!(Float::ln(1.0_f64).to_bits(), 0.0_f64.to_bits());
        assert_eq!(Float::ln(1.0_f32).to_bits(), 0.0_f32.to_bits());
        assert_eq!(Float::abs(-0.0_f64).to_bits(), 0);
        assert_eq!(Float::abs(-2.5_f32).to_bits(), 2.5_f32.to_bits());
    }

    #[test]
    fn conversions_constants_and_flags() {
        assert_eq!(<f32 as Float>::from_f64(0.1).to_bits(), 0.1_f32.to_bits());
        assert_eq!(
            <f32 as Float>::from_u32(16_777_217).to_bits(),
            16_777_216.0_f32.to_bits()
        );
        assert_eq!(Float::to_f64(0.5_f32).to_bits(), 0.5_f64.to_bits());
        assert!(Float::is_nan(<f32 as Float>::NAN));
        assert!(!Float::is_finite(<f64 as Float>::INFINITY));
        assert_eq!(<f64 as Float>::MANTISSA_DIGITS, 53);
        assert_eq!(<f32 as Float>::MANTISSA_DIGITS, 24);
        assert_eq!(
            (<f64 as Float>::TWO * <f64 as Float>::HALF).to_bits(),
            1.0_f64.to_bits()
        );
        assert_eq!(
            <f64 as Float>::FRAC_PI_4.to_bits(),
            core::f64::consts::FRAC_PI_4.to_bits()
        );
        assert_eq!(
            <f32 as Float>::FRAC_PI_2.to_bits(),
            core::f32::consts::FRAC_PI_2.to_bits()
        );
        assert_eq!(<f32 as Float>::MAX.to_bits(), f32::MAX.to_bits());
        assert_eq!(
            <f64 as Float>::MIN_POSITIVE.to_bits(),
            f64::MIN_POSITIVE.to_bits()
        );
        assert_eq!(<f64 as Float>::EPSILON.to_bits(), f64::EPSILON.to_bits());
        assert_eq!(Float::min(1.0_f64, 2.0).to_bits(), 1.0_f64.to_bits());
        assert_eq!(Float::max(1.0_f32, 2.0).to_bits(), 2.0_f32.to_bits());
        assert_eq!(<f64 as Float>::ZERO.to_bits(), 0);
        assert_eq!(<f32 as Float>::ONE.to_bits(), 1.0_f32.to_bits());
    }
}
