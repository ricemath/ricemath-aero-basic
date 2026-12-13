//! The pyo3 module `pyrmathaerobasic._native_pyo3`: each function of `ricemath-aero-basic` in the
//! f64 form and the `_f32` form. The result types and the exceptions are the Python classes of
//! `pyrmathaerobasic._types`, which the ctypes layer uses too.

use pyo3::prelude::*;

mod convert;
mod functions;

/// The module `pyrmathaerobasic._native_pyo3`.
#[pymodule(name = "_native_pyo3")]
fn native_pyo3(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add("__version__", ricemath_aero_basic::VERSION)?;
    functions::register(m)
}
