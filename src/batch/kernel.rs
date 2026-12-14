//! Scalar lane dispatch. Arithmetic and input checks belong to the scalar functions.
use crate::Error;

pub(super) fn run<I, R, F>(mut inputs: I, out: &mut [Result<R, Error>], mut lane: F)
where
    I: Iterator,
    R: Copy,
    F: FnMut(I::Item) -> Result<R, Error>,
{
    let mut work = [Err(Error::NotFinite); 64];
    for chunk in out.chunks_mut(64) {
        for (slot, input) in work.iter_mut().zip(inputs.by_ref().take(chunk.len())) {
            *slot = lane(input);
        }
        for (slot, result) in chunk.iter_mut().zip(work) {
            *slot = result;
        }
    }
}
