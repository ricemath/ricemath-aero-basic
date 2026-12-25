# Methods: batch

## batch_kernel

**Definition.** Returns the name of the kernel that the batch functions use: "scalar" for the plain loop,
"avx2" on x86-64 with the feature `simd` when the processor supports it, "neon" on aarch64 with the feature `simd`.
No calculation; the value depends on the build and on the processor.

## force_scalar_kernel

**Definition.** `force_scalar_kernel(on)` stores `on` in a process-wide atomic flag (relaxed order). While the flag is
true, the check that decides whether the AVX2 batch kernel runs answers no, so every batch function uses the scalar
code. The AVX2 kernels do the operations of the scalar code in the same order (no fused multiply-add, no reordered
sum), so the flag changes the speed and not the result. The flag has no effect when AVX2 is not found or the `std`
feature is off (the kernel is then not used anyway).
