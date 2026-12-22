package com.ricemath.aerobasic;

import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;
import java.lang.invoke.MethodHandles;
import java.lang.invoke.MethodType;
import java.nio.file.*;
import java.io.IOException;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import static java.lang.foreign.ValueLayout.*;

/** Incompressible aerodynamics through the C library; angles are radians and airfoil lengths are chord fractions. */
public final class AeroBasic {
    private AeroBasic() {}
    private static final Linker LINKER = Linker.nativeLinker();
    private static final SymbolLookup LIBRARY = load();
    private static final Map<String, MethodHandle> HANDLES = new ConcurrentHashMap<>();

    private static SymbolLookup load() {
        String file = System.mapLibraryName("ricemath_aero_basic_capi");
        String property = System.getProperty("ricemath.aero-basic.lib");
        String environment = System.getenv("RICEMATH_AERO_BASIC_LIB");
        var failures = new ArrayList<Throwable>();
        for (String candidate : new String[] {property, environment}) {
            if (candidate == null || candidate.isBlank()) continue;
            try {
                System.load(Path.of(candidate).toAbsolutePath().toString());
                return SymbolLookup.loaderLookup();
            } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); }
        }
        try (var input = AeroBasic.class.getResourceAsStream("/com/ricemath/aerobasic/native/" + file)) {
            if (input != null) {
                Path dir = Files.createTempDirectory("ricemath-aerobasic-");
                Path path = dir.resolve(file);
                dir.toFile().deleteOnExit();
                path.toFile().deleteOnExit();
                Files.copy(input, path);
                System.load(path.toAbsolutePath().toString());
                return SymbolLookup.loaderLookup();
            }
        } catch (IOException | UnsatisfiedLinkError | RuntimeException e) { failures.add(e); }
        try {
            System.loadLibrary("ricemath_aero_basic_capi");
            return SymbolLookup.loaderLookup();
        } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); }
        var error = new UnsatisfiedLinkError("Cannot load " + file
            + "; set -Dricemath.aero-basic.lib=/path/to/" + file
            + " or RICEMATH_AERO_BASIC_LIB, pack the native resource, or use java.library.path");
        failures.forEach(error::addSuppressed);
        throw error;
    }

    private static MemoryLayout layout(Object value) {
        if (value instanceof Double) return JAVA_DOUBLE;
        if (value instanceof Float) return JAVA_FLOAT;
        if (value instanceof Long) return LINKER.canonicalLayouts().get("size_t");
        if (value instanceof Integer) return JAVA_INT;
        if (value instanceof MemorySegment) return ADDRESS;
        throw new IllegalArgumentException("Unsupported native argument");
    }

    // Required FFM boundary; signatures follow the repository C header.
    @SuppressWarnings("restricted")
    private static Object invoke(String name, MemoryLayout result, Object... args) {
        MethodHandle handle = HANDLES.computeIfAbsent(name, key -> LINKER.downcallHandle(
            LIBRARY.find("rm_aerobasic_" + key).orElseThrow(() -> new UnsatisfiedLinkError(key)),
            FunctionDescriptor.of(result, Arrays.stream(args).map(AeroBasic::layout).toArray(MemoryLayout[]::new))));
        // size_t follows the platform C ABI, including 32-bit targets.
        Object[] nativeArgs = args.clone();
        for (int i = 0; i < args.length; i++) {
            if (args[i] instanceof Long value && layout(value).byteSize() == 4) nativeArgs[i] = Math.toIntExact(value);
        }
        try { return handle.invokeWithArguments(nativeArgs); }
        catch (RuntimeException | Error e) { throw e; }
        catch (Throwable e) { throw new IllegalStateException("Native call failed: " + name, e); }
    }

    private static final class Call implements AutoCloseable {
        final Arena arena = Arena.ofConfined();
        final MemorySegment detail = arena.allocate(208, 8);
        final List<Runnable> copies = new ArrayList<>();
        MemorySegment array(double[] values) {
            Objects.requireNonNull(values);
            MemorySegment s = arena.allocate(Math.max(1L, values.length) * 8, 8);
            MemorySegment.copy(values, 0, s, JAVA_DOUBLE, 0, values.length);
            copies.add(() -> MemorySegment.copy(s, JAVA_DOUBLE, 0, values, 0, values.length));
            return s;
        }
        MemorySegment array(float[] values) {
            Objects.requireNonNull(values);
            MemorySegment s = arena.allocate(Math.max(1L, values.length) * 4, 4);
            MemorySegment.copy(values, 0, s, JAVA_FLOAT, 0, values.length);
            copies.add(() -> MemorySegment.copy(s, JAVA_FLOAT, 0, values, 0, values.length));
            return s;
        }
        void run(String name, Object... values) {
            var args = new ArrayList<>(Arrays.asList(values));
            args.add(detail);
            int status = (Integer) invoke(name, JAVA_INT, args.toArray());
            if (status != 0) throw AeroBasicException.from(status, detail);
            copies.forEach(Runnable::run);
        }
        public void close() { arena.close(); }
    }
    /** Result values in the order of the C output.
     * @param yc the yc component
     * @param slope the slope component
     */
    public record Camber(double yc, double slope) {}
    /** Result values in the order of the C output.
     * @param yc the yc component
     * @param slope the slope component
     */
    public record CamberF(float yc, float slope) {}
    /** Result values in the order of the C output.
     * @param xu the xu component
     * @param yu the yu component
     * @param xl the xl component
     * @param yl the yl component
     */
    public record Surface(double xu, double yu, double xl, double yl) {}
    /** Result values in the order of the C output.
     * @param xu the xu component
     * @param yu the yu component
     * @param xl the xl component
     * @param yl the yl component
     */
    public record SurfaceF(float xu, float yu, float xl, float yl) {}
    /** Result values in the order of the C output.
     * @param x the x component
     * @param value the value component
     */
    public record ThicknessMax(double x, double value) {}
    /** Result values in the order of the C output.
     * @param x the x component
     * @param value the value component
     */
    public record ThicknessMaxF(float x, float value) {}
    /** Result values in the order of the C output.
     * @param x the x component
     * @param y the y component
     */
    public record Point(double x, double y) {}
    /** Result values in the order of the C output.
     * @param x the x component
     * @param y the y component
     */
    public record PointF(float x, float y) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param chord the chord component
     * @param gamma the gamma component
     */
    public record JoukowskiLift(double cl, double chord, double gamma) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param chord the chord component
     * @param gamma the gamma component
     */
    public record JoukowskiLiftF(float cl, float chord, float gamma) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param cdi the cdi component
     * @param e the e component
     */
    public record LiftingLine(double cl, double cdi, double e) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param cdi the cdi component
     * @param e the e component
     */
    public record LiftingLineF(float cl, float cdi, float e) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param cdi the cdi component
     */
    public record WingLift(double cl, double cdi) {}
    /** Result values in the order of the C output.
     * @param cl the cl component
     * @param cdi the cdi component
     */
    public record WingLiftF(float cl, float cdi) {}
    /** Result values in the order of the C output.
     * @param m the m component
     * @param k1 the k1 component
     */
    public record Naca5Constants(double m, double k1) {}
    /** Result values in the order of the C output.
     * @param m the m component
     * @param k1 the k1 component
     */
    public record Naca5ConstantsF(float m, float k1) {}
    /** Result values in the order of the C output.
     * @param clCirculation the clCirculation component
     * @param clPressure the clPressure component
     * @param cmOrigin the cmOrigin component
     */
    public record Panel(double clCirculation, double clPressure, double cmOrigin) {}
    /** Result values in the order of the C output.
     * @param clCirculation the clCirculation component
     * @param clPressure the clPressure component
     * @param cmOrigin the cmOrigin component
     */
    public record PanelF(float clCirculation, float clPressure, float cmOrigin) {}
    /** Result values in the order of the C output.
     * @param alphaL0 the alphaL0 component
     * @param cl the cl component
     * @param cmLe the cmLe component
     * @param cmC4 the cmC4 component
     */
    public record ThinAirfoil(double alphaL0, double cl, double cmLe, double cmC4) {}
    /** Result values in the order of the C output.
     * @param alphaL0 the alphaL0 component
     * @param cl the cl component
     * @param cmLe the cmLe component
     * @param cmC4 the cmC4 component
     */
    public record ThinAirfoilF(float alphaL0, float cl, float cmLe, float cmC4) {}
    /** Calls the C solve_dense function. See the user page for units and input ranges.
     * @param a mutable flat array in C order
     * @param n the C n argument
     * @return the computed result
     */
    public static double[] solveDense(double[] a, int n) {
        if (n < 0 || n > a.length) throw new IllegalArgumentException("n exceeds array capacity");
        try (var c = new Call()) {
            double[] out = new double[Math.max(1, n)];
            c.run("solve_dense", c.array(a), (long) (a.length), (long) n, c.array(out));
            return Arrays.copyOf(out, n);
        }
    }
    /** Calls the C solve_dense function. See the user page for units and input ranges.
     * @param a mutable flat array in C order
     * @param n the C n argument
     * @return the computed result
     */
    public static float[] solveDense(float[] a, int n) {
        if (n < 0 || n > a.length) throw new IllegalArgumentException("n exceeds array capacity");
        try (var c = new Call()) {
            float[] out = new float[Math.max(1, n)];
            c.run("solve_dense_f32", c.array(a), (long) (a.length), (long) n, c.array(out));
            return Arrays.copyOf(out, n);
        }
    }
    /** Calls the C naca4_thickness function. See the user page for units and input ranges.
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static double naca4Thickness(double t, double x, int te) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("naca4_thickness", t, x, te, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca4_thickness function. See the user page for units and input ranges.
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static float naca4Thickness(float t, float x, int te) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("naca4_thickness_f32", t, x, te, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca4_camber function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Camber naca4Camber(double m, double p, double x) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca4_camber", m, p, x, c.array(out));
            return new Camber(out[0], out[1]);
        }
    }
    /** Calls the C naca4_camber function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param x the C x argument
     * @return the computed result
     */
    public static CamberF naca4Camber(float m, float p, float x) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca4_camber_f32", m, p, x, c.array(out));
            return new CamberF(out[0], out[1]);
        }
    }
    /** Calls the C naca4_surface function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static Surface naca4Surface(double m, double p, double t, double x, int te) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("naca4_surface", m, p, t, x, te, c.array(out));
            return new Surface(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca4_surface function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static SurfaceF naca4Surface(float m, float p, float t, float x, int te) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("naca4_surface_f32", m, p, t, x, te, c.array(out));
            return new SurfaceF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca4_thickness_max function. See the user page for units and input ranges.
     * @param t the C t argument
     * @param te the C te argument
     * @return the computed result
     */
    public static ThicknessMax naca4ThicknessMax(double t, int te) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca4_thickness_max", t, te, c.array(out));
            return new ThicknessMax(out[0], out[1]);
        }
    }
    /** Calls the C naca4_thickness_max function. See the user page for units and input ranges.
     * @param t the C t argument
     * @param te the C te argument
     * @return the computed result
     */
    public static ThicknessMaxF naca4ThicknessMax(float t, int te) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca4_thickness_max_f32", t, te, c.array(out));
            return new ThicknessMaxF(out[0], out[1]);
        }
    }
    /** Calls the C joukowski_point function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param theta the C theta argument
     * @return the computed result
     */
    public static Point joukowskiPoint(double mux, double muy, double theta) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("joukowski_point", mux, muy, theta, c.array(out));
            return new Point(out[0], out[1]);
        }
    }
    /** Calls the C joukowski_point function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param theta the C theta argument
     * @return the computed result
     */
    public static PointF joukowskiPoint(float mux, float muy, float theta) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("joukowski_point_f32", mux, muy, theta, c.array(out));
            return new PointF(out[0], out[1]);
        }
    }
    /** Calls the C joukowski_lift function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static JoukowskiLift joukowskiLift(double mux, double muy, double alpha) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("joukowski_lift", mux, muy, alpha, c.array(out));
            return new JoukowskiLift(out[0], out[1], out[2]);
        }
    }
    /** Calls the C joukowski_lift function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static JoukowskiLiftF joukowskiLift(float mux, float muy, float alpha) {
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("joukowski_lift_f32", mux, muy, alpha, c.array(out));
            return new JoukowskiLiftF(out[0], out[1], out[2]);
        }
    }
    /** Calls the C joukowski_cp function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param alpha the C alpha argument
     * @param theta the C theta argument
     * @return the computed result
     */
    public static double joukowskiCp(double mux, double muy, double alpha, double theta) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("joukowski_cp", mux, muy, alpha, theta, c.array(out));
            return out[0];
        }
    }
    /** Calls the C joukowski_cp function. See the user page for units and input ranges.
     * @param mux the C mux argument
     * @param muy the C muy argument
     * @param alpha the C alpha argument
     * @param theta the C theta argument
     * @return the computed result
     */
    public static float joukowskiCp(float mux, float muy, float alpha, float theta) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("joukowski_cp_f32", mux, muy, alpha, theta, c.array(out));
            return out[0];
        }
    }
    /** Calls the C lifting_line function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alphaRoot the C alphaRoot argument
     * @param washout the C washout argument
     * @param a0 the C a0 argument
     * @param n the C n argument
     * @param work mutable flat array in C order
     * @return the computed result
     */
    public static LiftingLine liftingLine(double aspectRatio, double taper, double alphaRoot, double washout, double a0, int n, double[] work) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("lifting_line", aspectRatio, taper, alphaRoot, washout, a0, (long) n, c.array(work), (long) (work.length), c.array(out));
            return new LiftingLine(out[0], out[1], out[2]);
        }
    }
    /** Calls the C lifting_line function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alphaRoot the C alphaRoot argument
     * @param washout the C washout argument
     * @param a0 the C a0 argument
     * @param n the C n argument
     * @param work mutable flat array in C order
     * @return the computed result
     */
    public static LiftingLineF liftingLine(float aspectRatio, float taper, float alphaRoot, float washout, float a0, int n, float[] work) {
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("lifting_line_f32", aspectRatio, taper, alphaRoot, washout, a0, (long) n, c.array(work), (long) (work.length), c.array(out));
            return new LiftingLineF(out[0], out[1], out[2]);
        }
    }
    /** Calls the C elliptic_wing function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param a0 the C a0 argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static WingLift ellipticWing(double aspectRatio, double a0, double alpha) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("elliptic_wing", aspectRatio, a0, alpha, c.array(out));
            return new WingLift(out[0], out[1]);
        }
    }
    /** Calls the C elliptic_wing function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param a0 the C a0 argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static WingLiftF ellipticWing(float aspectRatio, float a0, float alpha) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("elliptic_wing_f32", aspectRatio, a0, alpha, c.array(out));
            return new WingLiftF(out[0], out[1]);
        }
    }
    /** Calls the C naca5_constants function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @return the computed result
     */
    public static Naca5Constants naca5Constants(double designCl, double p) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca5_constants", designCl, p, c.array(out));
            return new Naca5Constants(out[0], out[1]);
        }
    }
    /** Calls the C naca5_constants function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @return the computed result
     */
    public static Naca5ConstantsF naca5Constants(float designCl, float p) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca5_constants_f32", designCl, p, c.array(out));
            return new Naca5ConstantsF(out[0], out[1]);
        }
    }
    /** Calls the C naca5_camber function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Camber naca5Camber(double designCl, double p, double x) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca5_camber", designCl, p, x, c.array(out));
            return new Camber(out[0], out[1]);
        }
    }
    /** Calls the C naca5_camber function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @param x the C x argument
     * @return the computed result
     */
    public static CamberF naca5Camber(float designCl, float p, float x) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca5_camber_f32", designCl, p, x, c.array(out));
            return new CamberF(out[0], out[1]);
        }
    }
    /** Calls the C naca5_surface function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static Surface naca5Surface(double designCl, double p, double t, double x, int te) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("naca5_surface", designCl, p, t, x, te, c.array(out));
            return new Surface(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca5_surface function. See the user page for units and input ranges.
     * @param designCl the C designCl argument
     * @param p the C p argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static SurfaceF naca5Surface(float designCl, float p, float t, float x, int te) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("naca5_surface_f32", designCl, p, t, x, te, c.array(out));
            return new SurfaceF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca4_nodes function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param t the C t argument
     * @param te the C te argument
     * @param out mutable flat array in C order
     */
    public static void naca4Nodes(double m, double p, double t, int te, double[] out) {
        if (out.length % 2 != 0) throw new IllegalArgumentException("out must hold x,y pairs");
        try (var c = new Call()) {
            c.run("naca4_nodes", m, p, t, te, c.array(out), (long) (out.length / 2));
        }
    }
    /** Calls the C naca4_nodes function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param t the C t argument
     * @param te the C te argument
     * @param out mutable flat array in C order
     */
    public static void naca4Nodes(float m, float p, float t, int te, float[] out) {
        if (out.length % 2 != 0) throw new IllegalArgumentException("out must hold x,y pairs");
        try (var c = new Call()) {
            c.run("naca4_nodes_f32", m, p, t, te, c.array(out), (long) (out.length / 2));
        }
    }
    /** Calls the C hess_smith function. See the user page for units and input ranges.
     * @param nodes mutable flat array in C order
     * @param alpha the C alpha argument
     * @param work mutable flat array in C order
     * @param cp mutable flat array in C order
     * @return the computed result
     */
    public static Panel hessSmith(double[] nodes, double alpha, double[] work, double[] cp) {
        if (nodes.length % 2 != 0) throw new IllegalArgumentException("nodes must be x,y pairs");
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("hess_smith", c.array(nodes), (long) (nodes.length / 2), alpha, c.array(work), (long) (work.length), c.array(cp), (long) (cp.length), c.array(out));
            return new Panel(out[0], out[1], out[2]);
        }
    }
    /** Calls the C hess_smith function. See the user page for units and input ranges.
     * @param nodes mutable flat array in C order
     * @param alpha the C alpha argument
     * @param work mutable flat array in C order
     * @param cp mutable flat array in C order
     * @return the computed result
     */
    public static PanelF hessSmith(float[] nodes, float alpha, float[] work, float[] cp) {
        if (nodes.length % 2 != 0) throw new IllegalArgumentException("nodes must be x,y pairs");
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("hess_smith_f32", c.array(nodes), (long) (nodes.length / 2), alpha, c.array(work), (long) (work.length), c.array(cp), (long) (cp.length), c.array(out));
            return new PanelF(out[0], out[1], out[2]);
        }
    }
    /** Calls the C thin_naca4 function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static ThinAirfoil thinNaca4(double m, double p, double alpha) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("thin_naca4", m, p, alpha, c.array(out));
            return new ThinAirfoil(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C thin_naca4 function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param alpha the C alpha argument
     * @return the computed result
     */
    public static ThinAirfoilF thinNaca4(float m, float p, float alpha) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("thin_naca4_f32", m, p, alpha, c.array(out));
            return new ThinAirfoilF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param n the C n argument
     * @return the computed result
     */
    public static double thinNaca4Fourier(double m, double p, int n) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("thin_naca4_fourier", m, p, n, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
     * @param m the C m argument
     * @param p the C p argument
     * @param n the C n argument
     * @return the computed result
     */
    public static float thinNaca4Fourier(float m, float p, int n) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("thin_naca4_fourier_f32", m, p, n, c.array(out));
            return out[0];
        }
    }
    /** Calls the C vlm function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param sweep the C sweep argument
     * @param alpha the C alpha argument
     * @param n the C n argument
     * @param work mutable flat array in C order
     * @return the computed result
     */
    public static WingLift vlm(double aspectRatio, double taper, double sweep, double alpha, int n, double[] work) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("vlm", aspectRatio, taper, sweep, alpha, (long) n, c.array(work), (long) (work.length), c.array(out));
            return new WingLift(out[0], out[1]);
        }
    }
    /** Calls the C vlm function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param sweep the C sweep argument
     * @param alpha the C alpha argument
     * @param n the C n argument
     * @param work mutable flat array in C order
     * @return the computed result
     */
    public static WingLiftF vlm(float aspectRatio, float taper, float sweep, float alpha, int n, float[] work) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("vlm_f32", aspectRatio, taper, sweep, alpha, (long) n, c.array(work), (long) (work.length), c.array(out));
            return new WingLiftF(out[0], out[1]);
        }
    }
    /** Calls the C thwaites_theta function. See the user page for units and input ranges.
     * @param x mutable flat array in C order
     * @param u mutable flat array in C order
     * @param nu the C nu argument
     * @return the computed result
     */
    public static double thwaitesTheta(double[] x, double[] u, double nu) {
        if (x.length != u.length) throw new IllegalArgumentException("x and u lengths differ");
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("thwaites_theta", c.array(x), c.array(u), (long) (x.length), nu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_theta function. See the user page for units and input ranges.
     * @param x mutable flat array in C order
     * @param u mutable flat array in C order
     * @param nu the C nu argument
     * @return the computed result
     */
    public static float thwaitesTheta(float[] x, float[] u, float nu) {
        if (x.length != u.length) throw new IllegalArgumentException("x and u lengths differ");
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("thwaites_theta_f32", c.array(x), c.array(u), (long) (x.length), nu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_lambda function. See the user page for units and input ranges.
     * @param theta the C theta argument
     * @param nu the C nu argument
     * @param dudx the C dudx argument
     * @return the computed result
     */
    public static double thwaitesLambda(double theta, double nu, double dudx) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("thwaites_lambda", theta, nu, dudx, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_lambda function. See the user page for units and input ranges.
     * @param theta the C theta argument
     * @param nu the C nu argument
     * @param dudx the C dudx argument
     * @return the computed result
     */
    public static float thwaitesLambda(float theta, float nu, float dudx) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("thwaites_lambda_f32", theta, nu, dudx, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_l_cb function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static double thwaitesLCb(double lambda) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("thwaites_l_cb", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_l_cb function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static float thwaitesLCb(float lambda) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("thwaites_l_cb_f32", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_h_cb function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static double thwaitesHCb(double lambda) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("thwaites_h_cb", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C thwaites_h_cb function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static float thwaitesHCb(float lambda) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("thwaites_h_cb_f32", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static double kpDeltaStarRatio(double lambda) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("kp_delta_star_ratio", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static float kpDeltaStarRatio(float lambda) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("kp_delta_star_ratio_f32", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_theta_ratio function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static double kpThetaRatio(double lambda) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("kp_theta_ratio", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_theta_ratio function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static float kpThetaRatio(float lambda) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("kp_theta_ratio_f32", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static double kpWallShearParameter(double lambda) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("kp_wall_shear_parameter", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
     * @param lambda the C lambda argument
     * @return the computed result
     */
    public static float kpWallShearParameter(float lambda) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("kp_wall_shear_parameter_f32", lambda, c.array(out));
            return out[0];
        }
    }
    /** Calls the C head_h1_cb function. See the user page for units and input ranges.
     * @param h the C h argument
     * @return the computed result
     */
    public static double headH1Cb(double h) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("head_h1_cb", h, c.array(out));
            return out[0];
        }
    }
    /** Calls the C head_h1_cb function. See the user page for units and input ranges.
     * @param h the C h argument
     * @return the computed result
     */
    public static float headH1Cb(float h) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("head_h1_cb_f32", h, c.array(out));
            return out[0];
        }
    }
    /** Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
     * @param h1 the C h1 argument
     * @return the computed result
     */
    public static double headEntrainmentFCb(double h1) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("head_entrainment_f_cb", h1, c.array(out));
            return out[0];
        }
    }
    /** Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
     * @param h1 the C h1 argument
     * @return the computed result
     */
    public static float headEntrainmentFCb(float h1) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("head_entrainment_f_cb_f32", h1, c.array(out));
            return out[0];
        }
    }
    /** Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
     * @param h the C h argument
     * @param reTheta the C reTheta argument
     * @return the computed result
     */
    public static double ludwiegTillmannCf(double h, double reTheta) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("ludwieg_tillmann_cf", h, reTheta, c.array(out));
            return out[0];
        }
    }
    /** Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
     * @param h the C h argument
     * @param reTheta the C reTheta argument
     * @return the computed result
     */
    public static float ludwiegTillmannCf(float h, float reTheta) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("ludwieg_tillmann_cf_f32", h, reTheta, c.array(out));
            return out[0];
        }
    }
    /** Decodes a packed C error code.
     * @param code the packed error code
     * @return the error kind
     */
    public static AeroBasicException.Kind errorKind(int code) {
        return AeroBasicException.kindOf((Integer) invoke("error_kind", JAVA_INT, code));
    }
    /** Returns the C error name.
     * @param code the packed error code
     * @return the error kind name
     */
    // The C API returns a static zero-terminated string.
    @SuppressWarnings("restricted")
    public static String errorKindName(int code) {
        return ((MemorySegment) invoke("error_kind_name", ADDRESS, code)).reinterpret(128).getString(0);
    }
    /** Returns the C library version.
     * @return the version
     */
    // The C API returns a static zero-terminated string.
    @SuppressWarnings("restricted")
    public static String version() {
        return ((MemorySegment) invoke("version", ADDRESS)).reinterpret(128).getString(0);
    }

    /** Wing lift, induced drag and moment; all coefficients have no unit.
     * @param cl lift coefficient
     * @param cdi induced drag coefficient
     * @param moment rolling Cl for lifting line, pitching CM for VLM
     */
    public record GeneralWing(double cl, double cdi, double moment) {}
    /** Caller-supplied section lift curve. */
    @FunctionalInterface
    public interface Section {
        /** Returns the dimensionless section lift.
         * @param station zero-based station index
         * @param angle effective angle in radians
         * @return section lift
         */
        double lift(int station, double angle);
    }
    private static final class Callback {
        final Section section;
        Throwable failure;
        Callback(Section section) { this.section = Objects.requireNonNull(section); }
        double apply(long station, double angle, MemorySegment context) {
            if (failure != null) return Double.NaN;
            try { return section.lift(Math.toIntExact(station), angle); }
            catch (Throwable e) { failure = e; return Double.NaN; }
        }
        double apply32(int station, double angle, MemorySegment context) {
            return apply(station, angle, context);
        }
        void rethrow() {
            if (failure instanceof RuntimeException e) throw e;
            if (failure instanceof Error e) throw e;
            if (failure != null) throw new IllegalStateException("Section callback failed", failure);
        }
    }
    @SuppressWarnings("restricted")
    private static MemorySegment stub(Call c, Callback callback) {
        try {
            boolean narrow = LINKER.canonicalLayouts().get("size_t").byteSize() == 4;
            MethodHandle method = MethodHandles.lookup().findVirtual(Callback.class,
                narrow ? "apply32" : "apply",
                MethodType.methodType(double.class, narrow ? int.class : long.class, double.class, MemorySegment.class));
            return LINKER.upcallStub(method.bindTo(callback), FunctionDescriptor.of(
                JAVA_DOUBLE, LINKER.canonicalLayouts().get("size_t"), JAVA_DOUBLE, ADDRESS), c.arena);
        } catch (ReflectiveOperationException e) { throw new IllegalStateException(e); }
    }
    /** Solves full-span lifting line with arbitrary station angles.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param alpha station angles in radians, length 1..500
     * @param a0 positive section lift slope per radian
     * @param work caller work, at least n*(n+1) values
     * @return lift, induced drag and rolling moment coefficients
     */
    public static GeneralWing liftingLineGeneral(double aspectRatio, double taper, double[] alpha, double a0, double[] work) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("lifting_line_general", aspectRatio, taper, c.array(alpha), (long) alpha.length,
                a0, c.array(work), (long) work.length, c.array(out));
            return new GeneralWing(out[0], out[1], out[2]);
        }
    }
    /** Solves full-span lifting line using a caller section curve.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param alpha station angles in radians, length 1..500
     * @param section section lift curve; exceptions are rethrown after the native call
     * @param damping update fraction in (0,1]
     * @param tolerance positive undamped residual bound
     * @param maxSteps positive number of residual evaluations
     * @param work caller work, at least 2*n values
     * @return lift, induced drag and rolling moment coefficients
     */
    public static GeneralWing liftingLineNonlinear(double aspectRatio, double taper, double[] alpha, Section section,
            double damping, double tolerance, int maxSteps, double[] work) {
        if (maxSteps <= 0) throw new IllegalArgumentException("maxSteps must be positive");
        try (var c = new Call()) {
            double[] out = new double[3];
            var callback = new Callback(section);
            try {
                c.run("lifting_line_nonlinear", aspectRatio, taper, c.array(alpha), (long) alpha.length,
                    stub(c, callback), MemorySegment.NULL, damping, tolerance, maxSteps,
                    c.array(work), (long) work.length, c.array(out));
            } finally { callback.rethrow(); }
            return new GeneralWing(out[0], out[1], out[2]);
        }
    }
    /** Solves a vortex lattice with several chordwise rows.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param sweep leading-edge sweep in radians, absolute value at most 1.4
     * @param alpha incidence in radians
     * @param strips even spanwise strip count in 2..100
     * @param rows chordwise row count in 1..8; strips*rows at most 200
     * @param spacing 0 equal or 1 cosine
     * @param dihedral radians, absolute value at most 1.2
     * @param camberSlope empty or strips*rows slopes, each in [-1,1]
     * @param xref moment reference x in span units
     * @param zref moment reference z in span units
     * @param work at least N*(N+1) values, N=strips*rows
     * @return lift, induced drag and pitching moment coefficients
     */
    public static GeneralWing vlmGeneral(double aspectRatio, double taper, double sweep, double alpha, int strips, int rows,
            int spacing, double dihedral, double[] camberSlope, double xref, double zref, double[] work) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("vlm_general", aspectRatio, taper, sweep, alpha, (long) strips, (long) rows,
                spacing, dihedral, c.array(camberSlope), (long) camberSlope.length, xref, zref,
                c.array(work), (long) work.length, c.array(out));
            return new GeneralWing(out[0], out[1], out[2]);
        }
    }

    /** Wing lift, induced drag and moment; all coefficients have no unit.
     * @param cl lift coefficient
     * @param cdi induced drag coefficient
     * @param moment rolling Cl for lifting line, pitching CM for VLM
     */
    public record GeneralWingF(float cl, float cdi, float moment) {}
    /** Caller-supplied section lift curve. */
    @FunctionalInterface
    public interface SectionF {
        /** Returns the dimensionless section lift.
         * @param station zero-based station index
         * @param angle effective angle in radians
         * @return section lift
         */
        float lift(int station, float angle);
    }
    private static final class CallbackF {
        final SectionF section;
        Throwable failure;
        CallbackF(SectionF section) { this.section = Objects.requireNonNull(section); }
        float apply(long station, float angle, MemorySegment context) {
            if (failure != null) return Float.NaN;
            try { return section.lift(Math.toIntExact(station), angle); }
            catch (Throwable e) { failure = e; return Float.NaN; }
        }
        float apply32(int station, float angle, MemorySegment context) {
            return apply(station, angle, context);
        }
        void rethrow() {
            if (failure instanceof RuntimeException e) throw e;
            if (failure instanceof Error e) throw e;
            if (failure != null) throw new IllegalStateException("Section callback failed", failure);
        }
    }
    @SuppressWarnings("restricted")
    private static MemorySegment stubF(Call c, CallbackF callback) {
        try {
            boolean narrow = LINKER.canonicalLayouts().get("size_t").byteSize() == 4;
            MethodHandle method = MethodHandles.lookup().findVirtual(CallbackF.class,
                narrow ? "apply32" : "apply",
                MethodType.methodType(float.class, narrow ? int.class : long.class, float.class, MemorySegment.class));
            return LINKER.upcallStub(method.bindTo(callback), FunctionDescriptor.of(
                JAVA_FLOAT, LINKER.canonicalLayouts().get("size_t"), JAVA_FLOAT, ADDRESS), c.arena);
        } catch (ReflectiveOperationException e) { throw new IllegalStateException(e); }
    }
    /** Solves full-span lifting line with arbitrary station angles.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param alpha station angles in radians, length 1..500
     * @param a0 positive section lift slope per radian
     * @param work caller work, at least n*(n+1) values
     * @return lift, induced drag and rolling moment coefficients
     */
    public static GeneralWingF liftingLineGeneral(float aspectRatio, float taper, float[] alpha, float a0, float[] work) {
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("lifting_line_general_f32", aspectRatio, taper, c.array(alpha), (long) alpha.length,
                a0, c.array(work), (long) work.length, c.array(out));
            return new GeneralWingF(out[0], out[1], out[2]);
        }
    }
    /** Solves full-span lifting line using a caller section curve.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param alpha station angles in radians, length 1..500
     * @param section section lift curve; exceptions are rethrown after the native call
     * @param damping update fraction in (0,1]
     * @param tolerance positive undamped residual bound
     * @param maxSteps positive number of residual evaluations
     * @param work caller work, at least 2*n values
     * @return lift, induced drag and rolling moment coefficients
     */
    public static GeneralWingF liftingLineNonlinear(float aspectRatio, float taper, float[] alpha, SectionF section,
            float damping, float tolerance, int maxSteps, float[] work) {
        if (maxSteps <= 0) throw new IllegalArgumentException("maxSteps must be positive");
        try (var c = new Call()) {
            float[] out = new float[3];
            var callback = new CallbackF(section);
            try {
                c.run("lifting_line_nonlinear_f32", aspectRatio, taper, c.array(alpha), (long) alpha.length,
                    stubF(c, callback), MemorySegment.NULL, damping, tolerance, maxSteps,
                    c.array(work), (long) work.length, c.array(out));
            } finally { callback.rethrow(); }
            return new GeneralWingF(out[0], out[1], out[2]);
        }
    }
    /** Solves a vortex lattice with several chordwise rows.
     * @param aspectRatio positive aspect ratio
     * @param taper tip/root chord ratio in [0,10]
     * @param sweep leading-edge sweep in radians, absolute value at most 1.4
     * @param alpha incidence in radians
     * @param strips even spanwise strip count in 2..100
     * @param rows chordwise row count in 1..8; strips*rows at most 200
     * @param spacing 0 equal or 1 cosine
     * @param dihedral radians, absolute value at most 1.2
     * @param camberSlope empty or strips*rows slopes, each in [-1,1]
     * @param xref moment reference x in span units
     * @param zref moment reference z in span units
     * @param work at least N*(N+1) values, N=strips*rows
     * @return lift, induced drag and pitching moment coefficients
     */
    public static GeneralWingF vlmGeneral(float aspectRatio, float taper, float sweep, float alpha, int strips, int rows,
            int spacing, float dihedral, float[] camberSlope, float xref, float zref, float[] work) {
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("vlm_general_f32", aspectRatio, taper, sweep, alpha, (long) strips, (long) rows,
                spacing, dihedral, c.array(camberSlope), (long) camberSlope.length, xref, zref,
                c.array(work), (long) work.length, c.array(out));
            return new GeneralWingF(out[0], out[1], out[2]);
        }
    }
}
