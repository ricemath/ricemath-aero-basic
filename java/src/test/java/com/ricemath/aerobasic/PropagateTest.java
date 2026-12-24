package com.ricemath.aerobasic;

import java.nio.file.*;
import java.util.*;
import java.util.logging.*;

/** Checks the Measured overloads and the Propagate methods against the C propagation and the reference rows. */
public final class PropagateTest {
    private PropagateTest() {}

    private static double[] list(String s) {
        return Arrays.stream(s.split(",")).mapToDouble(Double::parseDouble).toArray();
    }

    private static Measured[] measured(double[] v, double[] s) {
        var m = new Measured[v.length];
        for (int i = 0; i < v.length; i++) m[i] = new Measured(v[i], s[i]);
        return m;
    }

    private static UncertainResult run(String name, double[] v, double[] s, double[] r, boolean overload) {
        Measured[] m = measured(v, s);
        return switch (name) {
            case "thwaites_l_cb" -> overload ? AeroBasic.thwaitesLCb(m[0]) : AeroBasic.thwaitesLCbPropagate(v, s, r);
            case "thwaites_h_cb" -> overload ? AeroBasic.thwaitesHCb(m[0]) : AeroBasic.thwaitesHCbPropagate(v, s, r);
            case "kp_delta_star_ratio" -> overload ? AeroBasic.kpDeltaStarRatio(m[0]) : AeroBasic.kpDeltaStarRatioPropagate(v, s, r);
            case "kp_theta_ratio" -> overload ? AeroBasic.kpThetaRatio(m[0]) : AeroBasic.kpThetaRatioPropagate(v, s, r);
            case "kp_wall_shear_parameter" -> overload ? AeroBasic.kpWallShearParameter(m[0]) : AeroBasic.kpWallShearParameterPropagate(v, s, r);
            case "head_h1_cb" -> overload ? AeroBasic.headH1Cb(m[0]) : AeroBasic.headH1CbPropagate(v, s, r);
            case "head_entrainment_f_cb" -> overload ? AeroBasic.headEntrainmentFCb(m[0]) : AeroBasic.headEntrainmentFCbPropagate(v, s, r);
            case "ludwieg_tillmann_cf" -> overload ? AeroBasic.ludwiegTillmannCf(m[0], m[1]) : AeroBasic.ludwiegTillmannCfPropagate(v, s, r);
            case "thwaites_lambda" -> overload ? AeroBasic.thwaitesLambda(m[0], m[1], m[2]) : AeroBasic.thwaitesLambdaPropagate(v, s, r);
            case "naca6_mean_line_g_h" -> overload ? AeroBasic.naca6MeanLineGH(m[0]) : AeroBasic.naca6MeanLineGHPropagate(v, s, r);
            case "naca6_mean_line" -> overload ? AeroBasic.naca6MeanLine(m[0], m[1], m[2]) : AeroBasic.naca6MeanLinePropagate(v, s, r);
            case "thin_naca4" -> overload ? AeroBasic.thinNaca4(m[0], m[1], m[2]) : AeroBasic.thinNaca4Propagate(v, s, r);
            default -> {
                int n = Integer.parseInt(name.substring(name.indexOf(':') + 1));
                yield overload ? AeroBasic.thinNaca4Fourier(m[0], m[1], n) : AeroBasic.thinNaca4FourierPropagate(v, s, r, n);
            }
        };
    }

    private static void agree(double got, double want, String what) {
        BindingTest.check(Math.abs(got - want) <= 1e-9 * Math.max(Math.abs(want), 1e-12), what + ": " + got + " vs " + want);
    }

    private static final class Count extends Handler {
        int warnings;
        @Override public void publish(LogRecord r) { if (r.getLevel() == Level.WARNING) warnings++; }
        @Override public void flush() { /* nothing is buffered */ }
        @Override public void close() { /* nothing is held */ }
    }

