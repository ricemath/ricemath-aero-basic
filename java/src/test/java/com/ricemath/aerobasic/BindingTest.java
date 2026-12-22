package com.ricemath.aerobasic;

import java.nio.file.Files;
import java.nio.file.Path;
import java.lang.reflect.Modifier;
import java.util.Arrays;
import java.util.concurrent.Executors;
import java.util.regex.Pattern;

/** Checks header coverage, errors and concurrent calls without external packages. */
public final class BindingTest {
    private BindingTest() {}

    /** Runs the binding checks.
     * @param args unused
     * @throws Exception when a check fails
     */
    public static void main(String[] args) throws Exception {
        var header = Files.readString(Path.of("capi/include/ricemath_aerobasic.h"));
        var matcher = Pattern.compile("rm_aerobasic_(\\w+)\\(([^;]*)\\);").matcher(header);
        int count = 0;
        while (matcher.find()) {
            String c = matcher.group(1);
            boolean small = c.endsWith("_f32");
            String name = camel(small ? c.substring(0, c.length() - 4) : c);
            boolean found = Arrays.stream(AeroBasic.class.getDeclaredMethods()).anyMatch(m ->
                Modifier.isPublic(m.getModifiers()) && m.getName().equals(name)
                && (SetHolder.UTILITY.contains(name) || Arrays.stream(m.getParameterTypes()).anyMatch(t ->
                    small ? t == float.class || t == float[].class : t == double.class || t == double[].class)));
            check(found, "missing header function: " + c);
            check(Files.readString(Path.of("java/README.md")).contains(name), "missing user function " + c);
            count++;
        }
        check(count > 50, "empty header coverage");
        try {
            AeroBasic.naca4Thickness(-1.0, 0.5, 0);
            throw new AssertionError("invalid input succeeded");
        } catch (AeroBasicException e) {
            check(e.kind() == AeroBasicException.Kind.INVALID_INPUT, "wrong error kind");
            check(e.field().equals("t") && !e.reason().isEmpty(), "missing error text");
            check(e.getMessage().contains("INVALID_INPUT") && e.getMessage().contains("t"), "missing error message");
        }
        check(AeroBasic.naca4Thickness(0.12, 0.5, 0) > 0, "call after error");
        check(AeroBasic.errorKind(257) == AeroBasicException.Kind.INVALID_INPUT, "packed kind");
        check(AeroBasic.errorKindName(257).equals("invalid_input"), "kind name");
        check(!AeroBasic.version().isBlank(), "version");
        double[] work = {};
        try {
            AeroBasic.liftingLine(8.0, 0.5, 0.1, 0.0, 6.0, 4, work);
            throw new AssertionError("short work accepted");
        } catch (AeroBasicException e) {
            check(e.field().equals("work"), "work field");
            check(e.set() == 0 && e.expected() == 0 && e.found() == 0 && e.index() == 0
                && e.expectedValue() == 0 && e.foundValue() == 0, "unset numeric detail");
        }
        double[] bad = {1, 2, 3, 2, 4, 6};
        double[] before = bad.clone();
        try {
            AeroBasic.solveDense(bad, 2);
            throw new AssertionError("singular accepted");
        } catch (AeroBasicException e) {
            check(e.kind() == AeroBasicException.Kind.SINGULAR, "singular kind");
            check(Arrays.equals(bad, before), "failure changed Java input");
        }

        try (var pool = Executors.newFixedThreadPool(4)) {
            var jobs = new java.util.ArrayList<java.util.concurrent.Callable<Void>>();
            for (int thread = 0; thread < 4; thread++) jobs.add(() -> {
                for (int i = 0; i < 100; i++) {
                    check(AeroBasic.naca4Thickness(0.12, 0.5, 0) > 0, "thread f64");
                    check(AeroBasic.naca4Thickness(0.12f, 0.5f, 0) > 0, "thread f32");
                }
                return null;
            });
            for (var result : pool.invokeAll(jobs)) result.get();
        }
        generalWingReferences();
        System.out.println("BindingTest: " + count + " header functions, errors, 4 threads PASS");
    }

    private static final class SetHolder {
        static final java.util.Set<String> UTILITY = java.util.Set.of("errorKind", "errorKindName", "version");
    }

