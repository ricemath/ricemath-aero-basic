package com.ricemath.aerobasic;

import java.nio.file.Files;
import java.nio.file.Path;
import java.lang.reflect.Method;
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
                && (!small || Arrays.stream(m.getParameterTypes()).anyMatch(t -> t == float.class || t == float[].class)));
            check(found, "missing header function: " + c);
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
        System.out.println("BindingTest: " + count + " header functions, errors, 4 threads PASS");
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