    /** Runs the checks.
     * @param args unused
     * @throws Exception if a file cannot be read
     */
    public static void main(String[] args) throws Exception {
        Logger log = Logger.getLogger("com.ricemath.aerobasic");
        var count = new Count();
        log.addHandler(count);
        int rows = 0;
        for (String line : Files.readAllLines(Path.of("tests/data/uncertain_reference.tsv"))) {
            if (line.isBlank()) continue;
            String[] c = line.split("\t");
            int k = Integer.parseInt(c[1]);
            double[] v = list(c[2]);
            double[] s = list(c[3]);
            double[] g = list(c[4]);
            for (boolean overload : new boolean[] {false, true}) {
                var o = run(c[0], v, s, null, overload).output(k);
                agree(o.stdDev(), Double.parseDouble(c[5]), c[0] + " stdDev");
                for (int i = 0; i < g.length; i++) agree(o.gradient()[i], g[i], c[0] + " gradient " + i);
            }
            rows++;
        }
        BindingTest.check(rows == 43, "all reference rows replayed");

        // Exact inputs, identity default and correlated variance.
        double[] v = {0.4, 5.0e5};
        double[] s = {0.02, 1.0e4};
        double[] identity = {1.0, 0.0, 0.0, 1.0};
        var plain = AeroBasic.ludwiegTillmannCfPropagate(v, s, null).output(0);
        var same = AeroBasic.ludwiegTillmannCfPropagate(v, s, identity).output(0);
        BindingTest.check(plain.equals(same), "omitted correlation is identity");
        double[] g = plain.gradient();
        agree(plain.stdDev(), Math.hypot(g[0] * s[0], g[1] * s[1]), "independent variance");
        double r = 0.6;
        double[] corr = {1.0, r, r, 1.0};
        var tied = AeroBasic.ludwiegTillmannCfPropagate(v, s, corr).output(0);
        double var = g[0] * g[0] * s[0] * s[0] + g[1] * g[1] * s[1] * s[1] + 2 * g[0] * g[1] * s[0] * s[1] * r;
        agree(tied.stdDev(), Math.sqrt(var), "correlated variance");
        var exact = AeroBasic.ludwiegTillmannCf(Measured.exact(0.4), Measured.exact(5.0e5)).output(0);
        BindingTest.check(exact.stdDev() == 0.0, "all exact inputs give zero stdDev");
        var half = AeroBasic.ludwiegTillmannCf(new Measured(0.4, 0.02), Measured.exact(5.0e5)).output(0);
        agree(half.stdDev(), Math.abs(g[0]) * s[0], "an exact input adds no variance");

        // The nominal value is the plain result, bit for bit.
        BindingTest.check(Double.doubleToLongBits(plain.value()) == Double.doubleToLongBits(AeroBasic.ludwiegTillmannCf(0.4, 5.0e5)), "plain bits");
        BindingTest.check(Double.doubleToLongBits(AeroBasic.thwaitesLCb(new Measured(0.05, 0.001)).output(0).value())
            == Double.doubleToLongBits(AeroBasic.thwaitesLCb(0.05)), "plain bits, one input");
        BindingTest.check(AeroBasic.thwaitesLCb(0.05f) == AeroBasic.thwaitesLCb(0.05f), "float overload still resolves");
        var s4 = AeroBasic.naca4SurfacePropagate(new double[] {0.02, 0.4, 0.12, 0.5}, new double[] {0, 0, 0, 0}, null, 0);
        var p4 = AeroBasic.naca4Surface(0.02, 0.4, 0.12, 0.5, 0);
        BindingTest.check(s4.output(0).value() == p4.xu() && s4.output(3).value() == p4.yl(), "surface nominal bits");
        BindingTest.check(AeroBasic.naca5ReflexCamber(210, Measured.exact(0.3), Measured.exact(0.4)).outputs().size() == 2, "designation overload");

        // Failures.
        expect(() -> AeroBasic.thwaitesLCb(Measured.exact(100.0)), AeroBasicException.Kind.INVALID_INPUT);
        expect(() -> AeroBasic.ludwiegTillmannCfPropagate(v, s, new double[] {1.0, 2.0, 2.0, 1.0}), AeroBasicException.Kind.BAD_CORRELATION);
        expect(() -> AeroBasic.ludwiegTillmannCfPropagate(v, new double[] {-1.0, 0.0}, null), AeroBasicException.Kind.BAD_STD_DEV);
        try {
            AeroBasic.ludwiegTillmannCfPropagate(v, s, new double[] {1.0});
            throw new AssertionError("short matrix accepted");
        } catch (IllegalArgumentException e) {
            BindingTest.check(e.getMessage().contains("correlation"), "matrix size message");
        }

        // A two-standard-deviation interval that leaves the range warns once.
        count.warnings = 0;
        var near = AeroBasic.thwaitesLCb(new Measured(-0.085, 0.01));
        BindingTest.check(near.warnings().size() == 1 && near.warnings().get(0).kind().equals("near_limit"), "near_limit warning");
        BindingTest.check(near.toString().contains("near_limit"), "near_limit toString");
        BindingTest.check(count.warnings == 1, "one logger warning, got " + count.warnings);
        count.warnings = 0;
        AeroBasic.thwaitesLCb(new Measured(0.05, 0.001));
        BindingTest.check(count.warnings == 0, "no warning for a clear input");

        // A seam of the camber line: the result is either full or reports the reason.
        var seam = AeroBasic.naca4Camber(new Measured(0.02, 0.001), new Measured(0.4, 0.01), new Measured(0.4, 0.01));
        for (var o : seam.outputs()) {
            if (o.isAvailable()) BindingTest.check(o.gradient().length == 3 && o.stdDev() >= 0.0, "seam output");
            else expect(o::stdDev, AeroBasicException.Kind.UNAVAILABLE);
        }
        log.removeHandler(count);
        System.out.println("PropagateTest ok");
    }

    private static void expect(Runnable call, AeroBasicException.Kind kind) {
        try {
            call.run();
            throw new AssertionError("no error, wanted " + kind);
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind() == kind && !e.reason().isEmpty(), "kind " + e.kind() + " wanted " + kind);
        }
    }
}
