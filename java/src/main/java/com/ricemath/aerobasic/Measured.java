package com.ricemath.aerobasic;

/** A measured input: a value and its standard deviation.
 * @param value the nominal value
 * @param stdDev the standard deviation; finite and not negative
 */
public record Measured(double value, double stdDev) {
    /** Checks the standard deviation. */
    public Measured {
        if (Double.isNaN(stdDev) || Double.isInfinite(stdDev) || stdDev < 0.0) {
            throw AeroBasicException.of(AeroBasicException.Kind.BAD_STD_DEV, "std_dev",
                "the standard deviation is negative or not finite");
        }
    }

    /** Returns an exact input.
     * @param x the value
     * @return a measured input with zero standard deviation
     */
    public static Measured exact(double x) {
        return new Measured(x, 0.0);
    }
}
