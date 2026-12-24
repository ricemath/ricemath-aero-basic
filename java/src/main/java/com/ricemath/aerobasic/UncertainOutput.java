package com.ricemath.aerobasic;

import java.util.Arrays;

/** One output of an uncertain call: available with value, standard deviation and gradient, or unavailable with a reason.
 * @param available whether the output has a correct standard deviation
 * @param value the value; read it only when available
 * @param stdDev the standard deviation; read it only when available
 * @param gradient the partial derivative for each input; read it only when available
 * @param reason why the output is unavailable; empty when available
 */
public record UncertainOutput(boolean available, double value, double stdDev, double[] gradient, String reason) {
    /** Copies the gradient. */
    public UncertainOutput {
        gradient = gradient.clone();
    }

    /** Makes an available output.
     * @param value the value
     * @param stdDev the standard deviation
     * @param gradient the gradient
     * @return the output
     */
    public static UncertainOutput of(double value, double stdDev, double[] gradient) {
        return new UncertainOutput(true, value, stdDev, gradient, "");
    }

    /** Makes an unavailable output.
     * @param reason the reason
     * @return the output
     */
    public static UncertainOutput unavailable(String reason) {
        return new UncertainOutput(false, Double.NaN, Double.NaN, new double[0], reason);
    }

    /** Tells whether the output is available.
     * @return true when the output has a standard deviation
     */
    public boolean isAvailable() {
        return available;
    }

    private void require() {
        if (!available) {
            throw AeroBasicException.of(AeroBasicException.Kind.UNAVAILABLE, "", reason);
        }
    }

    /** Returns the value.
     * @return the value
     */
    @Override
    public double value() {
        require();
        return value;
    }

    /** Returns the standard deviation.
     * @return the standard deviation
     */
    @Override
    public double stdDev() {
        require();
        return stdDev;
    }

    /** Returns a copy of the gradient.
     * @return the gradient
     */
    @Override
    public double[] gradient() {
        require();
        return gradient.clone();
    }

    @Override
    public boolean equals(Object o) {
        return o instanceof UncertainOutput u && available == u.available
            && Double.compare(value, u.value) == 0 && Double.compare(stdDev, u.stdDev) == 0
            && Arrays.equals(gradient, u.gradient) && reason.equals(u.reason);
    }

    @Override
    public int hashCode() {
        return Arrays.hashCode(gradient) * 31 + Double.hashCode(value);
    }

    @Override
    public String toString() {
        return available ? value + " +/- " + stdDev : "unavailable: " + reason;
    }
}
