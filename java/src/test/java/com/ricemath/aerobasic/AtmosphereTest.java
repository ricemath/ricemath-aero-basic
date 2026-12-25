package com.ricemath.aerobasic;

import java.nio.file.*;

/** Replays the atmosphere reference rows with the bounds of the Rust test, and one invalid input. */
public final class AtmosphereTest {
    private AtmosphereTest() {}

    private static boolean close(double got, double want, double rel, double abs) {
        double d = Math.abs(got - want);
        return d <= rel * Math.abs(want) || d < abs;
    }

    /** Runs the checks.
     * @param args unused
     * @throws Exception if a reference differs
     */
    public static void main(String[] args) throws Exception {
        int count = 0;
        for (String line : Files.readAllLines(Path.of("tests/fixtures/atmosphere.tsv"))) {
            if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
            String[] r = line.split("\t");
            String[] s = r[2].split(",");
            double a = Double.parseDouble(s[0]);
            double b = s.length > 1 ? Double.parseDouble(s[1]) : 0.0;
            double want = Double.parseDouble(r[3]);
            boolean ok;
            switch (r[0]) {
                case "standard_atmosphere" -> {
                    var air = AeroBasic.standardAtmosphere(a);
                    double[] v = {air.temperature(), air.pressure(), air.density(), air.speedOfSound()};
                    ok = close(v[java.util.List.of("T", "P", "rho", "a").indexOf(r[1])], want, 1e-12, 0.0);
                }
                case "geopotential_altitude" -> ok = close(AeroBasic.geopotentialAltitude(a, b), want, 1e-14, 1e-9);
                case "geometric_altitude" -> ok = close(AeroBasic.geometricAltitude(a, b), want, 1e-14, 1e-9);
                case "pressure_altitude" -> ok = close(AeroBasic.pressureAltitude(a), want, 0.0, 1e-7);
                case "density_altitude" -> ok = close(AeroBasic.densityAltitude(a), want, 0.0, 1e-7);
                case "prandtl_glauert" -> ok = close(AeroBasic.prandtlGlauert(a, b), want, 1e-14, 0.0);
                default -> throw new AssertionError("unknown function " + r[0]);
            }
            BindingTest.check(ok, "atmosphere row " + line);
            count++;
        }
        BindingTest.check(count > 100, "too few atmosphere rows");
        BindingTest.check(Math.abs(AeroBasic.standardAtmosphere(0.0f).pressure() - 101325.0f) < 1.0f, "float form");
        BindingTest.check(Math.abs(AeroBasic.standardAtmosphere(0.0).pressure() - 101325.0) < 1e-6, "sea level");
        try {
            AeroBasic.standardAtmosphere(90000.0);
            throw new AssertionError("altitude out of range accepted");
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind() == AeroBasicException.Kind.INVALID_INPUT, "kind " + e);
        }
        System.out.println("AtmosphereTest: " + count + " rows PASS");
    }
}
