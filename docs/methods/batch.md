# Methods: batch

## batch_kernel

**Definition.** Returns the name of the kernel that the batch functions use: "scalar" for the plain loop,
"avx2" on x86-64 with the feature `simd` when the processor supports it, "neon" on aarch64 with the feature `simd`.
No calculation; the value depends on the build and on the processor.
