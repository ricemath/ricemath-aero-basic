//! C boundary checks for the general wing solvers.
use ricemath_aero_basic_capi::*;

#[test]
fn general_wing_exports_exist() {
    let _ = rm_aerobasic_lifting_line_general;
    let _ = rm_aerobasic_lifting_line_general_f32;
    let _ = rm_aerobasic_lifting_line_nonlinear;
    let _ = rm_aerobasic_lifting_line_nonlinear_f32;
    let _ = rm_aerobasic_vlm_general;
    let _ = rm_aerobasic_vlm_general_f32;
}