    static String camel(String name) {
        var parts = name.split("_");
        var result = new StringBuilder(parts[0]);
        for (int i = 1; i < parts.length; i++) result.append(Character.toUpperCase(parts[i].charAt(0))).append(parts[i].substring(1));
        return result.toString();
    }

    static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static void generalWingReferences() throws Exception {
        {
            int count = 0;
            for (String line : Files.readAllLines(Path.of("tests/data/lifting_line_general.tsv"))) {
                if (line.startsWith("#") || line.startsWith("function")) continue;
                String[] f = line.split("\t");
                String[] raw = f[3].split(",");
                double[] a = new double[raw.length];
                for (int i = 0; i < a.length; i++) a[i] = Double.parseDouble(raw[i]);
                double[] alpha = Arrays.copyOfRange(a, 4, a.length);
                double[] work = new double[alpha.length * (alpha.length + 1)];
                AeroBasic.GeneralWing result;
                if (f[0].equals("lifting_line_general"))
                    result = AeroBasic.liftingLineGeneral(a[0], a[1], alpha, a[2], work);
                else result = AeroBasic.liftingLineNonlinear(a[0], a[1], alpha,
                    (j, angle) -> a[2] * angle / (1 + a[3] * angle * angle),
                    0.025, Math.ulp(1.0) * 0.5, 20000, work);
                double[] values = {result.cl(), result.cdi(), result.moment()};
                double oracle = Double.parseDouble(f[5]);
                double bound = Double.parseDouble(f[7]) * Math.ulp(1.0) * Math.max(0.01, Math.abs(oracle));
                check(Math.abs(values[Integer.parseInt(f[4])] - oracle) <= bound, line);
                count++;
            }
            check(count == 63, "lifting-line reference count");
            for (String line : Files.readAllLines(Path.of("tests/data/vlm_general.tsv"))) {
                if (line.startsWith("#") || line.startsWith("function")) continue;
                String[] f = line.split("\t");
                if (false && f[1].equals("converge_16")) continue;
                String[] a = f[2].split(",");
                int strips = Integer.parseInt(a[5]), rows = Integer.parseInt(a[6]);
                String[] raw = a[10].equals("-") ? new String[0] : a[10].split(";");
                double[] slopes = new double[raw.length];
                for (int i = 0; i < raw.length; i++) slopes[i] = Double.parseDouble(raw[i]);
                var result = AeroBasic.vlmGeneral(
                    Double.parseDouble(a[0]), Double.parseDouble(a[1]),
                    Double.parseDouble(a[2]), Double.parseDouble(a[3]),
                    strips, rows, a[7].equals("cosine") ? 1 : 0,
                    Double.parseDouble(a[4]), slopes,
                    Double.parseDouble(a[8]), Double.parseDouble(a[9]),
                    new double[strips * rows * (strips * rows + 1)]);
                double[] values = {result.cl(), result.cdi(), result.moment()};
                double oracle = Double.parseDouble(f[4]);
                check(Math.abs(values[Integer.parseInt(f[3])] - oracle)
                    < 1e-10 * Math.max(1e-3, Math.abs(oracle)), line);
            }
            try {
                AeroBasic.liftingLineGeneral(0, 1, new double[]{0.1}, 6, new double[2]);
                throw new AssertionError("invalid wing");
            } catch (AeroBasicException e) { check(e.field().equals("aspect_ratio"), "wing field"); }
            try {
                AeroBasic.vlmGeneral(8, 1, 0, 0.1, 2, 1, 9, 0, new double[0], 0, 0, new double[6]);
                throw new AssertionError("invalid spacing");
            } catch (AeroBasicException e) { check(e.field().equals("spacing"), "spacing field"); }
            var original = new IllegalStateException("curve");
            try {
                AeroBasic.liftingLineNonlinear(8, 1, new double[]{0.1},
                    (j, angle) -> { throw original; }, 0.025, 1e-6, 100, new double[2]);
                throw new AssertionError("callback exception lost");
            } catch (IllegalStateException e) { check(e == original, "callback identity"); }
            try {
                AeroBasic.liftingLineNonlinear(8, 1, new double[]{0.1},
                    (j, angle) -> angle, 0, 1e-6, 100, new double[2]);
                throw new AssertionError("invalid damping");
            } catch (AeroBasicException e) { check(e.field().equals("damping"), "damping field"); }
        }
        {
            int count = 0;
            for (String line : Files.readAllLines(Path.of("tests/data/lifting_line_general.tsv"))) {
                if (line.startsWith("#") || line.startsWith("function")) continue;
                String[] f = line.split("\t");
                String[] raw = f[3].split(",");
                float[] a = new float[raw.length];
                for (int i = 0; i < a.length; i++) a[i] = Float.parseFloat(raw[i]);
                float[] alpha = Arrays.copyOfRange(a, 4, a.length);
                float[] work = new float[alpha.length * (alpha.length + 1)];
                AeroBasic.GeneralWingF result;
                if (f[0].equals("lifting_line_general"))
                    result = AeroBasic.liftingLineGeneral(a[0], a[1], alpha, a[2], work);
                else result = AeroBasic.liftingLineNonlinear(a[0], a[1], alpha,
                    (j, angle) -> a[2] * angle / (1f + a[3] * angle * angle),
                    0.025f, Math.ulp(1.0f) * 0.5f, 20000, work);
                double[] values = {result.cl(), result.cdi(), result.moment()};
                double oracle = Double.parseDouble(f[5]);
                double bound = Double.parseDouble(f[7]) * Math.ulp(1.0f) * Math.max(0.01, Math.abs(oracle));
                check(Math.abs(values[Integer.parseInt(f[4])] - oracle) <= bound, line);
                count++;
            }
            check(count == 63, "lifting-line reference count");
            for (String line : Files.readAllLines(Path.of("tests/data/vlm_general.tsv"))) {
                if (line.startsWith("#") || line.startsWith("function")) continue;
                String[] f = line.split("\t");
                if (true && f[1].equals("converge_16")) continue;
                String[] a = f[2].split(",");
                int strips = Integer.parseInt(a[5]), rows = Integer.parseInt(a[6]);
                String[] raw = a[10].equals("-") ? new String[0] : a[10].split(";");
                float[] slopes = new float[raw.length];
                for (int i = 0; i < raw.length; i++) slopes[i] = Float.parseFloat(raw[i]);
                var result = AeroBasic.vlmGeneral(
                    Float.parseFloat(a[0]), Float.parseFloat(a[1]),
                    Float.parseFloat(a[2]), Float.parseFloat(a[3]),
                    strips, rows, a[7].equals("cosine") ? 1 : 0,
                    Float.parseFloat(a[4]), slopes,
                    Float.parseFloat(a[8]), Float.parseFloat(a[9]),
                    new float[strips * rows * (strips * rows + 1)]);
                double[] values = {result.cl(), result.cdi(), result.moment()};
                double oracle = Double.parseDouble(f[4]);
                check(Math.abs(values[Integer.parseInt(f[3])] - oracle)
                    < 2e-3 * Math.max(1e-3, Math.abs(oracle)), line);
            }
            try {
                AeroBasic.liftingLineGeneral(0f, 1f, new float[]{0.1f}, 6f, new float[2]);
                throw new AssertionError("invalid wing");
            } catch (AeroBasicException e) { check(e.field().equals("aspect_ratio"), "wing field"); }
            try {
                AeroBasic.vlmGeneral(8f, 1f, 0f, 0.1f, 2, 1, 9, 0f, new float[0], 0f, 0f, new float[6]);
                throw new AssertionError("invalid spacing");
            } catch (AeroBasicException e) { check(e.field().equals("spacing"), "spacing field"); }
            var original = new IllegalStateException("curve");
            try {
                AeroBasic.liftingLineNonlinear(8f, 1f, new float[]{0.1f},
                    (j, angle) -> { throw original; }, 0.025f, 1e-6f, 100, new float[2]);
                throw new AssertionError("callback exception lost");
            } catch (IllegalStateException e) { check(e == original, "callback identity"); }
            try {
                AeroBasic.liftingLineNonlinear(8f, 1f, new float[]{0.1f},
                    (j, angle) -> angle, 0f, 1e-6f, 100, new float[2]);
                throw new AssertionError("invalid damping");
            } catch (AeroBasicException e) { check(e.field().equals("damping"), "damping field"); }
        }
    }
}
