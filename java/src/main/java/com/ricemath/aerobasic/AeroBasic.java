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
        String platform = platform();
        try (var input = AeroBasic.class.getResourceAsStream("/native/" + platform + "/" + file)) {
            if (input != null) {
                Path dir = Files.createTempDirectory("ricemath-aerobasic-");
                Path path = dir.resolve(file);
                dir.toFile().deleteOnExit();
                path.toFile().deleteOnExit();
                Files.copy(input, path);
                try {
                    System.load(path.toAbsolutePath().toString());
                    return SymbolLookup.loaderLookup();
                } finally {
                    // The mapped library stays valid on Unix; Windows keeps it until exit.
                    try { Files.deleteIfExists(path); Files.deleteIfExists(dir); }
                    catch (IOException ignored) { /* deleteOnExit retries */ }
                }
            }
        } catch (IOException | UnsatisfiedLinkError | RuntimeException e) { failures.add(e); }
        try {
            System.loadLibrary("ricemath_aero_basic_capi");
            return SymbolLookup.loaderLookup();
        } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); }
        var error = new UnsatisfiedLinkError("Cannot load " + file + " for platform " + platform + " (jar resource /native/" + platform + "/" + file + " not found or not loadable)"
            + "; set -Dricemath.aero-basic.lib=/path/to/" + file
            + " or RICEMATH_AERO_BASIC_LIB, pack the native resource, or use java.library.path");
        failures.forEach(error::addSuppressed);
        throw error;
    }

    /** Platform name used for the jar folder: os-arch, or the value of ricemath.aero-basic.platform. */
    private static String platform() {
        String override = System.getProperty("ricemath.aero-basic.platform");
        if (override != null && !override.isBlank()) return override;
        String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT);
        String arch = System.getProperty("os.arch", "").toLowerCase(Locale.ROOT);
        os = os.contains("win") ? "windows" : os.contains("mac") || os.contains("darwin") ? "macos" : os.contains("linux") ? "linux" : os.replace(' ', '_');
        arch = arch.equals("amd64") || arch.equals("x86_64") ? "x86_64" : arch.equals("arm64") || arch.equals("aarch64") ? "aarch64" : arch;
        return os + "-" + arch;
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
     * @param temperature the temperature in K
     * @param pressure the pressure in Pa
     * @param density the density in kg/m^3
     * @param speedOfSound the speed of sound in m/s
     */
    public record Atmosphere(double temperature, double pressure, double density, double speedOfSound) {}
    /** Result values in the order of the C output.
     * @param temperature the temperature in K
     * @param pressure the pressure in Pa
     * @param density the density in kg/m^3
     * @param speedOfSound the speed of sound in m/s
     */
    public record AtmosphereF(float temperature, float pressure, float density, float speedOfSound) {}
    /** Half thickness and slope of a NACA 6-series section.
     * @param y the half thickness
     * @param slope the slope
     */
    public record Thickness6(double y, double slope) {}
    /** Single precision half thickness and slope of a NACA 6-series section.
     * @param y the half thickness
     * @param slope the slope
     */
    public record Thickness6F(float y, float slope) {}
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
     * @param k2k1 the k2/k1 component
     */
    public record Naca5ReflexConstants(double m, double k1, double k2k1) {}
    /** Result values in the order of the C output.
     * @param m the m component
     * @param k1 the k1 component
     * @param k2k1 the k2/k1 component
     */
    public record Naca5ReflexConstantsF(float m, float k1, float k2k1) {}
    /** Result values in the order of the C output.
     * @param g the g component
     * @param h the h component
     */
    public record Naca6GH(double g, double h) {}
    /** Result values in the order of the C output.
     * @param g the g component
     * @param h the h component
     */
    public record Naca6GHF(float g, float h) {}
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
    /** Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
     * @param h the geopotential altitude in m, -5000 to 84852
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static Atmosphere standardAtmosphere(double h) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("standard_atmosphere", h, c.array(out));
            return new Atmosphere(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
     * @param h the geopotential altitude in m, -5000 to 84852
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static AtmosphereF standardAtmosphere(float h) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("standard_atmosphere_f32", h, c.array(out));
            return new AtmosphereF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C geopotential_altitude function.
     * @param z the geometric altitude in m
     * @param r0 the earth radius in m
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double geopotentialAltitude(double z, double r0) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("geopotential_altitude", z, r0, c.array(out));
            return out[0];
        }
    }
    /** Calls the C geopotential_altitude function.
     * @param z the geometric altitude in m
     * @param r0 the earth radius in m
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float geopotentialAltitude(float z, float r0) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("geopotential_altitude_f32", z, r0, c.array(out));
            return out[0];
        }
    }
    /** Calls the C geometric_altitude function.
     * @param h the geopotential altitude in m
     * @param r0 the earth radius in m
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double geometricAltitude(double h, double r0) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("geometric_altitude", h, r0, c.array(out));
            return out[0];
        }
    }
    /** Calls the C geometric_altitude function.
     * @param h the geopotential altitude in m
     * @param r0 the earth radius in m
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float geometricAltitude(float h, float r0) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("geometric_altitude_f32", h, r0, c.array(out));
            return out[0];
        }
    }
    /** Calls the C pressure_altitude function.
     * @param p the standard pressure in Pa
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double pressureAltitude(double p) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("pressure_altitude", p, c.array(out));
            return out[0];
        }
    }
    /** Calls the C pressure_altitude function.
     * @param p the standard pressure in Pa
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float pressureAltitude(float p) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("pressure_altitude_f32", p, c.array(out));
            return out[0];
        }
    }
    /** Calls the C density_altitude function.
     * @param rho the standard density in kg/m^3
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double densityAltitude(double rho) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("density_altitude", rho, c.array(out));
            return out[0];
        }
    }
    /** Calls the C density_altitude function.
     * @param rho the standard density in kg/m^3
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float densityAltitude(float rho) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("density_altitude_f32", rho, c.array(out));
            return out[0];
        }
    }
    /** Calls the C prandtl_glauert function.
     * @param value the incompressible value
     * @param mach the Mach number, below 1
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double prandtlGlauert(double value, double mach) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("prandtl_glauert", value, mach, c.array(out));
            return out[0];
        }
    }
    /** Calls the C prandtl_glauert function.
     * @param value the incompressible value
     * @param mach the Mach number, below 1
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float prandtlGlauert(float value, float mach) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("prandtl_glauert_f32", value, mach, c.array(out));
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
    /** Calls the C naca5_reflex_constants function. See the user page for units and input ranges.
     * @param designation the C designation argument
     * @return the computed result
     */
    public static Naca5ReflexConstants naca5ReflexConstants(int designation) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("naca5_reflex_constants", designation, c.array(out));
            return new Naca5ReflexConstants(out[0], out[1], out[2]);
        }
    }
    /** Calls the C naca5_reflex_constants function and fills a caller array, so that the argument types name the precision.
     * @param designation the C designation argument
     * @param out the array that receives m, k1 and k2/k1 (3 values)
     */
    public static void naca5ReflexConstants(int designation, double[] out) {
        if (out.length < 3) throw new IllegalArgumentException("out needs 3 values");
        try (var c = new Call()) {
            double[] r = new double[3];
            c.run("naca5_reflex_constants", designation, c.array(r));
            System.arraycopy(r, 0, out, 0, 3);
        }
    }
    /** Calls the C naca5_reflex_constants_f32 function. The single precision form fills a caller array, because the arguments alone do not tell the precision.
     * @param designation the C designation argument
     * @param out the array that receives m, k1 and k2/k1 (3 values)
     */
    public static void naca5ReflexConstants(int designation, float[] out) {
        if (out.length < 3) throw new IllegalArgumentException("out needs 3 values");
        try (var c = new Call()) {
            float[] r = new float[3];
            c.run("naca5_reflex_constants_f32", designation, c.array(r));
            System.arraycopy(r, 0, out, 0, 3);
        }
    }
    /** Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
     * @param designation the C designation argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Camber naca5ReflexCamber(int designation, double designCl, double x) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca5_reflex_camber", designation, designCl, x, c.array(out));
            return new Camber(out[0], out[1]);
        }
    }
    /** Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
     * @param designation the C designation argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static CamberF naca5ReflexCamber(int designation, float designCl, float x) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca5_reflex_camber_f32", designation, designCl, x, c.array(out));
            return new CamberF(out[0], out[1]);
        }
    }
    /** Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
     * @param designation the C designation argument
     * @param designCl the C designCl argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static Surface naca5ReflexSurface(int designation, double designCl, double t, double x, int te) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("naca5_reflex_surface", designation, designCl, t, x, te, c.array(out));
            return new Surface(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
     * @param designation the C designation argument
     * @param designCl the C designCl argument
     * @param t the C t argument
     * @param x the C x argument
     * @param te the C te argument
     * @return the computed result
     */
    public static SurfaceF naca5ReflexSurface(int designation, float designCl, float t, float x, int te) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("naca5_reflex_surface_f32", designation, designCl, t, x, te, c.array(out));
            return new SurfaceF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca6_mean_line function. See the user page for units and input ranges.
     * @param a the C a argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Camber naca6MeanLine(double a, double designCl, double x) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca6_mean_line", a, designCl, x, c.array(out));
            return new Camber(out[0], out[1]);
        }
    }
    /** Calls the C naca6_mean_line function. See the user page for units and input ranges.
     * @param a the C a argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static CamberF naca6MeanLine(float a, float designCl, float x) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca6_mean_line_f32", a, designCl, x, c.array(out));
            return new CamberF(out[0], out[1]);
        }
    }
    /** Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Thickness6 naca6Thickness(int family, double t, double x) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca6_thickness", family, t, x, c.array(out));
            return new Thickness6(out[0], out[1]);
        }
    }
    /** Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Thickness6F naca6Thickness(int family, float t, float x) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca6_thickness_f32", family, t, x, c.array(out));
            return new Thickness6F(out[0], out[1]);
        }
    }
    /** Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @return the computed result
     */
    public static double naca6ThicknessMax(int family) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("naca6_thickness_max", family, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @return the computed result
     */
    public static float naca6ThicknessMaxF32(int family) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("naca6_thickness_max_f32", family, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @return the computed result
     */
    public static double naca6LeadingEdgeRadius(int family, double t) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("naca6_leading_edge_radius", family, t, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @return the computed result
     */
    public static float naca6LeadingEdgeRadius(int family, float t) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("naca6_leading_edge_radius_f32", family, t, c.array(out));
            return out[0];
        }
    }
    /** Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @param a the C a argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static Surface naca6Surface(int family, double t, double a, double designCl, double x) {
        try (var c = new Call()) {
            double[] out = new double[4];
            c.run("naca6_surface", family, t, a, designCl, x, c.array(out));
            return new Surface(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
     * @param family the C family argument
     * @param t the C t argument
     * @param a the C a argument
     * @param designCl the C designCl argument
     * @param x the C x argument
     * @return the computed result
     */
    public static SurfaceF naca6Surface(int family, float t, float a, float designCl, float x) {
        try (var c = new Call()) {
            float[] out = new float[4];
            c.run("naca6_surface_f32", family, t, a, designCl, x, c.array(out));
            return new SurfaceF(out[0], out[1], out[2], out[3]);
        }
    }
    /** Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
     * @param a the C a argument
     * @return the computed result
     */
    public static Naca6GH naca6MeanLineGH(double a) {
        try (var c = new Call()) {
            double[] out = new double[2];
            c.run("naca6_mean_line_g_h", a, c.array(out));
            return new Naca6GH(out[0], out[1]);
        }
    }
    /** Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
     * @param a the C a argument
     * @return the computed result
     */
    public static Naca6GHF naca6MeanLineGH(float a) {
        try (var c = new Call()) {
            float[] out = new float[2];
            c.run("naca6_mean_line_g_h_f32", a, c.array(out));
            return new Naca6GHF(out[0], out[1]);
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
    /** Strip spacing of the general vortex lattice: C code 0 or 1. */
    public enum Spacing { /** Equal strip widths. */ EQUAL, /** Cosine spacing, narrow strips at the tips. */ COSINE }
    /** Section lift curve for the nonlinear lifting line. */
    @FunctionalInterface
    public interface Section {
        /** Returns the section lift.
         * @param station zero-based station index
         * @param angle effective angle in radians
         * @return the dimensionless section lift
         */
        double lift(int station, double angle);
    }
    /** Single-precision section lift curve. */
    @FunctionalInterface
    public interface SectionF {
        /** Returns the section lift.
         * @param station zero-based station index
         * @param angle effective angle in radians
         * @return the dimensionless section lift
         */
        float lift(int station, float angle);
    }
    /** Lift, induced drag and a moment coefficient.
     * @param cl lift coefficient
     * @param cdi induced drag coefficient
     * @param moment pitching moment (vortex lattice) or rolling moment (lifting line)
     */
    public record WingMoment(double cl, double cdi, double moment) {}
    /** Single-precision {@link WingMoment}.
     * @param cl lift coefficient
     * @param cdi induced drag coefficient
     * @param moment moment coefficient
     */
    public record WingMomentF(float cl, float cdi, float moment) {}

    private static final class Upcall {
        final Section d;
        final SectionF f;
        Throwable error;
        Upcall(Section d, SectionF f) { this.d = d; this.f = f; }
        // No exception crosses the C call: it is kept, NaN is returned and the core reports NotFinite.
        double callD(long station, double angle, MemorySegment ctx) {
            try { return d.lift(Math.toIntExact(station), angle); }
            catch (Throwable e) { error = e; return Double.NaN; }
        }
        float callF(long station, float angle, MemorySegment ctx) {
            try { return f.lift(Math.toIntExact(station), angle); }
            catch (Throwable e) { error = e; return Float.NaN; }
        }
    }
    // Required FFM boundary: the C function pointer for a Java callback.
    @SuppressWarnings("restricted")
    private static MemorySegment stub(Arena arena, Upcall u, boolean single) {
        try {
            MemoryLayout size = LINKER.canonicalLayouts().get("size_t");
            MemoryLayout real = single ? JAVA_FLOAT : JAVA_DOUBLE;
            Class<?> r = single ? float.class : double.class;
            var h = MethodHandles.lookup().findVirtual(Upcall.class, single ? "callF" : "callD",
                MethodType.methodType(r, long.class, r, MemorySegment.class)).bindTo(u);
            if (size.byteSize() == 4) h = MethodHandles.explicitCastArguments(h, MethodType.methodType(r, int.class, r, MemorySegment.class));
            return LINKER.upcallStub(h, FunctionDescriptor.of(real, size, real, ADDRESS), arena);
        } catch (ReflectiveOperationException e) { throw new IllegalStateException(e); }
    }
    private static void rethrow(Upcall u) {
        if (u.error instanceof RuntimeException e) throw e;
        if (u.error instanceof Error e) throw e;
        if (u.error != null) throw new IllegalStateException(u.error);
    }

    /** Calls the C vlm_general function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param sweep the C sweep argument
     * @param alpha the C alpha argument
     * @param strips even strip count
     * @param rows chordwise row count
     * @param spacing strip spacing
     * @param dihedral dihedral in radians
     * @param camberSlope empty, or strips times rows slopes
     * @param momentRef x and z of the moment reference point
     * @param work mutable flat array in C order
     * @return lift, induced drag and moment
     */
    public static WingMoment vlmGeneral(double aspectRatio, double taper, double sweep, double alpha, int strips, int rows, Spacing spacing, double dihedral, double[] camberSlope, double[] momentRef, double[] work) {
        if (momentRef.length != 2) throw new IllegalArgumentException("momentRef must contain two values");
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("vlm_general", aspectRatio, taper, sweep, alpha, (long) strips, (long) rows, spacing.ordinal(), dihedral, c.array(camberSlope), (long) (camberSlope.length), c.array(momentRef), c.array(work), (long) (work.length), c.array(out));
            return new WingMoment(out[0], out[1], out[2]);
        }
    }
    /** Calls the C vlm_general function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param sweep the C sweep argument
     * @param alpha the C alpha argument
     * @param strips even strip count
     * @param rows chordwise row count
     * @param spacing strip spacing
     * @param dihedral dihedral in radians
     * @param camberSlope empty, or strips times rows slopes
     * @param momentRef x and z of the moment reference point
     * @param work mutable flat array in C order
     * @return lift, induced drag and moment
     */
    public static WingMomentF vlmGeneral(float aspectRatio, float taper, float sweep, float alpha, int strips, int rows, Spacing spacing, float dihedral, float[] camberSlope, float[] momentRef, float[] work) {
        if (momentRef.length != 2) throw new IllegalArgumentException("momentRef must contain two values");
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("vlm_general_f32", aspectRatio, taper, sweep, alpha, (long) strips, (long) rows, spacing.ordinal(), dihedral, c.array(camberSlope), (long) (camberSlope.length), c.array(momentRef), c.array(work), (long) (work.length), c.array(out));
            return new WingMomentF(out[0], out[1], out[2]);
        }
    }
    /** Calls the C lifting_line_general function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alpha station angles in radians
     * @param a0 section lift slope per radian
     * @param work mutable flat array in C order
     * @return lift, induced drag and rolling moment
     */
    public static WingMoment liftingLineGeneral(double aspectRatio, double taper, double[] alpha, double a0, double[] work) {
        try (var c = new Call()) {
            double[] out = new double[3];
            c.run("lifting_line_general", aspectRatio, taper, c.array(alpha), (long) (alpha.length), a0, c.array(work), (long) (work.length), c.array(out));
            return new WingMoment(out[0], out[1], out[2]);
        }
    }
    /** Calls the C lifting_line_general function. See the user page for units and input ranges.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alpha station angles in radians
     * @param a0 section lift slope per radian
     * @param work mutable flat array in C order
     * @return lift, induced drag and rolling moment
     */
    public static WingMomentF liftingLineGeneral(float aspectRatio, float taper, float[] alpha, float a0, float[] work) {
        try (var c = new Call()) {
            float[] out = new float[3];
            c.run("lifting_line_general_f32", aspectRatio, taper, c.array(alpha), (long) (alpha.length), a0, c.array(work), (long) (work.length), c.array(out));
            return new WingMomentF(out[0], out[1], out[2]);
        }
    }
    /** Calls the C lifting_line_nonlinear function. See the user page for units and input ranges.
     * An exception thrown by the section function is kept and thrown again after the C call.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alpha station angles in radians
     * @param section the section lift curve
     * @param damping update damping in (0, 1]
     * @param tolerance residual tolerance, above 0
     * @param maxSteps the most residual evaluations
     * @param work mutable flat array in C order
     * @return lift, induced drag and rolling moment
     */
    public static WingMoment liftingLineNonlinear(double aspectRatio, double taper, double[] alpha, Section section, double damping, double tolerance, int maxSteps, double[] work) {
        Objects.requireNonNull(section);
        var u = new Upcall(section, null);
        try (var c = new Call()) {
            double[] out = new double[3];
            try {
                c.run("lifting_line_nonlinear", aspectRatio, taper, c.array(alpha), (long) (alpha.length), stub(c.arena, u, false), MemorySegment.NULL, damping, tolerance, maxSteps, c.array(work), (long) (work.length), c.array(out));
            } catch (AeroBasicException e) {
                rethrow(u);
                throw e;
            }
            return new WingMoment(out[0], out[1], out[2]);
        }
    }
    /** Calls the C lifting_line_nonlinear function. See the user page for units and input ranges.
     * An exception thrown by the section function is kept and thrown again after the C call.
     * @param aspectRatio the C aspectRatio argument
     * @param taper the C taper argument
     * @param alpha station angles in radians
     * @param section the section lift curve
     * @param damping update damping in (0, 1]
     * @param tolerance residual tolerance, above 0
     * @param maxSteps the most residual evaluations
     * @param work mutable flat array in C order
     * @return lift, induced drag and rolling moment
     */
    public static WingMomentF liftingLineNonlinear(float aspectRatio, float taper, float[] alpha, SectionF section, float damping, float tolerance, int maxSteps, float[] work) {
        Objects.requireNonNull(section);
        var u = new Upcall(null, section);
        try (var c = new Call()) {
            float[] out = new float[3];
            try {
                c.run("lifting_line_nonlinear_f32", aspectRatio, taper, c.array(alpha), (long) (alpha.length), stub(c.arena, u, true), MemorySegment.NULL, damping, tolerance, maxSteps, c.array(work), (long) (work.length), c.array(out));
            } catch (AeroBasicException e) {
                rethrow(u);
                throw e;
            }
            return new WingMomentF(out[0], out[1], out[2]);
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
    private static final System.Logger LOG = System.getLogger("com.ricemath.aerobasic");
    private static final int NOTE_NEAR_LIMIT = 1;
    private static final int NOTE_UNAVAILABLE = 2;

    private static UncertainResult measured(String fn, String names, int rows, Integer first, Integer last, Measured... m) {
        double[] v = new double[m.length];
        double[] s = new double[m.length];
        for (int i = 0; i < m.length; i++) {
            Objects.requireNonNull(m[i], "measured input");
            v[i] = m[i].value();
            s[i] = m[i].stdDev();
        }
        return propagate(fn, names, rows, first, last, v, s, null);
    }

    @SuppressWarnings("restricted")
    private static String noteText(int note) {
        try {
            MethodHandle h = LINKER.downcallHandle(
                LIBRARY.find("rm_aero_basic_note_text").orElseThrow(() -> new UnsatisfiedLinkError("rm_aero_basic_note_text")),
                FunctionDescriptor.of(ADDRESS, JAVA_INT));
            MemorySegment text = (MemorySegment) h.invokeWithArguments(note);
            return text.equals(MemorySegment.NULL) ? "" : text.reinterpret(256).getString(0);
        } catch (RuntimeException | Error e) { throw e; }
        catch (Throwable e) { throw new IllegalStateException("Native call failed: note_text", e); }
    }

    private static UncertainResult propagate(String fn, String names, int rows, Integer first, Integer last,
                                             double[] values, double[] stdDevs, double[] correlation) {
        String[] in = names.split(" ");
        int n = in.length;
        Objects.requireNonNull(values, "values");
        Objects.requireNonNull(stdDevs, "stdDevs");
        if (values.length != n || stdDevs.length != n) throw new IllegalArgumentException(fn + " takes " + n + " inputs");
        if (correlation != null && correlation.length != n * n) throw new IllegalArgumentException("correlation must hold " + n * n + " numbers");
        var outputs = new ArrayList<UncertainOutput>();
        var warnings = new LinkedHashSet<Warning>();
        String firstReason = null;
        int missing = 0;
        try (var c = new Call()) {
            MemorySegment out = c.arena.allocate(24L * rows, 8);
            double[] grad = new double[rows * n];
            var args = new ArrayList<Object>();
            if (first != null) args.add(first);
            args.add(c.array(values.clone()));
            args.add(c.array(stdDevs.clone()));
            args.add(correlation == null ? MemorySegment.NULL : c.array(correlation.clone()));
            if (last != null) args.add(last);
            args.add(out);
            args.add(c.array(grad));
            c.run(fn + "_propagate", args.toArray());
            for (int k = 0; k < rows; k++) {
                int note = out.get(JAVA_INT, 24L * k + 16);
                int kind = note & 255;
                if (kind == NOTE_UNAVAILABLE) {
                    String reason = noteText(note);
                    if (firstReason == null) firstReason = reason;
                    missing++;
                    outputs.add(UncertainOutput.unavailable(reason));
                    continue;
                }
                if (kind == NOTE_NEAR_LIMIT) {
                    int at = ((note >> 8) & 255) - 1;
                    warnings.add(new Warning("near_limit", at >= 0 && at < n ? in[at] : "unknown"));
                }
                outputs.add(UncertainOutput.of(out.get(JAVA_DOUBLE, 24L * k), out.get(JAVA_DOUBLE, 24L * k + 8),
                    Arrays.copyOfRange(grad, k * n, k * n + n)));
            }
        }
        if (missing > 0 && (rows == 1 || missing == rows)) {
            throw AeroBasicException.of(AeroBasicException.Kind.UNAVAILABLE, "output", firstReason);
        }
        if (!warnings.isEmpty()) LOG.log(System.Logger.Level.WARNING, fn + ": " + warnings);
        return new UncertainResult(outputs, new ArrayList<>(warnings));
    }

    /** Propagates uncertainty through naca4_thickness: one measured value per real input, in plain order, no correlation.
     * @param te the exact te
     * @param t the measured t
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4Thickness(Measured t, Measured x, int te) {
        return measured("naca4_thickness", "t x", 1, null, te, t, x);
    }
    /** Propagates uncertainty through naca4_thickness: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param te the exact te
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4ThicknessPropagate(double[] values, double[] stdDevs, double[] correlation, int te) {
        return propagate("naca4_thickness", "t x", 1, null, te, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca4_camber: one measured value per real input, in plain order, no correlation.
     * @param m the measured m
     * @param p the measured p
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4Camber(Measured m, Measured p, Measured x) {
        return measured("naca4_camber", "m p x", 2, null, null, m, p, x);
    }
    /** Propagates uncertainty through naca4_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4CamberPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca4_camber", "m p x", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca4_surface: one measured value per real input, in plain order, no correlation.
     * @param te the exact te
     * @param m the measured m
     * @param p the measured p
     * @param t the measured t
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4Surface(Measured m, Measured p, Measured t, Measured x, int te) {
        return measured("naca4_surface", "m p t x", 4, null, te, m, p, t, x);
    }
    /** Propagates uncertainty through naca4_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param te the exact te
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4SurfacePropagate(double[] values, double[] stdDevs, double[] correlation, int te) {
        return propagate("naca4_surface", "m p t x", 4, null, te, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca4_thickness_max: one measured value per real input, in plain order, no correlation.
     * @param te the exact te
     * @param t the measured t
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4ThicknessMax(Measured t, int te) {
        return measured("naca4_thickness_max", "t", 2, null, te, t);
    }
    /** Propagates uncertainty through naca4_thickness_max: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param te the exact te
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca4ThicknessMaxPropagate(double[] values, double[] stdDevs, double[] correlation, int te) {
        return propagate("naca4_thickness_max", "t", 2, null, te, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through joukowski_point: one measured value per real input, in plain order, no correlation.
     * @param mux the measured mux
     * @param muy the measured muy
     * @param theta the measured theta
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiPoint(Measured mux, Measured muy, Measured theta) {
        return measured("joukowski_point", "mux muy theta", 2, null, null, mux, muy, theta);
    }
    /** Propagates uncertainty through joukowski_point: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiPointPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("joukowski_point", "mux muy theta", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through joukowski_lift: one measured value per real input, in plain order, no correlation.
     * @param mux the measured mux
     * @param muy the measured muy
     * @param alpha the measured alpha
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiLift(Measured mux, Measured muy, Measured alpha) {
        return measured("joukowski_lift", "mux muy alpha", 3, null, null, mux, muy, alpha);
    }
    /** Propagates uncertainty through joukowski_lift: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiLiftPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("joukowski_lift", "mux muy alpha", 3, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through joukowski_cp: one measured value per real input, in plain order, no correlation.
     * @param mux the measured mux
     * @param muy the measured muy
     * @param alpha the measured alpha
     * @param theta the measured theta
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiCp(Measured mux, Measured muy, Measured alpha, Measured theta) {
        return measured("joukowski_cp", "mux muy alpha theta", 1, null, null, mux, muy, alpha, theta);
    }
    /** Propagates uncertainty through joukowski_cp: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult joukowskiCpPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("joukowski_cp", "mux muy alpha theta", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through elliptic_wing: one measured value per real input, in plain order, no correlation.
     * @param aspectRatio the measured aspectRatio
     * @param a0 the measured a0
     * @param alpha the measured alpha
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult ellipticWing(Measured aspectRatio, Measured a0, Measured alpha) {
        return measured("elliptic_wing", "aspect_ratio a0 alpha", 2, null, null, aspectRatio, a0, alpha);
    }
    /** Propagates uncertainty through elliptic_wing: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult ellipticWingPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("elliptic_wing", "aspect_ratio a0 alpha", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca5_constants: one measured value per real input, in plain order, no correlation.
     * @param designCl the measured designCl
     * @param p the measured p
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5Constants(Measured designCl, Measured p) {
        return measured("naca5_constants", "design_cl p", 2, null, null, designCl, p);
    }
    /** Propagates uncertainty through naca5_constants: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5ConstantsPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca5_constants", "design_cl p", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca5_camber: one measured value per real input, in plain order, no correlation.
     * @param designCl the measured designCl
     * @param p the measured p
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5Camber(Measured designCl, Measured p, Measured x) {
        return measured("naca5_camber", "design_cl p x", 2, null, null, designCl, p, x);
    }
    /** Propagates uncertainty through naca5_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5CamberPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca5_camber", "design_cl p x", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca5_surface: one measured value per real input, in plain order, no correlation.
     * @param te the exact te
     * @param designCl the measured designCl
     * @param p the measured p
     * @param t the measured t
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5Surface(Measured designCl, Measured p, Measured t, Measured x, int te) {
        return measured("naca5_surface", "design_cl p t x", 4, null, te, designCl, p, t, x);
    }
    /** Propagates uncertainty through naca5_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param te the exact te
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5SurfacePropagate(double[] values, double[] stdDevs, double[] correlation, int te) {
        return propagate("naca5_surface", "design_cl p t x", 4, null, te, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca5_reflex_camber: one measured value per real input, in plain order, no correlation.
     * @param designation the exact designation
     * @param designCl the measured designCl
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5ReflexCamber(int designation, Measured designCl, Measured x) {
        return measured("naca5_reflex_camber", "design_cl x", 2, designation, null, designCl, x);
    }
    /** Propagates uncertainty through naca5_reflex_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param designation the exact designation
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5ReflexCamberPropagate(int designation, double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca5_reflex_camber", "design_cl x", 2, designation, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca5_reflex_surface: one measured value per real input, in plain order, no correlation.
     * @param designation the exact designation
     * @param te the exact te
     * @param designCl the measured designCl
     * @param t the measured t
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5ReflexSurface(int designation, Measured designCl, Measured t, Measured x, int te) {
        return measured("naca5_reflex_surface", "design_cl t x", 4, designation, te, designCl, t, x);
    }
    /** Propagates uncertainty through naca5_reflex_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param designation the exact designation
     * @param te the exact te
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca5ReflexSurfacePropagate(int designation, double[] values, double[] stdDevs, double[] correlation, int te) {
        return propagate("naca5_reflex_surface", "design_cl t x", 4, designation, te, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca6_mean_line: one measured value per real input, in plain order, no correlation.
     * @param a the measured a
     * @param designCl the measured designCl
     * @param x the measured x
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca6MeanLine(Measured a, Measured designCl, Measured x) {
        return measured("naca6_mean_line", "a design_cl x", 2, null, null, a, designCl, x);
    }
    /** Propagates uncertainty through naca6_mean_line: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca6MeanLinePropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca6_mean_line", "a design_cl x", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through naca6_mean_line_g_h: one measured value per real input, in plain order, no correlation.
     * @param a the measured a
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca6MeanLineGH(Measured a) {
        return measured("naca6_mean_line_g_h", "a", 2, null, null, a);
    }
    /** Propagates uncertainty through naca6_mean_line_g_h: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult naca6MeanLineGHPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("naca6_mean_line_g_h", "a", 2, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through thin_naca4: one measured value per real input, in plain order, no correlation.
     * @param m the measured m
     * @param p the measured p
     * @param alpha the measured alpha
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thinNaca4(Measured m, Measured p, Measured alpha) {
        return measured("thin_naca4", "m p alpha", 4, null, null, m, p, alpha);
    }
    /** Propagates uncertainty through thin_naca4: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thinNaca4Propagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("thin_naca4", "m p alpha", 4, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through thin_naca4_fourier: one measured value per real input, in plain order, no correlation.
     * @param n the exact n
     * @param m the measured m
     * @param p the measured p
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thinNaca4Fourier(Measured m, Measured p, int n) {
        return measured("thin_naca4_fourier", "m p", 1, null, n, m, p);
    }
    /** Propagates uncertainty through thin_naca4_fourier: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param n the exact n
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thinNaca4FourierPropagate(double[] values, double[] stdDevs, double[] correlation, int n) {
        return propagate("thin_naca4_fourier", "m p", 1, null, n, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through thwaites_lambda: one measured value per real input, in plain order, no correlation.
     * @param theta the measured theta
     * @param nu the measured nu
     * @param dudx the measured dudx
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesLambda(Measured theta, Measured nu, Measured dudx) {
        return measured("thwaites_lambda", "theta nu dudx", 1, null, null, theta, nu, dudx);
    }
    /** Propagates uncertainty through thwaites_lambda: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesLambdaPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("thwaites_lambda", "theta nu dudx", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through thwaites_l_cb: one measured value per real input, in plain order, no correlation.
     * @param lambda the measured lambda
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesLCb(Measured lambda) {
        return measured("thwaites_l_cb", "lambda", 1, null, null, lambda);
    }
    /** Propagates uncertainty through thwaites_l_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesLCbPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("thwaites_l_cb", "lambda", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through thwaites_h_cb: one measured value per real input, in plain order, no correlation.
     * @param lambda the measured lambda
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesHCb(Measured lambda) {
        return measured("thwaites_h_cb", "lambda", 1, null, null, lambda);
    }
    /** Propagates uncertainty through thwaites_h_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult thwaitesHCbPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("thwaites_h_cb", "lambda", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through kp_delta_star_ratio: one measured value per real input, in plain order, no correlation.
     * @param lambda the measured lambda
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpDeltaStarRatio(Measured lambda) {
        return measured("kp_delta_star_ratio", "lambda", 1, null, null, lambda);
    }
    /** Propagates uncertainty through kp_delta_star_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpDeltaStarRatioPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("kp_delta_star_ratio", "lambda", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through kp_theta_ratio: one measured value per real input, in plain order, no correlation.
     * @param lambda the measured lambda
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpThetaRatio(Measured lambda) {
        return measured("kp_theta_ratio", "lambda", 1, null, null, lambda);
    }
    /** Propagates uncertainty through kp_theta_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpThetaRatioPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("kp_theta_ratio", "lambda", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through kp_wall_shear_parameter: one measured value per real input, in plain order, no correlation.
     * @param lambda the measured lambda
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpWallShearParameter(Measured lambda) {
        return measured("kp_wall_shear_parameter", "lambda", 1, null, null, lambda);
    }
    /** Propagates uncertainty through kp_wall_shear_parameter: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult kpWallShearParameterPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("kp_wall_shear_parameter", "lambda", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through head_h1_cb: one measured value per real input, in plain order, no correlation.
     * @param h the measured h
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult headH1Cb(Measured h) {
        return measured("head_h1_cb", "h", 1, null, null, h);
    }
    /** Propagates uncertainty through head_h1_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult headH1CbPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("head_h1_cb", "h", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through head_entrainment_f_cb: one measured value per real input, in plain order, no correlation.
     * @param h1 the measured h1
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult headEntrainmentFCb(Measured h1) {
        return measured("head_entrainment_f_cb", "h1", 1, null, null, h1);
    }
    /** Propagates uncertainty through head_entrainment_f_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult headEntrainmentFCbPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("head_entrainment_f_cb", "h1", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through ludwieg_tillmann_cf: one measured value per real input, in plain order, no correlation.
     * @param h the measured h
     * @param reTheta the measured reTheta
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult ludwiegTillmannCf(Measured h, Measured reTheta) {
        return measured("ludwieg_tillmann_cf", "h re_theta", 1, null, null, h, reTheta);
    }
    /** Propagates uncertainty through ludwieg_tillmann_cf: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult ludwiegTillmannCfPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("ludwieg_tillmann_cf", "h re_theta", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through mach_from_impact_pressure: one measured value per real input, in plain order, no correlation.
     * @param qc the measured impact pressure
     * @param staticPressure the measured static pressure
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult machFromImpactPressure(Measured qc, Measured staticPressure) {
        return measured("mach_from_impact_pressure", "qc static_pressure", 1, null, null, qc, staticPressure);
    }
    /** Propagates uncertainty through mach_from_impact_pressure: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult machFromImpactPressurePropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("mach_from_impact_pressure", "qc static_pressure", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through cas_from_mach: one measured value per real input, in plain order, no correlation.
     * @param mach the measured Mach number
     * @param staticPressure the measured static pressure
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult casFromMach(Measured mach, Measured staticPressure) {
        return measured("cas_from_mach", "mach static_pressure", 1, null, null, mach, staticPressure);
    }
    /** Propagates uncertainty through cas_from_mach: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult casFromMachPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("cas_from_mach", "mach static_pressure", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through tas_from_cas: one measured value per real input, in plain order, no correlation.
     * @param cas the measured calibrated airspeed
     * @param staticPressure the measured static pressure
     * @param temperature the measured static temperature
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult tasFromCas(Measured cas, Measured staticPressure, Measured temperature) {
        return measured("tas_from_cas", "cas static_pressure temperature", 1, null, null, cas, staticPressure, temperature);
    }
    /** Propagates uncertainty through tas_from_cas: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult tasFromCasPropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("tas_from_cas", "cas static_pressure temperature", 1, null, null, values, stdDevs, correlation);
    }
    /** Propagates uncertainty through total_temperature: one measured value per real input, in plain order, no correlation.
     * @param staticTemperature the measured static temperature
     * @param mach the measured Mach number
     * @param recoveryFactor the measured recovery factor
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult totalTemperature(Measured staticTemperature, Measured mach, Measured recoveryFactor) {
        return measured("total_temperature", "static_temperature mach recovery_factor", 1, null, null, staticTemperature, mach, recoveryFactor);
    }
    /** Propagates uncertainty through total_temperature: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
     * @param values the nominal values
     * @param stdDevs the standard deviations
     * @param correlation the correlation matrix or null
     * @return the outputs in plain order with their warnings
     */
    public static UncertainResult totalTemperaturePropagate(double[] values, double[] stdDevs, double[] correlation) {
        return propagate("total_temperature", "static_temperature mach recovery_factor", 1, null, null, values, stdDevs, correlation);
    }
    /** Calls the C cas_from_mach function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double casFromMach(double mach, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("cas_from_mach", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_mach function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float casFromMach(float mach, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("cas_from_mach_f32", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_mach_at_altitude function.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double casFromMachAtAltitude(double mach, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("cas_from_mach_at_altitude", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_mach_at_altitude function in single precision.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float casFromMachAtAltitude(float mach, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("cas_from_mach_at_altitude_f32", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_tas function.
     * @param tas the tas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double casFromTas(double tas, double staticPressure, double temperature) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("cas_from_tas", tas, staticPressure, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_tas function in single precision.
     * @param tas the tas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float casFromTas(float tas, float staticPressure, float temperature) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("cas_from_tas_f32", tas, staticPressure, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_tas_at_altitude function.
     * @param tas the tas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double casFromTasAtAltitude(double tas, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("cas_from_tas_at_altitude", tas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C cas_from_tas_at_altitude function in single precision.
     * @param tas the tas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float casFromTasAtAltitude(float tas, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("cas_from_tas_at_altitude_f32", tas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C compressibility_ratio function.
     * @param mach the mach input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double compressibilityRatio(double mach) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("compressibility_ratio", mach, c.array(out));
            return out[0];
        }
    }
    /** Calls the C compressibility_ratio function in single precision.
     * @param mach the mach input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float compressibilityRatio(float mach) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("compressibility_ratio_f32", mach, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double dynamicPressure(double mach, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("dynamic_pressure", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float dynamicPressure(float mach, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("dynamic_pressure_f32", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_at_altitude function.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double dynamicPressureAtAltitude(double mach, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("dynamic_pressure_at_altitude", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_at_altitude function in single precision.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float dynamicPressureAtAltitude(float mach, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("dynamic_pressure_at_altitude_f32", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_from_tas function.
     * @param tas the tas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double dynamicPressureFromTas(double tas, double density) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("dynamic_pressure_from_tas", tas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_from_tas function in single precision.
     * @param tas the tas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float dynamicPressureFromTas(float tas, float density) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("dynamic_pressure_from_tas_f32", tas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_gamma function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double dynamicPressureGamma(double mach, double staticPressure, double gamma) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("dynamic_pressure_gamma", mach, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C dynamic_pressure_gamma function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float dynamicPressureGamma(float mach, float staticPressure, float gamma) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("dynamic_pressure_gamma_f32", mach, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_cas function.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double easFromCas(double cas, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("eas_from_cas", cas, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_cas function in single precision.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float easFromCas(float cas, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("eas_from_cas_f32", cas, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_cas_at_altitude function.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double easFromCasAtAltitude(double cas, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("eas_from_cas_at_altitude", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_cas_at_altitude function in single precision.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float easFromCasAtAltitude(float cas, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("eas_from_cas_at_altitude_f32", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_mach function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double easFromMach(double mach, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("eas_from_mach", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_mach function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float easFromMach(float mach, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("eas_from_mach_f32", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_tas function.
     * @param tas the tas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double easFromTas(double tas, double density) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("eas_from_tas", tas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C eas_from_tas function in single precision.
     * @param tas the tas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float easFromTas(float tas, float density) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("eas_from_tas_f32", tas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C feet_to_m function.
     * @param feet the feet input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double feetToM(double feet) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("feet_to_m", feet, c.array(out));
            return out[0];
        }
    }
    /** Calls the C feet_to_m function in single precision.
     * @param feet the feet input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float feetToM(float feet) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("feet_to_m_f32", feet, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double impactPressure(double mach, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("impact_pressure", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float impactPressure(float mach, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("impact_pressure_f32", mach, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure_at_altitude function.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double impactPressureAtAltitude(double mach, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("impact_pressure_at_altitude", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure_at_altitude function in single precision.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float impactPressureAtAltitude(float mach, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("impact_pressure_at_altitude_f32", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure_gamma function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double impactPressureGamma(double mach, double staticPressure, double gamma) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("impact_pressure_gamma", mach, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C impact_pressure_gamma function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float impactPressureGamma(float mach, float staticPressure, float gamma) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("impact_pressure_gamma_f32", mach, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kinematic_viscosity function.
     * @param mu the mu input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double kinematicViscosity(double mu, double density) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("kinematic_viscosity", mu, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C kinematic_viscosity function in single precision.
     * @param mu the mu input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float kinematicViscosity(float mu, float density) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("kinematic_viscosity_f32", mu, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C knots_to_ms function.
     * @param knots the knots input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double knotsToMs(double knots) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("knots_to_ms", knots, c.array(out));
            return out[0];
        }
    }
    /** Calls the C knots_to_ms function in single precision.
     * @param knots the knots input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float knotsToMs(float knots) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("knots_to_ms_f32", knots, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_cas function.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double machFromCas(double cas, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("mach_from_cas", cas, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_cas function in single precision.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float machFromCas(float cas, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("mach_from_cas_f32", cas, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_cas_at_altitude function.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double machFromCasAtAltitude(double cas, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("mach_from_cas_at_altitude", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_cas_at_altitude function in single precision.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float machFromCasAtAltitude(float cas, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("mach_from_cas_at_altitude_f32", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_impact_pressure function.
     * @param qc the qc input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double machFromImpactPressure(double qc, double staticPressure) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("mach_from_impact_pressure", qc, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_impact_pressure function in single precision.
     * @param qc the qc input in SI units
     * @param staticPressure the static pressure input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float machFromImpactPressure(float qc, float staticPressure) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("mach_from_impact_pressure_f32", qc, staticPressure, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_impact_pressure_gamma function.
     * @param qc the qc input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double machFromImpactPressureGamma(double qc, double staticPressure, double gamma) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("mach_from_impact_pressure_gamma", qc, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_impact_pressure_gamma function in single precision.
     * @param qc the qc input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param gamma the gamma input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float machFromImpactPressureGamma(float qc, float staticPressure, float gamma) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("mach_from_impact_pressure_gamma_f32", qc, staticPressure, gamma, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_tas function.
     * @param tas the tas input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double machFromTas(double tas, double temperature) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("mach_from_tas", tas, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C mach_from_tas function in single precision.
     * @param tas the tas input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float machFromTas(float tas, float temperature) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("mach_from_tas_f32", tas, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C reynolds_number function.
     * @param density the density input in SI units
     * @param speed the speed input in SI units
     * @param length the length input in SI units
     * @param mu the mu input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double reynoldsNumber(double density, double speed, double length, double mu) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("reynolds_number", density, speed, length, mu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C reynolds_number function in single precision.
     * @param density the density input in SI units
     * @param speed the speed input in SI units
     * @param length the length input in SI units
     * @param mu the mu input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float reynoldsNumber(float density, float speed, float length, float mu) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("reynolds_number_f32", density, speed, length, mu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C reynolds_per_length function.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @param mu the mu input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double reynoldsPerLength(double mach, double staticPressure, double temperature, double mu) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("reynolds_per_length", mach, staticPressure, temperature, mu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C reynolds_per_length function in single precision.
     * @param mach the mach input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @param mu the mu input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float reynoldsPerLength(float mach, float staticPressure, float temperature, float mu) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("reynolds_per_length_f32", mach, staticPressure, temperature, mu, c.array(out));
            return out[0];
        }
    }
    /** Calls the C static_temperature function.
     * @param totalTemperature the total temperature input in SI units
     * @param mach the mach input in SI units
     * @param recoveryFactor the recovery factor input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double staticTemperature(double totalTemperature, double mach, double recoveryFactor) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("static_temperature", totalTemperature, mach, recoveryFactor, c.array(out));
            return out[0];
        }
    }
    /** Calls the C static_temperature function in single precision.
     * @param totalTemperature the total temperature input in SI units
     * @param mach the mach input in SI units
     * @param recoveryFactor the recovery factor input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float staticTemperature(float totalTemperature, float mach, float recoveryFactor) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("static_temperature_f32", totalTemperature, mach, recoveryFactor, c.array(out));
            return out[0];
        }
    }
    /** Calls the C sutherland_viscosity function.
     * @param t the t input in SI units
     * @param muRef the mu ref input in SI units
     * @param tRef the t ref input in SI units
     * @param s the s input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double sutherlandViscosity(double t, double muRef, double tRef, double s) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("sutherland_viscosity", t, muRef, tRef, s, c.array(out));
            return out[0];
        }
    }
    /** Calls the C sutherland_viscosity function in single precision.
     * @param t the t input in SI units
     * @param muRef the mu ref input in SI units
     * @param tRef the t ref input in SI units
     * @param s the s input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float sutherlandViscosity(float t, float muRef, float tRef, float s) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("sutherland_viscosity_f32", t, muRef, tRef, s, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_cas function.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double tasFromCas(double cas, double staticPressure, double temperature) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("tas_from_cas", cas, staticPressure, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_cas function in single precision.
     * @param cas the cas input in SI units
     * @param staticPressure the static pressure input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float tasFromCas(float cas, float staticPressure, float temperature) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("tas_from_cas_f32", cas, staticPressure, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_cas_at_altitude function.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double tasFromCasAtAltitude(double cas, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("tas_from_cas_at_altitude", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_cas_at_altitude function in single precision.
     * @param cas the cas input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float tasFromCasAtAltitude(float cas, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("tas_from_cas_at_altitude_f32", cas, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_eas function.
     * @param eas the eas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double tasFromEas(double eas, double density) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("tas_from_eas", eas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_eas function in single precision.
     * @param eas the eas input in SI units
     * @param density the density input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float tasFromEas(float eas, float density) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("tas_from_eas_f32", eas, density, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_mach function.
     * @param mach the mach input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double tasFromMach(double mach, double temperature) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("tas_from_mach", mach, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_mach function in single precision.
     * @param mach the mach input in SI units
     * @param temperature the temperature input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float tasFromMach(float mach, float temperature) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("tas_from_mach_f32", mach, temperature, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_mach_at_altitude function.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double tasFromMachAtAltitude(double mach, double altitude) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("tas_from_mach_at_altitude", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C tas_from_mach_at_altitude function in single precision.
     * @param mach the mach input in SI units
     * @param altitude the altitude input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float tasFromMachAtAltitude(float mach, float altitude) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("tas_from_mach_at_altitude_f32", mach, altitude, c.array(out));
            return out[0];
        }
    }
    /** Calls the C total_temperature function.
     * @param staticTemperature the static temperature input in SI units
     * @param mach the mach input in SI units
     * @param recoveryFactor the recovery factor input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static double totalTemperature(double staticTemperature, double mach, double recoveryFactor) {
        try (var c = new Call()) {
            double[] out = new double[1];
            c.run("total_temperature", staticTemperature, mach, recoveryFactor, c.array(out));
            return out[0];
        }
    }
    /** Calls the C total_temperature function in single precision.
     * @param staticTemperature the static temperature input in SI units
     * @param mach the mach input in SI units
     * @param recoveryFactor the recovery factor input in SI units
     * @return the computed result
     * @throws AeroBasicException when an input is out of range
     */
    public static float totalTemperature(float staticTemperature, float mach, float recoveryFactor) {
        try (var c = new Call()) {
            float[] out = new float[1];
            c.run("total_temperature_f32", staticTemperature, mach, recoveryFactor, c.array(out));
            return out[0];
        }
    }
}
