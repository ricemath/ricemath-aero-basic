package com.ricemath.aerobasic;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

/** Replays tests/fixtures/airspeed.tsv through the Java airspeed and viscosity functions. */
public final class AirspeedTest {
    private AirspeedTest() {}

    /** Runs every reference row and one invalid input per function.
     * @param args unused
     * @throws Exception when a check fails
     */
    public static void main(String[] args) throws Exception {
        int count = 0;
        for (String line : Files.readAllLines(Path.of("tests/fixtures/airspeed.tsv"))) {
            if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
            String[] r = line.split("\t");
            double[] a = Arrays.stream(r[2].split(",")).mapToDouble(Double::parseDouble).toArray();
            double want = Double.parseDouble(r[3]);
            double got = call(r[0], a);
            BindingTest.check(Math.abs(got - want) <= 1e-12 * Math.abs(want) + 1e-300, "airspeed " + line + " got=" + got);
            count++;
        }
        BindingTest.check(count > 1000, "airspeed rows missing");
        // The fixture has no row for these; compare with exact relations and the single precision forms.
        BindingTest.check(Math.abs(AeroBasic.knotsToMs(100.0) - 51.4444444444444) < 1e-9, "knots");
        BindingTest.check(Math.abs(AeroBasic.feetToM(1000.0) - 304.8) < 1e-9, "feet");
        BindingTest.check(Math.abs(AeroBasic.kinematicViscosity(1.8e-5, 1.2) - 1.5e-5) < 1e-17, "nu");
        BindingTest.check(Math.abs(AeroBasic.reynoldsNumber(1.2, 50.0, 2.0, 1.8e-5) - 6666666.666666667) < 1e-3, "Re");
        BindingTest.check(Math.abs(AeroBasic.staticTemperature(AeroBasic.totalTemperature(250.0, 0.7, 0.9), 0.7, 0.9) - 250.0) < 1e-9, "Tt");
        BindingTest.check(Math.abs(AeroBasic.impactPressureGamma(0.8, 26436.0, 1.4) - AeroBasic.impactPressure(0.8, 26436.0)) < 1e-6, "qc gamma");
        BindingTest.check(Math.abs(AeroBasic.machFromImpactPressureGamma(AeroBasic.impactPressure(0.8, 26436.0), 26436.0, 1.4) - 0.8) < 1e-9, "M gamma");
        BindingTest.check(Math.abs(AeroBasic.dynamicPressureGamma(0.8, 26436.0, 1.4) - AeroBasic.dynamicPressure(0.8, 26436.0)) < 1e-6, "q gamma");
        double[] altitude = {
            AeroBasic.impactPressureAtAltitude(0.8, 5000.0), AeroBasic.casFromMachAtAltitude(0.8, 5000.0),
            AeroBasic.machFromCasAtAltitude(150.0, 5000.0), AeroBasic.tasFromMachAtAltitude(0.8, 5000.0),
            AeroBasic.tasFromCasAtAltitude(150.0, 5000.0), AeroBasic.casFromTasAtAltitude(200.0, 5000.0),
            AeroBasic.easFromCasAtAltitude(150.0, 5000.0), AeroBasic.dynamicPressureAtAltitude(0.8, 5000.0)};
        for (double v : altitude) BindingTest.check(v > 0 && Double.isFinite(v), "at altitude");
        BindingTest.check(Math.abs(AeroBasic.casFromMachAtAltitude(0.0, 0.0)) < 1e-12, "cas at zero");
        BindingTest.check(Math.abs(AeroBasic.tasFromEas(AeroBasic.easFromTas(100.0, 0.9), 0.9) - 100.0) < 1e-9, "eas round trip");
        BindingTest.check(Math.abs(AeroBasic.compressibilityRatio(0.5f) - AeroBasic.compressibilityRatio(0.5)) < 1e-5, "f32 compressibility");
        BindingTest.check(Math.abs(AeroBasic.casFromMach(0.8f, 26436.0f) - AeroBasic.casFromMach(0.8, 26436.0)) < 1e-2, "f32 cas");
        BindingTest.check(Math.abs(AeroBasic.dynamicPressureFromTas(100.0f, 1.2f) - 6000.0f) < 1e-2, "f32 q");
        invalid(() -> AeroBasic.impactPressure(-1.0, 101325.0), "mach");
        invalid(() -> AeroBasic.knotsToMs(Double.NaN), "knots");
        invalid(() -> AeroBasic.feetToM(Double.POSITIVE_INFINITY), "feet");
        invalid(() -> AeroBasic.kinematicViscosity(1.8e-5, 0.0), "density");
        invalid(() -> AeroBasic.reynoldsNumber(1.2, 50.0, -1.0, 1.8e-5), "length");
        invalid(() -> AeroBasic.sutherlandViscosity(-1.0, 1.8e-5, 288.15, 110.4), "t");
        invalid(() -> AeroBasic.casFromMachAtAltitude(0.8, 1.0e9), "altitude");
        invalid(() -> AeroBasic.impactPressureGamma(0.8, 26436.0, 0.5), "gamma");
        invalid(() -> AeroBasic.compressibilityRatio(-1.0f), "mach");
        // Uncertain airspeed forms: measured and propagate match plain values and reject invalid inputs.
        var u1 = AeroBasic.machFromImpactPressure(new Measured(13861.45, 30.0), new Measured(26436.0, 40.0)).output(0);
        BindingTest.check(Double.doubleToLongBits(u1.value()) == Double.doubleToLongBits(AeroBasic.machFromImpactPressure(13861.45, 26436.0)) && u1.stdDev() > 0, "mach_u");
        var u2 = AeroBasic.casFromMach(new Measured(0.8, 0.01), new Measured(26436.0, 50.0)).output(0);
        BindingTest.check(Double.doubleToLongBits(u2.value()) == Double.doubleToLongBits(AeroBasic.casFromMach(0.8, 26436.0)) && u2.stdDev() > 0, "cas_u");
        var u3 = AeroBasic.tasFromCas(new Measured(150.0, 1.0), new Measured(26436.0, 100.0), new Measured(223.15, 1.0)).output(0);
        BindingTest.check(Double.doubleToLongBits(u3.value()) == Double.doubleToLongBits(AeroBasic.tasFromCas(150.0, 26436.0, 223.15)) && u3.stdDev() > 0, "tas_u");
        var u4 = AeroBasic.totalTemperature(new Measured(223.15, 0.5), new Measured(0.8, 0.01), new Measured(0.9, 0.02)).output(0);
        BindingTest.check(Double.doubleToLongBits(u4.value()) == Double.doubleToLongBits(AeroBasic.totalTemperature(223.15, 0.8, 0.9)) && u4.stdDev() > 0, "tt_u");
        var p1 = AeroBasic.machFromImpactPressurePropagate(new double[]{13861.45, 26436.0}, new double[]{30.0, 40.0}, null).output(0);
        BindingTest.check(Math.abs(p1.stdDev() - u1.stdDev()) <= 1e-12 * u1.stdDev(), "mach_prop");
        invalid(() -> AeroBasic.machFromImpactPressure(new Measured(-1.0, 1.0), new Measured(26436.0, 1.0)), "mach_u invalid");
        System.out.println("AirspeedTest: " + count + " reference rows PASS");
    }

