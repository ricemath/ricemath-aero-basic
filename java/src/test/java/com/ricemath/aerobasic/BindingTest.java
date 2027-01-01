package com.ricemath.aerobasic;

import java.nio.file.Files;
import java.nio.file.Path;
import java.lang.reflect.Modifier;
import java.util.Arrays;
import java.util.Set;
import java.util.concurrent.Executors;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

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
        Set<String> names = matcher.results().map(m -> m.group(1)).collect(Collectors.toSet());
        check(deferredNumberForm("naca4_thickness_ratio", names), "ratio form classification");
        check(deferredNumberForm("naca4_thickness_i64", names), "integer form classification");
        check(!deferredNumberForm("naca4_thickness_f32", names), "float form must be covered");
        check(!deferredNumberForm("compressibility_ratio", names), "plain ratio name must be covered");
        check(!deferredNumberForm("unknown_i64", names), "orphan form must be covered");
        var page = Files.readString(Path.of("java/README.md"));
        check(page.contains("`_ratio` and `_i64`")
            && page.contains("the forms of this language come with its own task"),
            "missing deferred number form reason");
        matcher.reset();
        int count = 0;
        int deferred = 0;
        while (matcher.find()) {
            String c = matcher.group(1);
            if (deferredNumberForm(c, names)) {
                deferred++;
                continue;
            }
            boolean small = c.endsWith("_f32");
            String name = camel(small ? c.substring(0, c.length() - 4) : c);
            boolean found = Arrays.stream(AeroBasic.class.getDeclaredMethods()).anyMatch(m ->
                Modifier.isPublic(m.getModifiers()) && m.getName().equals(name)
                && (SetHolder.UTILITY.contains(name) || Arrays.stream(m.getParameterTypes()).anyMatch(t ->
                    small ? t == float.class || t == float[].class : t == double.class || t == double[].class)));
            check(found, "missing header function: " + c);
            check(page.contains(name), "missing user function " + c);
            count++;
        }
        check(count > 50, "empty header coverage");
        // Both Java exceptions and Errors must return through Java after the C call.
        try {
            AeroBasic.vlmGeneral(6.0, 1.0, 0.0, 0.1, 6, 1, AeroBasic.Spacing.EQUAL,
                0.0, new double[0], new double[0], new double[42]);
            throw new AssertionError("short moment reference accepted");
        } catch (IllegalArgumentException error) {
            check(error.getMessage().contains("momentRef"), "moment reference error");
        }
        try {
            AeroBasic.vlmGeneral(6.0f, 1.0f, 0.0f, 0.1f, 6, 1, AeroBasic.Spacing.EQUAL,
                0.0f, new float[0], new float[1], new float[42]);
            throw new AssertionError("short float moment reference accepted");
        } catch (IllegalArgumentException error) {
            check(error.getMessage().contains("momentRef"), "float moment reference error");
        }
        var callbackFailure = new AssertionError("section callback failed");
        try {
            AeroBasic.liftingLineNonlinear(8.0, 0.4, new double[] {0.1},
                (station, angle) -> { throw callbackFailure; }, 0.1, 1e-6, 10, new double[2]);
            throw new AssertionError("callback error was lost");
        } catch (AssertionError error) {
            check(error == callbackFailure, "callback Error identity");
        }
        var callbackException = new IllegalArgumentException("section callback failed");
        try {
            AeroBasic.liftingLineNonlinear(8.0f, 0.4f, new float[] {0.1f},
                (station, angle) -> { throw callbackException; }, 0.1f, 1e-6f, 10, new float[2]);
            throw new AssertionError("callback exception was lost");
        } catch (IllegalArgumentException error) {
            check(error == callbackException, "callback exception identity");
        }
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
        System.out.println("BindingTest: " + count + " header functions, " + deferred
            + " deferred number forms, errors, 4 threads PASS");
    }

    private static boolean deferredNumberForm(String name, Set<String> names) {
        // The forms of this language come with its own task; require a plain C function.
        for (String ending : new String[] {"_ratio", "_i64"}) {
            if (name.endsWith(ending) && names.contains(name.substring(0, name.length() - ending.length()))) {
                return true;
            }
        }
        return false;
    }

    private static final class SetHolder {
        static final java.util.Set<String> UTILITY = java.util.Set.of("errorKind", "errorKindName", "version", "naca6ThicknessMax");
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
}
