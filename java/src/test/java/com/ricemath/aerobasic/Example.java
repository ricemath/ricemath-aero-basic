package com.ricemath.aerobasic;

import java.util.Locale;

/** A complete example of thickness and error handling. */
public final class Example {
    private Example() {}

    /** Prints the example results.
     * @param args unused
     */
    public static void main(String[] args) {
        var lattice = AeroBasic.vlmGeneral(6.0, 1.0, 0.0, 0.1, 6, 1,
            AeroBasic.Spacing.EQUAL, 0.0, new double[0], new double[2], new double[42]);
        System.out.printf(Locale.ROOT, "Lattice: %.6f %.6f %.6f%n", lattice.cl(), lattice.cdi(), lattice.moment());
        var linear = AeroBasic.liftingLineGeneral(8.0, 0.4, new double[] {0.1}, 6.0, new double[2]);
        System.out.printf(Locale.ROOT, "Full span: %.6f %.6f %.6f%n", linear.cl(), linear.cdi(), linear.moment());
        var nonlinear = AeroBasic.liftingLineNonlinear(8.0, 0.4, new double[] {0.1},
            (station, angle) -> 6.0 * angle, 0.1, 1e-12, 1000, new double[2]);
        System.out.printf(Locale.ROOT, "Section curve: %.6f %.6f %.6f%n", nonlinear.cl(), nonlinear.cdi(), nonlinear.moment());
        double half = AeroBasic.naca4Thickness(0.12, 0.5, 0);
        System.out.printf(Locale.ROOT, "Half thickness: %.6f chord%n", half);
        try {
            AeroBasic.naca4Thickness(-0.12, 0.5, 0);
        } catch (AeroBasicException error) {
            System.out.println(error.kind() + ": " + error.field());
        }
    }
}
