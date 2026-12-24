//! Conversion of Python arguments to core inputs, and of core results and errors to Python.

use pyo3::IntoPyObjectExt;
use pyo3::buffer::{Element, PyBuffer};
use pyo3::exceptions::PyValueError;
use pyo3::prelude::*;
use pyo3::types::PyTuple;
use ricemath_aero_basic::{Error, Float, TrailingEdge};

/// The float types of the two forms: `f64` (no suffix) and `f32` (suffix `_f32`).
pub(crate) trait Real: Float + Element {}
impl Real for f64 {}
impl Real for f32 {}

/// A class or function of `pyrmathaerobasic._types`.
fn shared<'py>(py: Python<'py>, name: &str) -> PyResult<Bound<'py, PyAny>> {
    py.import("pyrmathaerobasic._types")?.getattr(name)
}

/// The values of a contiguous buffer of `T`, of a flat sequence of numbers, or of a sequence of
/// rows of `width` values.
pub(crate) fn flat<T: Real>(o: &Bound<'_, PyAny>, width: usize) -> PyResult<Vec<T>> {
    if let Some(buffer) = PyBuffer::<T>::get(o).ok().filter(|b| b.is_c_contiguous()) {
        return buffer.to_vec(o.py());
    }
    let mut out = Vec::new();
    for item in o.try_iter()? {
        let item = item?;
        if let Ok(value) = item.extract::<f64>() {
            out.push(T::from_f64(value));
            continue;
        }
        let row = item
            .try_iter()?
            .map(|v| v?.extract::<f64>())
            .collect::<PyResult<Vec<f64>>>()?;
        if row.len() != width {
            return Err(PyValueError::new_err(format!(
                "a row has {} values, expected {width}",
                row.len()
            )));
        }
        out.extend(row.into_iter().map(T::from_f64));
    }
    Ok(out)
}

/// Nodes: a flat sequence or buffer of x, y values, or a sequence of x, y pairs.
pub(crate) fn pairs<T: Real>(o: &Bound<'_, PyAny>) -> PyResult<Vec<[T; 2]>> {
    let values = flat::<T>(o, 2)?;
    let points = values.chunks_exact(2);
    if points.remainder().is_empty() {
        Ok(points.filter_map(|p| <[T; 2]>::try_from(p).ok()).collect())
    } else {
        Err(PyValueError::new_err("nodes must hold x, y pairs"))
    }
}

/// The trailing edge of a code: 0 open, 1 closed, as in the C library.
pub(crate) fn edge(code: i32) -> Result<TrailingEdge, Error> {
    match code {
        0 => Ok(TrailingEdge::Open),
        1 => Ok(TrailingEdge::Closed),
        _ => Err(Error::InvalidInput {
            name: "te",
            reason: "must be 0 (open) or 1 (closed)",
        }),
    }
}

/// The exception of a core error. `names` are the parameters of the C function: an invalid input
/// has the position plus one of its parameter above the kind byte, as in the C library.
pub(crate) fn raise(py: Python<'_>, e: &Error, names: &[&str]) -> PyErr {
    let (kind, name, reason, steps) = match *e {
        Error::InvalidInput { name, reason } => (1, name, reason, None),
        Error::NotFinite => (2, "", "the result is not finite in the type", None),
        Error::NotConverged { steps } => (3, "", "the root search did not converge", Some(steps)),
        Error::Singular => (4, "", "the linear system is singular", None),
        _ => (7, "", "unknown error", None),
    };
    let position = names.iter().position(|n| *n == name).map_or(0, |p| p + 1);
    shared(py, "error_of")
        .and_then(|f| f.call1((position * 256 + kind, name, reason, steps)))
        .map_or_else(|e| e, PyErr::from_value)
}

/// A float result.
pub(crate) fn float<T: Real>(py: Python<'_>, v: T) -> PyResult<Py<PyAny>> {
    v.to_f64().into_py_any(py)
}

/// A tuple of floats.
pub(crate) fn tuple<T: Real>(py: Python<'_>, v: Vec<T>) -> PyResult<Py<PyAny>> {
    PyTuple::new(py, v.into_iter().map(T::to_f64))?.into_py_any(py)
}

/// The conversion of an array to the result type `class` of `pyrmathaerobasic._types`.
pub(crate) fn named<T: Real, const N: usize>(
    class: &'static str,
) -> impl FnOnce(Python<'_>, [T; N]) -> PyResult<Py<PyAny>> {
    move |py, v| {
        let fields = PyTuple::new(py, v.map(T::to_f64))?;
        Ok(shared(py, class)?.call1(fields)?.unbind())
    }
}

/// A tuple of `Point`.
pub(crate) fn points<T: Real>(py: Python<'_>, v: Vec<[T; 2]>) -> PyResult<Py<PyAny>> {
    let class = shared(py, "Point")?;
    let items = v
        .into_iter()
        .map(|[x, y]| class.call1((x.to_f64(), y.to_f64())))
        .collect::<PyResult<Vec<_>>>()?;
    PyTuple::new(py, items)?.into_py_any(py)
}

/// A `Panel`: the three coefficients and the pressure coefficient of each panel.
pub(crate) fn panel<T: Real>(py: Python<'_>, (v, cp): ([T; 3], Vec<T>)) -> PyResult<Py<PyAny>> {
    let [circulation, pressure, moment] = v.map(T::to_f64);
    let fields = (circulation, pressure, moment, tuple(py, cp)?);
    Ok(shared(py, "Panel")?.call1(fields)?.unbind())
}

/// Decode the optional lattice settings without exposing an oversized argument list.
pub(crate) fn lattice_options<T: Real>(o: &Bound<'_, PyAny>) -> PyResult<(i32, T, Vec<T>, [T; 2])> {
    let o = o.cast::<pyo3::types::PyDict>()?;
    let spacing = o.get_item("spacing")?.map_or(Ok(0), |v| v.extract())?;
    let dihedral = o
        .get_item("dihedral")?
        .map_or(Ok(0.0), |v| v.extract::<f64>())?;
    let slopes = o
        .get_item("camber_slope")?
        .map_or_else(|| Ok(Vec::new()), |v| flat::<T>(&v, 1))?;
    let reference = o
        .get_item("moment_ref")?
        .map_or_else(|| Ok(vec![T::ZERO; 2]), |v| flat::<T>(&v, 1))?;
    let reference = reference
        .as_slice()
        .try_into()
        .map_err(|_| PyValueError::new_err("moment_ref must contain two values"))?;
    Ok((spacing, T::from_f64(dihedral), slopes, reference))
}
