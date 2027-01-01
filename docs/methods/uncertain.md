# Methods: uncertain

The type `Measured<T>` (a value and a standard deviation in the unit of the value) is shared by the ricemath libraries.
It comes from the `ricemath-core` crate and is re-exported in `uncertain`; its methods are documented there.

## Independent numeric propagation

**Derivation.** Write each independent input as its nominal value plus a zero-mean
perturbation with standard deviation s_i. The first-order output perturbation is
the sum of g_i times those perturbations. Independence makes the cross terms zero,
so its variance is the sum of (g_i s_i)^2. Each result is propagated separately;
the result does not describe covariance between output fields.

The nominal output comes directly from the plain solver, preserving its floating
point bits. For long derivatives the helper checks left and right quadratic
difference quotients and two central widths. The starting width is one thousandth
of the larger of the input magnitude and its standard deviation. Up to eight
widths, each one quarter of the previous width, are tried. A domain edge can use
one-sided checks. Failure to find an agreeing finite slope returns Unavailable.
Zero standard deviations skip slope evaluation. A domain failure within two input
standard deviations produces NearLimit. These are local numerical checks, not a
proof of global smoothness or a guarantee about higher-order propagation error.

Scalar-input lifting-line and vortex-lattice forms use caller-owned scratch,
including an f64 buffer for slope evaluations when the nominal type is f32.
Their original aerodynamic source gaps remain recorded on the plain functions.
List-input solvers and sampled boundary-layer integration use caller Monte Carlo:
independent per-element standard deviations would omit correlations of geometry,
station positions, velocity profiles and camber.