    private static void invalid(Runnable call, String label) {
        try {
            call.run();
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind() == AeroBasicException.Kind.INVALID_INPUT, "kind " + label + " " + e);
            return;
        }
        throw new AssertionError("invalid input accepted: " + label);
    }

    private static double call(String name, double[] a) {
        return switch (name) {
            case "impact_pressure" -> AeroBasic.impactPressure(a[0], a[1]);
            case "mach_from_impact_pressure" -> AeroBasic.machFromImpactPressure(a[0], a[1]);
            case "cas_from_mach" -> AeroBasic.casFromMach(a[0], a[1]);
            case "mach_from_cas" -> AeroBasic.machFromCas(a[0], a[1]);
            case "tas_from_mach" -> AeroBasic.tasFromMach(a[0], a[1]);
            case "mach_from_tas" -> AeroBasic.machFromTas(a[0], a[1]);
            case "cas_from_tas" -> AeroBasic.casFromTas(a[0], a[1], a[2]);
            case "tas_from_cas" -> AeroBasic.tasFromCas(a[0], a[1], a[2]);
            case "eas_from_mach" -> AeroBasic.easFromMach(a[0], a[1]);
            case "eas_from_tas" -> AeroBasic.easFromTas(a[0], a[1]);
            case "eas_from_cas" -> AeroBasic.easFromCas(a[0], a[1]);
            case "dynamic_pressure" -> AeroBasic.dynamicPressure(a[0], a[1]);
            case "dynamic_pressure_from_tas" -> AeroBasic.dynamicPressureFromTas(a[0], a[1]);
            case "total_temperature" -> AeroBasic.totalTemperature(a[0], a[1], a[2]);
            case "sutherland_viscosity" -> AeroBasic.sutherlandViscosity(a[0], a[1], a[2], a[3]);
            case "reynolds_per_length" -> AeroBasic.reynoldsPerLength(a[0], a[1], a[2], a[3]);
            case "compressibility_ratio" -> AeroBasic.compressibilityRatio(a[0]);
            default -> throw new AssertionError("unknown function " + name);
        };
    }
}
