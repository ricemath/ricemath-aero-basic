//! Basic aerodynamics for `f32` and `f64`: airfoil geometry and the classical potential-flow
//! methods of incompressible, inviscid flow.
//!
//! The seed holds the shared API ([`Float`], [`Error`], [`TrailingEdge`]), the private root
//! search, a dense linear solve without allocation ([`solve_dense`]) and the NACA 4-digit
//! geometry ([`naca4_thickness`], [`naca4_camber`], [`naca4_surface`],
//! [`naca4_thickness_max`]). The rows of `PLAN.md` add thin-airfoil theory, the NACA 5-digit
//! mean line, the Joukowski airfoil, the Hess-Smith panel method, cosine-spaced panel nodes,
//! Prandtl lifting-line theory with the elliptic wing, and a horseshoe vortex lattice.
//!
//! Lengths are in units of the chord (airfoils) or of the span (wings); angles are in
//! radians; coefficients are the usual non-dimensional ones (lift `cl`, `CL`, moment `cm`,
//! pressure `cp`, induced drag `CDi`). The methods are inviscid: no boundary layer, no stall,
//! no compressibility. The crate allocates nothing: the methods with a linear system take a
//! caller `work` slice. It is `no_std` without the default feature `std`. All transcendental
//! math goes through `libm`, so results are the same bits on every platform.
//!
//! This crate is at its start: `PLAN.md` in the repository lists the rows that build it. The
//! modules of the rows hold the description of what a row writes.
//!
//! ```
//! use ricemath_aero_basic::{TrailingEdge, naca4_surface};
//! // NACA 2412 at x = 0.3: the upper point is above the mean line, the lower point below it.
//! let [_, yu, _, yl] = naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Open).unwrap();
//! assert!(yu > 0.07 && yl < -0.04);
//! ```
#![cfg_attr(not(feature = "std"), no_std)]
#![forbid(unsafe_code)]

mod error;
mod float;
mod solve;

pub mod linalg;
pub mod naca4;

pub mod joukowski;
pub mod lifting_line;
pub mod naca5;
pub mod nodes;
pub mod panel;
pub mod thin_airfoil;
pub mod vlm;

pub use error::Error;
pub use float::Float;

// Root-level re-exports of the functions. A function row adds nothing here: the report row of
// release 0.1 adds the re-exports of the items that the other rows wrote.
pub use linalg::solve_dense;
pub use naca4::{TrailingEdge, naca4_camber, naca4_surface, naca4_thickness, naca4_thickness_max};

/// The crate version, from `Cargo.toml`.
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    #[test]
    fn version_is_set() {
        assert!(super::VERSION.starts_with("0."));
    }
}
