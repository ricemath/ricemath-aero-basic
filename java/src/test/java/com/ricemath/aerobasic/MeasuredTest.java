package com.ricemath.aerobasic;

import java.util.List;

/** Checks the measured inputs and the uncertainty result records. */
public final class MeasuredTest {
    private MeasuredTest() {}

    /** Runs the checks.
     * @param args unused
     */
    public static void main(String[] args) {
        var m = new Measured(0.12, 0.01);
        BindingTest.check(m.value() == 0.12 && m.stdDev() == 0.01, "Measured inputs preserve values");
        BindingTest.check(Measured.exact(2.0).value() == 2.0 && Measured.exact(2.0).stdDev() == 0.0, "exact");
        for (double bad : new double[] {-1.0, Double.POSITIVE_INFINITY, Double.NaN}) {
            try {
                new Measured(1.0, bad);
                throw new AssertionError("bad std dev accepted");
            } catch (AeroBasicException e) {
                BindingTest.check(e.kind() == AeroBasicException.Kind.BAD_STD_DEV && e.field().equals("std_dev"),
                    "Invalid standard deviations");
            }
        }
        var ok = UncertainOutput.of(1.5, 0.1, new double[] {2.0, 3.0});
        var gone = UncertainOutput.unavailable("jump in the output");
        var r = new UncertainResult(List.of(ok, gone), List.of(new Warning("near_limit", "alpha")));
        BindingTest.check(r.available(0) && !r.available(1), "availability");
        BindingTest.check(r.output(0).value() == 1.5 && r.output(0).stdDev() == 0.1
            && r.output(0).gradient()[1] == 3.0, "available output");
        try {
            r.output(1).stdDev();
            throw new AssertionError("unavailable output read");
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind() == AeroBasicException.Kind.UNAVAILABLE
                && e.reason().equals("jump in the output"), "Output availability and access");
        }
        BindingTest.check(r.warnings().get(0).toString().equals("near_limit: alpha"), "warnings()");
        BindingTest.check(r.toString().contains("near_limit: alpha"), "toString warning");
        System.out.println("MeasuredTest ok");
    }
}
