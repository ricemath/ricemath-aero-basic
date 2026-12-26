package com.ricemath.aerobasic;

import java.lang.reflect.*;
import java.nio.file.*;
import java.util.*;

/** Replays both precisions with the bounds and errors of the repository reference rows. */
public final class ReplayTest {
    private ReplayTest() {}

    /** Runs every reference row.
     * @param args unused
     * @throws Exception if a reference differs
     */
    public static void main(String[] args) throws Exception {
        int count = 0;
        for (boolean small : new boolean[] {false, true}) {
            Path file = Path.of("tests/fixtures/" + (small ? "cases_f32.tsv" : "cases.tsv"));
            for (String line : Files.readAllLines(file)) {
                if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
                String[] r = line.split("\t");
                try {
                    double[] result = evaluate(r, small);
                    BindingTest.check(r[5].equals("-"), "expected error " + line);
                    double y = result[Integer.parseInt(r[4])];
                    double o = Double.parseDouble(r[6]);
                    double bound = Double.parseDouble(r[8]) * (small ? Math.ulp(1.0f) : Math.ulp(1.0)) * Double.parseDouble(r[7]);
                    BindingTest.check(Math.abs(y - o) <= bound, "route O " + line + " actual=" + y);
                    if (!r[9].equals("-")) {
                        double x = Double.parseDouble(r[9]);
                        BindingTest.check(Math.abs(y - x) <= bound + Math.abs(x - o), "route X " + line);
                    }
                } catch (AeroBasicException e) {
                    String expected = r[5].split(":")[0].replace("InvalidInput", "INVALID_INPUT")
                        .replace("NotFinite", "NOT_FINITE").replace("Singular", "SINGULAR");
                    BindingTest.check(e.kind().name().equals(expected), "error " + line + " actual=" + e);
                }
                count++;
            }
        }
        for (String line : Files.readAllLines(Path.of("tests/fixtures/x38_boundary_layer.tsv"))) {
            if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
            String[] r = line.split("\t");
            double o = Double.parseDouble(r[3]);
            for (boolean small : new boolean[] {false, true}) {
                var input = new ArrayList<Object>();
                for (String value : r[2].split(",")) input.add(Double.parseDouble(value));
                double y = flatten(call(r[0], small, input))[0];
                BindingTest.check(Math.abs(y - o) <= (small ? 1e-4 : 1e-12) * Math.abs(o), "boundary layer " + line);
                count++;
            }
        }
        for (String file : new String[] {"naca5_reflexed", "naca6"}) {
            for (String line : Files.readAllLines(Path.of("tests/data/" + file + ".tsv"))) {
                if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
                String[] r = line.split("\t");
                for (boolean small : new boolean[] {false, true}) {
                    var input = new ArrayList<Object>();
                    String[] arguments = r[2].split(",");
                    for (int i = 0; i < arguments.length; i++) {
                        if (i == 0 && r[0].startsWith("naca5_reflex")) input.add(Integer.parseInt(arguments[i]));
                        else input.add(Double.parseDouble(arguments[i]));
                    }
                    boolean constants = r[0].equals("naca5_reflex_constants");
                    if (constants) input.add(new double[3]);
                    double[] values = flatten(call(r[0], small, input));
                    if (constants) values = flatten(input.get(input.size() - 1));
                    double want = Double.parseDouble(r[4]);
                    double bound = Double.parseDouble(r[5]) * (small ? Math.ulp(1.0f) : Math.ulp(1.0)) * Math.max(0.01, Math.abs(want));
                    BindingTest.check(Math.abs(values[Integer.parseInt(r[3])] - want) <= bound, "NACA family " + line);
                    count++;
                }
            }
        }
        for (String line : Files.readAllLines(Path.of("tests/data/naca6_thickness.tsv"))) {
            if (line.startsWith("#") || line.startsWith("function") || line.isBlank()) continue;
            String[] r = line.split("\t");
            String[] v = r[2].split(",");
            int family = Integer.parseInt(v[0]);
            double t = Double.parseDouble(v[1]) / 100, x = Double.parseDouble(v[2]) / 100;
            double want = Double.parseDouble(r[4]), tol = Double.parseDouble(r[5]) * 1e-5;
            BindingTest.check(Math.abs(AeroBasic.naca6Thickness(family, t, x).y() - want) <= tol, "naca6 thickness " + line);
            BindingTest.check(Math.abs(AeroBasic.naca6Thickness(family, (float) t, (float) x).y() - want) <= tol + 1e-6, "naca6 thickness f32 " + line);
            count++;
        }
        BindingTest.check(AeroBasic.naca6ThicknessMax(64) > 0.3, "naca6 thickness max");
        BindingTest.check(AeroBasic.naca6LeadingEdgeRadius(63, 0.09) > 0, "naca6 radius");
        BindingTest.check(AeroBasic.naca6Surface(64, 0.12, 1.0, 0.4, 0.5).yu() > 0, "naca6 surface");
        try {
            AeroBasic.naca6Thickness(62, 0.12, 0.5);
            throw new AssertionError("unknown 6-series family accepted");
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind().name().equals("INVALID_INPUT"), "invalid family error");
        }
        try {
            AeroBasic.naca5ReflexConstants(210);
            throw new AssertionError("unsupported reflexed designation accepted");
        } catch (AeroBasicException e) {
            BindingTest.check(e.kind().name().equals("INVALID_INPUT"), "invalid designation error");
        }
        System.out.println("ReplayTest: " + count + " reference rows PASS");
    }

    private static double[] evaluate(String[] r, boolean small) throws Exception {
        String name = r[0];
        double[] a = Arrays.stream(r[3].split(",")).mapToDouble(s -> s.equals("nan") ? Double.NaN : s.equals("inf") ? Double.POSITIVE_INFINITY : s.equals("-inf") ? Double.NEGATIVE_INFINITY : Double.parseDouble(s)).toArray();
        var input = new ArrayList<Object>();
        int n = r[1].contains(":") ? Integer.parseInt(r[1].split(":")[1]) : 0;
        int te = r[1].startsWith("closed") ? 1 : 0;
        switch (name) {
            case "solve_dense" -> {
                n = (int) ((Math.sqrt(1 + 4 * a.length) - 1) / 2);
                if (n * (n + 1) != a.length) n = 0;
                input.add(a); input.add(n);
            }
            case "hess_smith" -> {
                int nodes = (a.length - 1) / 2;
                input.add(Arrays.copyOfRange(a, 1, a.length)); input.add(a[0]);
                input.add(new double[nodes * (nodes + 1)]); input.add(new double[Math.max(0, nodes - 1)]);
            }
            case "naca4_nodes" -> {
                for (double v : a) input.add(v);
                input.add(te); input.add(new double[2 * (n + 1)]);
            }
            default -> {
                for (double v : a) input.add(v);
                if (Set.of("naca4_thickness", "naca4_surface", "naca4_thickness_max", "naca5_surface").contains(name)) input.add(te);
                if (Set.of("thin_naca4_fourier", "lifting_line", "vlm").contains(name)) input.add(n);
                if (Set.of("lifting_line", "vlm").contains(name)) input.add(new double[n * (n + 1)]);
            }
        }
        Object result = call(name, small, input);
        if (name.equals("naca4_nodes")) return flatten(input.get(input.size() - 1));
        double[] values = flatten(result);
        if (name.equals("hess_smith")) {
            double[] cp = flatten(input.get(3));
            double[] all = Arrays.copyOf(values, values.length + cp.length);
            System.arraycopy(cp, 0, all, values.length, cp.length);
            return all;
        }
        return values;
    }

    private static Object call(String name, boolean small, List<Object> input) throws Exception {
        Class<?>[] types = new Class<?>[input.size()];
        for (int i = 0; i < input.size(); i++) {
            Object v = input.get(i);
            if (v instanceof Double d) {
                if (small) { input.set(i, d.floatValue()); types[i] = float.class; }
                else types[i] = double.class;
            } else if (v instanceof double[] a) {
                if (small) {
                    float[] f = new float[a.length];
                    for (int j = 0; j < a.length; j++) f[j] = (float) a[j];
                    input.set(i, f); types[i] = float[].class;
                } else types[i] = double[].class;
            } else types[i] = int.class;
        }
        Method method = AeroBasic.class.getMethod(BindingTest.camel(name), types);
        try { return method.invoke(null, input.toArray()); }
        catch (InvocationTargetException e) {
            if (e.getCause() instanceof RuntimeException error) throw error;
            if (e.getCause() instanceof Error error) throw error;
            throw e;
        }
    }

    private static double[] flatten(Object value) throws ReflectiveOperationException {
        if (value == null) return new double[0];
        if (value instanceof double[] a) return a;
        if (value instanceof float[] a) {
            double[] d = new double[a.length];
            for (int i = 0; i < a.length; i++) d[i] = a[i];
            return d;
        }
        if (value instanceof Number n) return new double[] {n.doubleValue()};
        var fields = value.getClass().getRecordComponents();
        double[] result = new double[fields.length];
        for (int i = 0; i < fields.length; i++) result[i] = ((Number) fields[i].getAccessor().invoke(value)).doubleValue();
        return result;
    }
}
