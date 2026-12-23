//! A private forward-mode value-with-derivatives type in `f64`, for the exact gradients of the
//! `_u` and `_propagate` forms. It has no comparison: a branch is chosen by the caller on plain
//! `f64` values, so no derivative is lost without a visible branch.

use core::ops::{Add, Div, Mul, Neg, Sub};

/// A value with its partial derivatives for `N` inputs.
#[derive(Clone, Copy)]
pub(crate) struct Dual<const N: usize> {
    pub(crate) v: f64,
    pub(crate) g: [f64; N],
}

impl<const N: usize> Dual<N> {
    /// A constant (all partial derivatives 0).
    pub(crate) fn c(v: f64) -> Self {
        Self { v, g: [0.0; N] }
    }

    /// The input number `k` with value `v`.
    pub(crate) fn var(v: f64, k: usize) -> Self {
        let mut g = [0.0; N];
        if let Some(e) = g.get_mut(k) {
            *e = 1.0;
        }
        Self { v, g }
    }

    /// Applies a function with value `f0` and slope `f1` at `self.v` (chain rule).
    fn chain(self, f0: f64, f1: f64) -> Self {
        let mut g = self.g;
        for e in &mut g {
            *e *= f1;
        }
        Self { v: f0, g }
    }

    pub(crate) fn sqrt(self) -> Self {
        let r = libm::sqrt(self.v);
        self.chain(r, 0.5 / r)
    }

    pub(crate) fn sin(self) -> Self {
        self.chain(libm::sin(self.v), libm::cos(self.v))
    }

    pub(crate) fn cos(self) -> Self {
        self.chain(libm::cos(self.v), -libm::sin(self.v))
    }

    /// `atan2(self, x)`.
    pub(crate) fn atan2(self, x: Self) -> Self {
        let d = self.v * self.v + x.v * x.v;
        let mut g = [0.0; N];
        for ((o, gy), gx) in g.iter_mut().zip(&self.g).zip(&x.g) {
            *o = (x.v * gy - self.v * gx) / d;
        }
        Self {
            v: libm::atan2(self.v, x.v),
            g,
        }
    }
}

impl<const N: usize> Add for Dual<N> {
    type Output = Self;
    fn add(self, o: Self) -> Self {
        let mut g = self.g;
        for (a, b) in g.iter_mut().zip(&o.g) {
            *a += b;
        }
        Self { v: self.v + o.v, g }
    }
}

impl<const N: usize> Sub for Dual<N> {
    type Output = Self;
    fn sub(self, o: Self) -> Self {
        let mut g = self.g;
        for (a, b) in g.iter_mut().zip(&o.g) {
            *a -= b;
        }
        Self { v: self.v - o.v, g }
    }
}

impl<const N: usize> Neg for Dual<N> {
    type Output = Self;
    fn neg(self) -> Self {
        Self::c(0.0) - self
    }
}

impl<const N: usize> Mul for Dual<N> {
    type Output = Self;
    fn mul(self, o: Self) -> Self {
        let mut g = [0.0; N];
        for ((r, a), b) in g.iter_mut().zip(&self.g).zip(&o.g) {
            *r = a * o.v + self.v * b;
        }
        Self { v: self.v * o.v, g }
    }
}

impl<const N: usize> Div for Dual<N> {
    type Output = Self;
    fn div(self, o: Self) -> Self {
        let mut g = [0.0; N];
        for ((r, a), b) in g.iter_mut().zip(&self.g).zip(&o.g) {
            *r = (a * o.v - self.v * b) / (o.v * o.v);
        }
        Self { v: self.v / o.v, g }
    }
}

impl<const N: usize> Mul<f64> for Dual<N> {
    type Output = Self;
    fn mul(self, k: f64) -> Self {
        self * Self::c(k)
    }
}

/// A gradient entry that is not finite becomes `+infinity`: never NaN.
pub(crate) fn clean<const N: usize>(g: [f64; N]) -> [f64; N] {
    g.map(|e| if e.is_finite() { e } else { f64::INFINITY })
}
