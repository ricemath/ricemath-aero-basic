package com.ricemath.aerobasic;

import java.util.Locale;

/** A complete example of thickness and error handling. */
public final class Example {
    private Example() {}

    /** Prints the example results.
     * @param args unused
     */
    public static void main(String[] args) {
        double half = AeroBasic.naca4Thickness(0.12, 0.5, 0);
        System.out.printf(Locale.ROOT, "Half thickness: %.6f chord%n", half);
        try {
            AeroBasic.naca4Thickness(-0.12, 0.5, 0);
        } catch (AeroBasicException error) {
            System.out.println(error.kind() + ": " + error.field());
        }
    }
}
