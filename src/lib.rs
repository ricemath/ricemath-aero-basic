//! Basic aerodynamics for `f32` and `f64`: airfoil geometry and the classical potential-flow
//! methods of incompressible, inviscid flow.
//!
//! The shared API ([`Float`], [`Error`], [`TrailingEdge`]) supports a dense linear solve
//! without allocation ([`solve_dense`]) and NACA 4-digit geometry ([`naca4_thickness`],
//! [`naca4_camber`], [`naca4_surface`], [`naca4_thickness_max`]). The flow methods include
//! thin-airfoil theory ([`thin_naca4`], [`thin_naca4_fourier`]), the NACA 5-digit mean line
//! ([`naca5_constants`], [`naca5_camber`], [`naca5_surface`]), the Joukowski airfoil
//! ([`joukowski_point`], [`joukowski_lift`], [`joukowski_cp`]), the Hess-Smith panel method
//! ([`hess_smith`]), cosine-spaced panel nodes ([`naca4_nodes`]), Prandtl lifting-line theory
//! ([`lifting_line()`], [`elliptic_wing`]), and a horseshoe vortex lattice ([`vlm()`]).
//!
//! Lengths are in units of the chord (airfoils) or of the span (wings); angles are in
//! radians; coefficients are the usual non-dimensional ones (lift `cl`, `CL`, moment `cm`,
//! pressure `cp`, induced drag `CDi`). The methods are inviscid: no boundary layer, no stall,
//! no compressibility. The crate allocates nothing: the methods with a linear system take a
//! caller `work` slice. It is `no_std` without the default feature `std`. All transcendental
//! math goes through `libm`, so results are the same bits on every platform. The crate also uses
//! `ricemath-core` for measured number types and uncertainty propagation.
//!
//! ```
//! use ricemath_aero_basic::{
//!     TrailingEdge, naca4_surface, solve_dense, thin_naca4, naca5_camber,
//!     joukowski_lift, hess_smith, naca4_nodes, lifting_line, elliptic_wing, vlm,
//! };
//! // The methods are also available directly from the crate root.
//! let _ = (
//!     solve_dense::<f64>, thin_naca4::<f64>, naca5_camber::<f64>,
//!     joukowski_lift::<f64>, hess_smith::<f64>, naca4_nodes::<f64>,
//!     lifting_line::<f64>, elliptic_wing::<f64>, vlm::<f64>,
//! );
//! // NACA 2412 at x = 0.3: the upper point is above the mean line, the lower point below it.
//! let [_, yu, _, yl] = naca4_surface(0.02_f64, 0.4, 0.12, 0.3, TrailingEdge::Open).unwrap();
//! assert!(yu > 0.07 && yl < -0.04);
//! ```
#![cfg_attr(not(feature = "std"), no_std)]
// Only the module `simd::x86_64` has `unsafe` code, and only with the feature `simd`.
#![cfg_attr(not(feature = "simd"), forbid(unsafe_code))]

mod error;
mod float;
mod number;
#[cfg(feature = "simd")]
mod simd;
mod solve;

pub mod batch;
pub use batch::{
    BatchError, batch_kernel, elliptic_wing_batch, naca4_camber_batch, naca4_thickness_batch,
};

mod dual;
pub mod linalg;
pub mod naca4;
pub mod uncertain;
mod numeric_slope;
#[path = "generated/uncertain_rest.rs"]
pub mod uncertain_rest;
pub use uncertain_rest::{
    impact_pressure_gamma_u, impact_pressure_u, mach_from_impact_pressure_gamma_u,
    mach_from_cas_u, tas_from_mach_u, mach_from_tas_u, cas_from_tas_u,
    eas_from_mach_u, eas_from_tas_u, tas_from_eas_u, eas_from_cas_u,
    dynamic_pressure_gamma_u, dynamic_pressure_u, dynamic_pressure_from_tas_u,
    compressibility_ratio_u, static_temperature_u, knots_to_ms_u, feet_to_m_u,
    impact_pressure_at_altitude_u, cas_from_mach_at_altitude_u, mach_from_cas_at_altitude_u,
    tas_from_mach_at_altitude_u, tas_from_cas_at_altitude_u, cas_from_tas_at_altitude_u,
    eas_from_cas_at_altitude_u, dynamic_pressure_at_altitude_u,
    standard_atmosphere_u, geopotential_altitude_u, geometric_altitude_u,
    pressure_altitude_u, density_altitude_u, prandtl_glauert_u,
    naca6_thickness_u, naca6_leading_edge_radius_u, naca6_surface_u,
    sutherland_viscosity_u, kinematic_viscosity_u, reynolds_number_u, reynolds_per_length_u,
};
mod uncertain_multi;

pub mod airspeed;
pub mod atmosphere;
pub mod joukowski;
pub mod lifting_line;
pub mod lifting_line_general;
pub mod naca5;
pub mod naca5_reflexed;
pub mod naca6;
pub mod naca6_thickness;
pub mod nodes;
pub mod panel;
pub mod thin_airfoil;
pub mod thwaites;
pub mod viscosity;
pub mod vlm;
pub mod vlm_general;

pub use error::Error;
pub use float::Float;
pub use number::{ExactNumber, Fraction};

pub use joukowski::{joukowski_cp, joukowski_lift, joukowski_point};
pub use lifting_line::{elliptic_wing, lifting_line};
pub use linalg::solve_dense;
pub use naca4::{TrailingEdge, naca4_camber, naca4_surface, naca4_thickness, naca4_thickness_max};

pub use naca5::{naca5_camber, naca5_constants, naca5_surface};
pub use nodes::naca4_nodes;
pub use panel::hess_smith;
pub use thin_airfoil::{thin_naca4, thin_naca4_fourier};
pub use vlm::vlm;

pub use joukowski::{joukowski_cp_ratio, joukowski_lift_ratio, joukowski_point_ratio};
pub use lifting_line::elliptic_wing_ratio;
pub use naca4::{
    naca4_camber_ratio, naca4_surface_ratio, naca4_thickness_max_ratio, naca4_thickness_ratio,
};
pub use naca5::{naca5_camber_ratio, naca5_constants_ratio};
pub use nodes::naca4_nodes_ratio;
pub use thin_airfoil::{thin_naca4_fourier_ratio, thin_naca4_ratio};

/// The crate version, from `Cargo.toml`.
///
/// Provenance: not applicable; the value is set at build time from the manifest.
///
/// # Examples
///
/// ```
/// assert!(ricemath_aero_basic::VERSION.starts_with("0."));
/// ```
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    #[test]
    fn version_is_set() {
        assert!(super::VERSION.starts_with("0."));
    }
}
