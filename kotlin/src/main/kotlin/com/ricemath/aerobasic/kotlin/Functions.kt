// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
@file:JvmName("Functions")

package com.ricemath.aerobasic.kotlin

import com.ricemath.aerobasic.AeroBasic
import com.ricemath.aerobasic.Measured
import com.ricemath.aerobasic.UncertainResult

/**
 * Incompressible aerodynamics through the C library; angles are radians and airfoil lengths are chord fractions. */ public final class AeroBasic { private AeroBasic() {} private static final Linker LINKER = Linker.nativeLinker(); private static final SymbolLookup LIBRARY = load(); private static final Map<String, MethodHandle> HANDLES = new ConcurrentHashMap<>(); private static SymbolLookup load() { String file = System.mapLibraryName("ricemath_aero_basic_capi"); String property = System.getProperty("ricemath.aero-basic.lib"); String environment = System.getenv("RICEMATH_AERO_BASIC_LIB"); var failures = new ArrayList<Throwable>(); for (String candidate : new String[] {property, environment}) { if (candidate == null || candidate.isBlank()) continue; try { System.load(Path.of(candidate).toAbsolutePath().toString()); return SymbolLookup.loaderLookup(); } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } } String platform = platform(); try (var input = AeroBasic.class.getResourceAsStream("/native/" + platform + "/" + file)) { if (input != null) { Path dir = Files.createTempDirectory("ricemath-aerobasic-"); Path path = dir.resolve(file); dir.toFile().deleteOnExit(); path.toFile().deleteOnExit(); Files.copy(input, path); try { System.load(path.toAbsolutePath().toString()); return SymbolLookup.loaderLookup(); } finally { // The mapped library stays valid on Unix; Windows keeps it until exit. try { Files.deleteIfExists(path); Files.deleteIfExists(dir); } catch (IOException ignored) { /* deleteOnExit retries */ } } } } catch (IOException | UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } try { System.loadLibrary("ricemath_aero_basic_capi"); return SymbolLookup.loaderLookup(); } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } var error = new UnsatisfiedLinkError("Cannot load " + file + " for platform " + platform + " (jar resource /native/" + platform + "/" + file + " not found or not loadable)" + "; set -Dricemath.aero-basic.lib=/path/to/" + file + " or RICEMATH_AERO_BASIC_LIB, pack the native resource, or use java.library.path"); failures.forEach(error::addSuppressed); throw error; } /** Platform name used for the jar folder: os-arch, or the value of ricemath.aero-basic.platform. */ private static String platform() { String override = System.getProperty("ricemath.aero-basic.platform"); if (override != null && !override.isBlank()) return override; String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT); String arch = System.getProperty("os.arch", "").toLowerCase(Locale.ROOT); os = os.contains("win") ? "windows" : os.contains("mac") || os.contains("darwin") ? "macos" : os.contains("linux") ? "linux" : os.replace(' ', '_'); arch = arch.equals("amd64") || arch.equals("x86_64") ? "x86_64" : arch.equals("arm64") || arch.equals("aarch64") ? "aarch64" : arch; return os + "-" + arch; } private static MemoryLayout layout(Object value) { if (value instanceof Double) return JAVA_DOUBLE; if (value instanceof Float) return JAVA_FLOAT; if (value instanceof Long) return LINKER.canonicalLayouts().get("size_t"); if (value instanceof Integer) return JAVA_INT; if (value instanceof MemorySegment) return ADDRESS; throw new IllegalArgumentException("Unsupported native argument"); } // Required FFM boundary; signatures follow the repository C header.
 * @param temperature the temperature in K
 * @param pressure the pressure in Pa
 * @param density the density in kg/m^3
 * @param speedOfSound the speed of sound in m/s / public record Atmosphere(double temperature, double pressure, double density, double speedOfSound) {} /** Result values in the order of the C output.
 * @param temperature the temperature in K
 * @param pressure the pressure in Pa
 * @param density the density in kg/m^3
 * @param speedOfSound the speed of sound in m/s / public record AtmosphereF(float temperature, float pressure, float density, float speedOfSound) {} /** Half thickness and slope of a NACA 6-series section.
 * @param y the half thickness
 * @param slope the slope / public record Thickness6(double y, double slope) {} /** Single precision half thickness and slope of a NACA 6-series section.
 * @param y the half thickness
 * @param slope the slope / public record Thickness6F(float y, float slope) {} /** Result values in the order of the C output.
 * @param yc the yc component
 * @param slope the slope component / public record Camber(double yc, double slope) {} /** Result values in the order of the C output.
 * @param yc the yc component
 * @param slope the slope component / public record CamberF(float yc, float slope) {} /** Result values in the order of the C output.
 * @param xu the xu component
 * @param yu the yu component
 * @param xl the xl component
 * @param yl the yl component / public record Surface(double xu, double yu, double xl, double yl) {} /** Result values in the order of the C output.
 * @param xu the xu component
 * @param yu the yu component
 * @param xl the xl component
 * @param yl the yl component / public record SurfaceF(float xu, float yu, float xl, float yl) {} /** Result values in the order of the C output.
 * @param x the x component
 * @param value the value component / public record ThicknessMax(double x, double value) {} /** Result values in the order of the C output.
 * @param x the x component
 * @param value the value component / public record ThicknessMaxF(float x, float value) {} /** Result values in the order of the C output.
 * @param x the x component
 * @param y the y component / public record Point(double x, double y) {} /** Result values in the order of the C output.
 * @param x the x component
 * @param y the y component / public record PointF(float x, float y) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param chord the chord component
 * @param gamma the gamma component / public record JoukowskiLift(double cl, double chord, double gamma) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param chord the chord component
 * @param gamma the gamma component / public record JoukowskiLiftF(float cl, float chord, float gamma) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param cdi the cdi component
 * @param e the e component / public record LiftingLine(double cl, double cdi, double e) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param cdi the cdi component
 * @param e the e component / public record LiftingLineF(float cl, float cdi, float e) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param cdi the cdi component / public record WingLift(double cl, double cdi) {} /** Result values in the order of the C output.
 * @param cl the cl component
 * @param cdi the cdi component / public record WingLiftF(float cl, float cdi) {} /** Result values in the order of the C output.
 * @param m the m component
 * @param k1 the k1 component
 * @param k2k1 the k2/k1 component / public record Naca5ReflexConstants(double m, double k1, double k2k1) {} /** Result values in the order of the C output.
 * @param m the m component
 * @param k1 the k1 component
 * @param k2k1 the k2/k1 component / public record Naca5ReflexConstantsF(float m, float k1, float k2k1) {} /** Result values in the order of the C output.
 * @param g the g component
 * @param h the h component / public record Naca6GH(double g, double h) {} /** Result values in the order of the C output.
 * @param g the g component
 * @param h the h component / public record Naca6GHF(float g, float h) {} /** Result values in the order of the C output.
 * @param m the m component
 * @param k1 the k1 component / public record Naca5Constants(double m, double k1) {} /** Result values in the order of the C output.
 * @param m the m component
 * @param k1 the k1 component / public record Naca5ConstantsF(float m, float k1) {} /** Result values in the order of the C output.
 * @param clCirculation the clCirculation component
 * @param clPressure the clPressure component
 * @param cmOrigin the cmOrigin component / public record Panel(double clCirculation, double clPressure, double cmOrigin) {} /** Result values in the order of the C output.
 * @param clCirculation the clCirculation component
 * @param clPressure the clPressure component
 * @param cmOrigin the cmOrigin component / public record PanelF(float clCirculation, float clPressure, float cmOrigin) {} /** Result values in the order of the C output.
 * @param alphaL0 the alphaL0 component
 * @param cl the cl component
 * @param cmLe the cmLe component
 * @param cmC4 the cmC4 component / public record ThinAirfoil(double alphaL0, double cl, double cmLe, double cmC4) {} /** Result values in the order of the C output.
 * @param alphaL0 the alphaL0 component
 * @param cl the cl component
 * @param cmLe the cmLe component
 * @param cmC4 the cmC4 component / public record ThinAirfoilF(float alphaL0, float cl, float cmLe, float cmC4) {} /** Calls the C solve_dense function. See the user page for units and input ranges.
 * @param a mutable flat array in C order
 * @param n the C n argument
 * @return the computed result
 * C function: `rm_aerobasic_solve_dense`.
 */
fun solveDense(a: DoubleArray, n: Int): DoubleArray = AeroBasic.solveDense(a, n)

/**
 * Calls the C solve_dense function. See the user page for units and input ranges.
 * @param a mutable flat array in C order
 * @param n the C n argument
 * @return the computed result
 * C function: `rm_aerobasic_solve_dense_f32`.
 */
fun solveDense(a: FloatArray, n: Int): FloatArray = AeroBasic.solveDense(a, n)

/**
 * Calls the C naca4_thickness function. See the user page for units and input ranges.
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_thickness`.
 */
fun naca4Thickness(t: Double, x: Double, te: Int): Double = AeroBasic.naca4Thickness(t, x, te)

/**
 * Calls the C naca4_thickness function. See the user page for units and input ranges.
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_thickness_f32`.
 */
fun naca4Thickness(t: Float, x: Float, te: Int): Float = AeroBasic.naca4Thickness(t, x, te)

/**
 * Calls the C naca4_camber function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_camber`.
 */
fun naca4Camber(m: Double, p: Double, x: Double): Camber = AeroBasic.naca4Camber(m, p, x)

/**
 * Calls the C naca4_camber function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_camber_f32`.
 */
fun naca4Camber(m: Float, p: Float, x: Float): CamberF = AeroBasic.naca4Camber(m, p, x)

/**
 * Calls the C naca4_surface function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_surface`.
 */
fun naca4Surface(m: Double, p: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Calls the C naca4_surface function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_surface_f32`.
 */
fun naca4Surface(m: Float, p: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Calls the C naca4_thickness_max function. See the user page for units and input ranges.
 * @param t the C t argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_thickness_max`.
 */
fun naca4ThicknessMax(t: Double, te: Int): ThicknessMax = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Calls the C naca4_thickness_max function. See the user page for units and input ranges.
 * @param t the C t argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca4_thickness_max_f32`.
 */
fun naca4ThicknessMax(t: Float, te: Int): ThicknessMaxF = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Calls the C joukowski_point function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param theta the C theta argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_point`.
 */
fun joukowskiPoint(mux: Double, muy: Double, theta: Double): Point = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Calls the C joukowski_point function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param theta the C theta argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_point_f32`.
 */
fun joukowskiPoint(mux: Float, muy: Float, theta: Float): PointF = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Calls the C joukowski_lift function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_lift`.
 */
fun joukowskiLift(mux: Double, muy: Double, alpha: Double): JoukowskiLift = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Calls the C joukowski_lift function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_lift_f32`.
 */
fun joukowskiLift(mux: Float, muy: Float, alpha: Float): JoukowskiLiftF = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Calls the C joukowski_cp function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @param theta the C theta argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_cp`.
 */
fun joukowskiCp(mux: Double, muy: Double, alpha: Double, theta: Double): Double = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Calls the C joukowski_cp function. See the user page for units and input ranges.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @param theta the C theta argument
 * @return the computed result
 * C function: `rm_aerobasic_joukowski_cp_f32`.
 */
fun joukowskiCp(mux: Float, muy: Float, alpha: Float, theta: Float): Float = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
 * @param h the geopotential altitude in m, -5000 to 84852
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_standard_atmosphere`.
 */
fun standardAtmosphere(h: Double): Atmosphere = AeroBasic.standardAtmosphere(h)

/**
 * Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
 * @param h the geopotential altitude in m, -5000 to 84852
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_standard_atmosphere_f32`.
 */
fun standardAtmosphere(h: Float): AtmosphereF = AeroBasic.standardAtmosphere(h)

/**
 * Calls the C geopotential_altitude function.
 * @param z the geometric altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_geopotential_altitude`.
 */
fun geopotentialAltitude(z: Double, r0: Double): Double = AeroBasic.geopotentialAltitude(z, r0)

/**
 * Calls the C geopotential_altitude function.
 * @param z the geometric altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_geopotential_altitude_f32`.
 */
fun geopotentialAltitude(z: Float, r0: Float): Float = AeroBasic.geopotentialAltitude(z, r0)

/**
 * Calls the C geometric_altitude function.
 * @param h the geopotential altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_geometric_altitude`.
 */
fun geometricAltitude(h: Double, r0: Double): Double = AeroBasic.geometricAltitude(h, r0)

/**
 * Calls the C geometric_altitude function.
 * @param h the geopotential altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_geometric_altitude_f32`.
 */
fun geometricAltitude(h: Float, r0: Float): Float = AeroBasic.geometricAltitude(h, r0)

/**
 * Calls the C pressure_altitude function.
 * @param p the standard pressure in Pa
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_pressure_altitude`.
 */
fun pressureAltitude(p: Double): Double = AeroBasic.pressureAltitude(p)

/**
 * Calls the C pressure_altitude function.
 * @param p the standard pressure in Pa
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_pressure_altitude_f32`.
 */
fun pressureAltitude(p: Float): Float = AeroBasic.pressureAltitude(p)

/**
 * Calls the C density_altitude function.
 * @param rho the standard density in kg/m^3
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_density_altitude`.
 */
fun densityAltitude(rho: Double): Double = AeroBasic.densityAltitude(rho)

/**
 * Calls the C density_altitude function.
 * @param rho the standard density in kg/m^3
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_density_altitude_f32`.
 */
fun densityAltitude(rho: Float): Float = AeroBasic.densityAltitude(rho)

/**
 * Calls the C prandtl_glauert function.
 * @param value the incompressible value
 * @param mach the Mach number, below 1
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_prandtl_glauert`.
 */
fun prandtlGlauert(value: Double, mach: Double): Double = AeroBasic.prandtlGlauert(value, mach)

/**
 * Calls the C prandtl_glauert function.
 * @param value the incompressible value
 * @param mach the Mach number, below 1
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_prandtl_glauert_f32`.
 */
fun prandtlGlauert(value: Float, mach: Float): Float = AeroBasic.prandtlGlauert(value, mach)

/**
 * Calls the C lifting_line function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alphaRoot the C alphaRoot argument
 * @param washout the C washout argument
 * @param a0 the C a0 argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_lifting_line`.
 */
fun liftingLine(aspectRatio: Double, taper: Double, alphaRoot: Double, washout: Double, a0: Double, n: Int, work: DoubleArray): LiftingLine = AeroBasic.liftingLine(aspectRatio, taper, alphaRoot, washout, a0, n, work)

/**
 * Calls the C lifting_line function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alphaRoot the C alphaRoot argument
 * @param washout the C washout argument
 * @param a0 the C a0 argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_lifting_line_f32`.
 */
fun liftingLine(aspectRatio: Float, taper: Float, alphaRoot: Float, washout: Float, a0: Float, n: Int, work: FloatArray): LiftingLineF = AeroBasic.liftingLine(aspectRatio, taper, alphaRoot, washout, a0, n, work)

/**
 * Calls the C elliptic_wing function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param a0 the C a0 argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_elliptic_wing`.
 */
fun ellipticWing(aspectRatio: Double, a0: Double, alpha: Double): WingLift = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Calls the C elliptic_wing function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param a0 the C a0 argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_elliptic_wing_f32`.
 */
fun ellipticWing(aspectRatio: Float, a0: Float, alpha: Float): WingLiftF = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Calls the C naca5_constants function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_constants`.
 */
fun naca5Constants(designCl: Double, p: Double): Naca5Constants = AeroBasic.naca5Constants(designCl, p)

/**
 * Calls the C naca5_constants function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_constants_f32`.
 */
fun naca5Constants(designCl: Float, p: Float): Naca5ConstantsF = AeroBasic.naca5Constants(designCl, p)

/**
 * Calls the C naca5_camber function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_camber`.
 */
fun naca5Camber(designCl: Double, p: Double, x: Double): Camber = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Calls the C naca5_camber function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_camber_f32`.
 */
fun naca5Camber(designCl: Float, p: Float, x: Float): CamberF = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Calls the C naca5_surface function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_surface`.
 */
fun naca5Surface(designCl: Double, p: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Calls the C naca5_surface function. See the user page for units and input ranges.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_surface_f32`.
 */
fun naca5Surface(designCl: Float, p: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Calls the C naca5_reflex_constants function. See the user page for units and input ranges.
 * @param designation the C designation argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_reflex_constants`.
 */
fun naca5ReflexConstants(designation: Int): Naca5ReflexConstants = AeroBasic.naca5ReflexConstants(designation)

/**
 * Calls the C naca5_reflex_constants function and fills a caller array, so that the argument types name the precision.
 * @param designation the C designation argument
 * @param out the array that receives m, k1 and k2/k1 (3 values)
 * C function: `rm_aerobasic_naca5_reflex_constants`.
 */
fun naca5ReflexConstants(designation: Int, out: DoubleArray) = AeroBasic.naca5ReflexConstants(designation, out)

/**
 * Calls the C naca5_reflex_constants_f32 function. The single precision form fills a caller array, because the arguments alone do not tell the precision.
 * @param designation the C designation argument
 * @param out the array that receives m, k1 and k2/k1 (3 values)
 * C function: `rm_aerobasic_naca5_reflex_constants_f32`.
 */
fun naca5ReflexConstants(designation: Int, out: FloatArray) = AeroBasic.naca5ReflexConstants(designation, out)

/**
 * Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_reflex_camber`.
 */
fun naca5ReflexCamber(designation: Int, designCl: Double, x: Double): Camber = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_reflex_camber_f32`.
 */
fun naca5ReflexCamber(designation: Int, designCl: Float, x: Float): CamberF = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_reflex_surface`.
 */
fun naca5ReflexSurface(designation: Int, designCl: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 * C function: `rm_aerobasic_naca5_reflex_surface_f32`.
 */
fun naca5ReflexSurface(designation: Int, designCl: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Calls the C naca6_mean_line function. See the user page for units and input ranges.
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_mean_line`.
 */
fun naca6MeanLine(a: Double, designCl: Double, x: Double): Camber = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Calls the C naca6_mean_line function. See the user page for units and input ranges.
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_mean_line_f32`.
 */
fun naca6MeanLine(a: Float, designCl: Float, x: Float): CamberF = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_thickness`.
 */
fun naca6Thickness(family: Int, t: Double, x: Double): Thickness6 = AeroBasic.naca6Thickness(family, t, x)

/**
 * Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_thickness_f32`.
 */
fun naca6Thickness(family: Int, t: Float, x: Float): Thickness6F = AeroBasic.naca6Thickness(family, t, x)

/**
 * Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_thickness_max`.
 */
fun naca6ThicknessMax(family: Int): Double = AeroBasic.naca6ThicknessMax(family)

/**
 * Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_thickness_max`.
 */
fun naca6ThicknessMaxF32(family: Int): Float = AeroBasic.naca6ThicknessMaxF32(family)

/**
 * Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_leading_edge_radius`.
 */
fun naca6LeadingEdgeRadius(family: Int, t: Double): Double = AeroBasic.naca6LeadingEdgeRadius(family, t)

/**
 * Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_leading_edge_radius_f32`.
 */
fun naca6LeadingEdgeRadius(family: Int, t: Float): Float = AeroBasic.naca6LeadingEdgeRadius(family, t)

/**
 * Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_surface`.
 */
fun naca6Surface(family: Int, t: Double, a: Double, designCl: Double, x: Double): Surface = AeroBasic.naca6Surface(family, t, a, designCl, x)

/**
 * Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * @param family the C family argument
 * @param t the C t argument
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_surface_f32`.
 */
fun naca6Surface(family: Int, t: Float, a: Float, designCl: Float, x: Float): SurfaceF = AeroBasic.naca6Surface(family, t, a, designCl, x)

/**
 * Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
 * @param a the C a argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_mean_line_g_h`.
 */
fun naca6MeanLineGH(a: Double): Naca6GH = AeroBasic.naca6MeanLineGH(a)

/**
 * Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
 * @param a the C a argument
 * @return the computed result
 * C function: `rm_aerobasic_naca6_mean_line_g_h_f32`.
 */
fun naca6MeanLineGH(a: Float): Naca6GHF = AeroBasic.naca6MeanLineGH(a)

/**
 * Calls the C naca4_nodes function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param te the C te argument
 * @param out mutable flat array in C order
 * C function: `rm_aerobasic_naca4_nodes`.
 */
fun naca4Nodes(m: Double, p: Double, t: Double, te: Int, out: DoubleArray) = AeroBasic.naca4Nodes(m, p, t, te, out)

/**
 * Calls the C naca4_nodes function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param te the C te argument
 * @param out mutable flat array in C order
 * C function: `rm_aerobasic_naca4_nodes_f32`.
 */
fun naca4Nodes(m: Float, p: Float, t: Float, te: Int, out: FloatArray) = AeroBasic.naca4Nodes(m, p, t, te, out)

/**
 * Calls the C hess_smith function. See the user page for units and input ranges.
 * @param nodes mutable flat array in C order
 * @param alpha the C alpha argument
 * @param work mutable flat array in C order
 * @param cp mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_hess_smith`.
 */
fun hessSmith(nodes: DoubleArray, alpha: Double, work: DoubleArray, cp: DoubleArray): Panel = AeroBasic.hessSmith(nodes, alpha, work, cp)

/**
 * Calls the C hess_smith function. See the user page for units and input ranges.
 * @param nodes mutable flat array in C order
 * @param alpha the C alpha argument
 * @param work mutable flat array in C order
 * @param cp mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_hess_smith_f32`.
 */
fun hessSmith(nodes: FloatArray, alpha: Float, work: FloatArray, cp: FloatArray): PanelF = AeroBasic.hessSmith(nodes, alpha, work, cp)

/**
 * Calls the C thin_naca4 function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_thin_naca4`.
 */
fun thinNaca4(m: Double, p: Double, alpha: Double): ThinAirfoil = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Calls the C thin_naca4 function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param alpha the C alpha argument
 * @return the computed result
 * C function: `rm_aerobasic_thin_naca4_f32`.
 */
fun thinNaca4(m: Float, p: Float, alpha: Float): ThinAirfoilF = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param n the C n argument
 * @return the computed result
 * C function: `rm_aerobasic_thin_naca4_fourier`.
 */
fun thinNaca4Fourier(m: Double, p: Double, n: Int): Double = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
 * @param m the C m argument
 * @param p the C p argument
 * @param n the C n argument
 * @return the computed result
 * C function: `rm_aerobasic_thin_naca4_fourier_f32`.
 */
fun thinNaca4Fourier(m: Float, p: Float, n: Int): Float = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Calls the C vlm function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param sweep the C sweep argument
 * @param alpha the C alpha argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_vlm`.
 */
fun vlm(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, n: Int, work: DoubleArray): WingLift = AeroBasic.vlm(aspectRatio, taper, sweep, alpha, n, work)

/**
 * Calls the C vlm function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param sweep the C sweep argument
 * @param alpha the C alpha argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 * C function: `rm_aerobasic_vlm_f32`.
 */
fun vlm(aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, n: Int, work: FloatArray): WingLiftF = AeroBasic.vlm(aspectRatio, taper, sweep, alpha, n, work)

/**
 * Strip spacing of the general vortex lattice: C code 0 or 1. */ public enum Spacing { /** Equal strip widths. */ EQUAL, /** Cosine spacing, narrow strips at the tips. */ COSINE } /** Section lift curve for the nonlinear lifting line. */
 * @param station zero-based station index
 * @param angle effective angle in radians
 * @return the dimensionless section lift / double lift(int station, double angle); } /** Single-precision section lift curve. */
 * @param station zero-based station index
 * @param angle effective angle in radians
 * @return the dimensionless section lift / float lift(int station, float angle); } /** Lift, induced drag and a moment coefficient.
 * @param cl lift coefficient
 * @param cdi induced drag coefficient
 * @param moment pitching moment (vortex lattice) or rolling moment (lifting line) / public record WingMoment(double cl, double cdi, double moment) {} /** Single-precision {
 * @param cl lift coefficient
 * @param cdi induced drag coefficient
 * @param moment moment coefficient / public record WingMomentF(float cl, float cdi, float moment) {} private static final class Upcall { final Section d; final SectionF f; Throwable error; Upcall(Section d, SectionF f) { this.d = d; this.f = f; } // No exception crosses the C call: it is kept, NaN is returned and the core reports NotFinite. double callD(long station, double angle, MemorySegment ctx) { try { return d.lift(Math.toIntExact(station), angle); } catch (Throwable e) { error = e; return Double.NaN; } } float callF(long station, float angle, MemorySegment ctx) { try { return f.lift(Math.toIntExact(station), angle); } catch (Throwable e) { error = e; return Float.NaN; } } } // Required FFM boundary: the C function pointer for a Java callback.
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
 * C function: `rm_aerobasic_vlm_general`.
 */
fun vlmGeneral(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, strips: Int, rows: Int, spacing: Spacing, dihedral: Double, camberSlope: DoubleArray, momentRef: DoubleArray, work: DoubleArray): WingMoment = AeroBasic.vlmGeneral(aspectRatio, taper, sweep, alpha, strips, rows, spacing, dihedral, camberSlope, momentRef, work)

/**
 * Calls the C vlm_general function. See the user page for units and input ranges.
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
 * C function: `rm_aerobasic_vlm_general_f32`.
 */
fun vlmGeneral(aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, strips: Int, rows: Int, spacing: Spacing, dihedral: Float, camberSlope: FloatArray, momentRef: FloatArray, work: FloatArray): WingMomentF = AeroBasic.vlmGeneral(aspectRatio, taper, sweep, alpha, strips, rows, spacing, dihedral, camberSlope, momentRef, work)

/**
 * Calls the C lifting_line_general function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param a0 section lift slope per radian
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 * C function: `rm_aerobasic_lifting_line_general`.
 */
fun liftingLineGeneral(aspectRatio: Double, taper: Double, alpha: DoubleArray, a0: Double, work: DoubleArray): WingMoment = AeroBasic.liftingLineGeneral(aspectRatio, taper, alpha, a0, work)

/**
 * Calls the C lifting_line_general function. See the user page for units and input ranges.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param a0 section lift slope per radian
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 * C function: `rm_aerobasic_lifting_line_general_f32`.
 */
fun liftingLineGeneral(aspectRatio: Float, taper: Float, alpha: FloatArray, a0: Float, work: FloatArray): WingMomentF = AeroBasic.liftingLineGeneral(aspectRatio, taper, alpha, a0, work)

/**
 * Calls the C lifting_line_nonlinear function. See the user page for units and input ranges. An exception thrown by the section function is kept and thrown again after the C call.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param section the section lift curve
 * @param damping update damping in (0, 1]
 * @param tolerance residual tolerance, above 0
 * @param maxSteps the most residual evaluations
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 * C function: `rm_aerobasic_lifting_line_nonlinear`.
 */
fun liftingLineNonlinear(aspectRatio: Double, taper: Double, alpha: DoubleArray, section: Section, damping: Double, tolerance: Double, maxSteps: Int, work: DoubleArray): WingMoment = AeroBasic.liftingLineNonlinear(aspectRatio, taper, alpha, section, damping, tolerance, maxSteps, work)

/**
 * Calls the C lifting_line_nonlinear function. See the user page for units and input ranges. An exception thrown by the section function is kept and thrown again after the C call.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param section the section lift curve
 * @param damping update damping in (0, 1]
 * @param tolerance residual tolerance, above 0
 * @param maxSteps the most residual evaluations
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 * C function: `rm_aerobasic_lifting_line_nonlinear_f32`.
 */
fun liftingLineNonlinear(aspectRatio: Float, taper: Float, alpha: FloatArray, section: SectionF, damping: Float, tolerance: Float, maxSteps: Int, work: FloatArray): WingMomentF = AeroBasic.liftingLineNonlinear(aspectRatio, taper, alpha, section, damping, tolerance, maxSteps, work)

/**
 * Calls the C thwaites_theta function. See the user page for units and input ranges.
 * @param x mutable flat array in C order
 * @param u mutable flat array in C order
 * @param nu the C nu argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_theta`.
 */
fun thwaitesTheta(x: DoubleArray, u: DoubleArray, nu: Double): Double = AeroBasic.thwaitesTheta(x, u, nu)

/**
 * Calls the C thwaites_theta function. See the user page for units and input ranges.
 * @param x mutable flat array in C order
 * @param u mutable flat array in C order
 * @param nu the C nu argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_theta_f32`.
 */
fun thwaitesTheta(x: FloatArray, u: FloatArray, nu: Float): Float = AeroBasic.thwaitesTheta(x, u, nu)

/**
 * Calls the C thwaites_lambda function. See the user page for units and input ranges.
 * @param theta the C theta argument
 * @param nu the C nu argument
 * @param dudx the C dudx argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_lambda`.
 */
fun thwaitesLambda(theta: Double, nu: Double, dudx: Double): Double = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Calls the C thwaites_lambda function. See the user page for units and input ranges.
 * @param theta the C theta argument
 * @param nu the C nu argument
 * @param dudx the C dudx argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_lambda_f32`.
 */
fun thwaitesLambda(theta: Float, nu: Float, dudx: Float): Float = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Calls the C thwaites_l_cb function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_l_cb`.
 */
fun thwaitesLCb(lambda: Double): Double = AeroBasic.thwaitesLCb(lambda)

/**
 * Calls the C thwaites_l_cb function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_l_cb_f32`.
 */
fun thwaitesLCb(lambda: Float): Float = AeroBasic.thwaitesLCb(lambda)

/**
 * Calls the C thwaites_h_cb function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_h_cb`.
 */
fun thwaitesHCb(lambda: Double): Double = AeroBasic.thwaitesHCb(lambda)

/**
 * Calls the C thwaites_h_cb function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_thwaites_h_cb_f32`.
 */
fun thwaitesHCb(lambda: Float): Float = AeroBasic.thwaitesHCb(lambda)

/**
 * Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_delta_star_ratio`.
 */
fun kpDeltaStarRatio(lambda: Double): Double = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_delta_star_ratio_f32`.
 */
fun kpDeltaStarRatio(lambda: Float): Float = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Calls the C kp_theta_ratio function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_theta_ratio`.
 */
fun kpThetaRatio(lambda: Double): Double = AeroBasic.kpThetaRatio(lambda)

/**
 * Calls the C kp_theta_ratio function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_theta_ratio_f32`.
 */
fun kpThetaRatio(lambda: Float): Float = AeroBasic.kpThetaRatio(lambda)

/**
 * Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_wall_shear_parameter`.
 */
fun kpWallShearParameter(lambda: Double): Double = AeroBasic.kpWallShearParameter(lambda)

/**
 * Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
 * @param lambda the C lambda argument
 * @return the computed result
 * C function: `rm_aerobasic_kp_wall_shear_parameter_f32`.
 */
fun kpWallShearParameter(lambda: Float): Float = AeroBasic.kpWallShearParameter(lambda)

/**
 * Calls the C head_h1_cb function. See the user page for units and input ranges.
 * @param h the C h argument
 * @return the computed result
 * C function: `rm_aerobasic_head_h1_cb`.
 */
fun headH1Cb(h: Double): Double = AeroBasic.headH1Cb(h)

/**
 * Calls the C head_h1_cb function. See the user page for units and input ranges.
 * @param h the C h argument
 * @return the computed result
 * C function: `rm_aerobasic_head_h1_cb_f32`.
 */
fun headH1Cb(h: Float): Float = AeroBasic.headH1Cb(h)

/**
 * Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
 * @param h1 the C h1 argument
 * @return the computed result
 * C function: `rm_aerobasic_head_entrainment_f_cb`.
 */
fun headEntrainmentFCb(h1: Double): Double = AeroBasic.headEntrainmentFCb(h1)

/**
 * Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
 * @param h1 the C h1 argument
 * @return the computed result
 * C function: `rm_aerobasic_head_entrainment_f_cb_f32`.
 */
fun headEntrainmentFCb(h1: Float): Float = AeroBasic.headEntrainmentFCb(h1)

/**
 * Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
 * @param h the C h argument
 * @param reTheta the C reTheta argument
 * @return the computed result
 * C function: `rm_aerobasic_ludwieg_tillmann_cf`.
 */
fun ludwiegTillmannCf(h: Double, reTheta: Double): Double = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
 * @param h the C h argument
 * @param reTheta the C reTheta argument
 * @return the computed result
 * C function: `rm_aerobasic_ludwieg_tillmann_cf_f32`.
 */
fun ludwiegTillmannCf(h: Float, reTheta: Float): Float = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Decodes a packed C error code.
 * @param code the packed error code
 * @return the error kind
 * C function: `rm_aerobasic_error_kind`.
 */
fun errorKind(code: Int): ErrorKind = AeroBasic.errorKind(code)

/**
 * Returns the C error name.
 * @param code the packed error code
 * @return the error kind name / // The C API returns a static zero-terminated string.
 * @return the version / // The C API returns a static zero-terminated string.
 * @param te the exact te
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca4_thickness_u`.
 */
fun naca4Thickness(t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca4Thickness(t, x, te)

/**
 * Propagates uncertainty through naca4_thickness: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca4_thickness_propagate`.
 */
fun naca4ThicknessPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4ThicknessPropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca4_camber: one measured value per real input, in plain order, no correlation.
 * @param m the measured m
 * @param p the measured p
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca4_camber_u`.
 */
fun naca4Camber(m: Measured, p: Measured, x: Measured): UncertainResult = AeroBasic.naca4Camber(m, p, x)

/**
 * Propagates uncertainty through naca4_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca4_camber_propagate`.
 */
fun naca4CamberPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca4CamberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca4_surface: one measured value per real input, in plain order, no correlation.
 * @param te the exact te
 * @param m the measured m
 * @param p the measured p
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca4_surface_u`.
 */
fun naca4Surface(m: Measured, p: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Propagates uncertainty through naca4_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca4_surface_propagate`.
 */
fun naca4SurfacePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4SurfacePropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca4_thickness_max: one measured value per real input, in plain order, no correlation.
 * @param te the exact te
 * @param t the measured t
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca4_thickness_max_u`.
 */
fun naca4ThicknessMax(t: Measured, te: Int): UncertainResult = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Propagates uncertainty through naca4_thickness_max: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca4_thickness_max_propagate`.
 */
fun naca4ThicknessMaxPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4ThicknessMaxPropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through joukowski_point: one measured value per real input, in plain order, no correlation.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param theta the measured theta
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_joukowski_point_u`.
 */
fun joukowskiPoint(mux: Measured, muy: Measured, theta: Measured): UncertainResult = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Propagates uncertainty through joukowski_point: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_joukowski_point_propagate`.
 */
fun joukowskiPointPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiPointPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through joukowski_lift: one measured value per real input, in plain order, no correlation.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_joukowski_lift_u`.
 */
fun joukowskiLift(mux: Measured, muy: Measured, alpha: Measured): UncertainResult = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Propagates uncertainty through joukowski_lift: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_joukowski_lift_propagate`.
 */
fun joukowskiLiftPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiLiftPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through joukowski_cp: one measured value per real input, in plain order, no correlation.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param alpha the measured alpha
 * @param theta the measured theta
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_joukowski_cp_u`.
 */
fun joukowskiCp(mux: Measured, muy: Measured, alpha: Measured, theta: Measured): UncertainResult = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Propagates uncertainty through joukowski_cp: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_joukowski_cp_propagate`.
 */
fun joukowskiCpPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiCpPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through elliptic_wing: one measured value per real input, in plain order, no correlation.
 * @param aspectRatio the measured aspectRatio
 * @param a0 the measured a0
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_elliptic_wing_u`.
 */
fun ellipticWing(aspectRatio: Measured, a0: Measured, alpha: Measured): UncertainResult = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Propagates uncertainty through elliptic_wing: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_elliptic_wing_propagate`.
 */
fun ellipticWingPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.ellipticWingPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_constants: one measured value per real input, in plain order, no correlation.
 * @param designCl the measured designCl
 * @param p the measured p
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca5_constants_u`.
 */
fun naca5Constants(designCl: Measured, p: Measured): UncertainResult = AeroBasic.naca5Constants(designCl, p)

/**
 * Propagates uncertainty through naca5_constants: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca5_constants_propagate`.
 */
fun naca5ConstantsPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5ConstantsPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_camber: one measured value per real input, in plain order, no correlation.
 * @param designCl the measured designCl
 * @param p the measured p
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca5_camber_u`.
 */
fun naca5Camber(designCl: Measured, p: Measured, x: Measured): UncertainResult = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Propagates uncertainty through naca5_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca5_camber_propagate`.
 */
fun naca5CamberPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5CamberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_surface: one measured value per real input, in plain order, no correlation.
 * @param te the exact te
 * @param designCl the measured designCl
 * @param p the measured p
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca5_surface_u`.
 */
fun naca5Surface(designCl: Measured, p: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Propagates uncertainty through naca5_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca5_surface_propagate`.
 */
fun naca5SurfacePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca5SurfacePropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca5_reflex_camber: one measured value per real input, in plain order, no correlation.
 * @param designation the exact designation
 * @param designCl the measured designCl
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca5_reflex_camber_u`.
 */
fun naca5ReflexCamber(designation: Int, designCl: Measured, x: Measured): UncertainResult = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Propagates uncertainty through naca5_reflex_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param designation the exact designation
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca5_reflex_camber_propagate`.
 */
fun naca5ReflexCamberPropagate(designation: Int, values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5ReflexCamberPropagate(designation, values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_reflex_surface: one measured value per real input, in plain order, no correlation.
 * @param designation the exact designation
 * @param te the exact te
 * @param designCl the measured designCl
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca5_reflex_surface_u`.
 */
fun naca5ReflexSurface(designation: Int, designCl: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Propagates uncertainty through naca5_reflex_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param designation the exact designation
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca5_reflex_surface_propagate`.
 */
fun naca5ReflexSurfacePropagate(designation: Int, values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca5ReflexSurfacePropagate(designation, values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca6_mean_line: one measured value per real input, in plain order, no correlation.
 * @param a the measured a
 * @param designCl the measured designCl
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca6_mean_line_u`.
 */
fun naca6MeanLine(a: Measured, designCl: Measured, x: Measured): UncertainResult = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Propagates uncertainty through naca6_mean_line: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca6_mean_line_propagate`.
 */
fun naca6MeanLinePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca6MeanLinePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca6_mean_line_g_h: one measured value per real input, in plain order, no correlation.
 * @param a the measured a
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_naca6_mean_line_g_h_u`.
 */
fun naca6MeanLineGH(a: Measured): UncertainResult = AeroBasic.naca6MeanLineGH(a)

/**
 * Propagates uncertainty through naca6_mean_line_g_h: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_naca6_mean_line_g_h_propagate`.
 */
fun naca6MeanLineGHPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca6MeanLineGHPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thin_naca4: one measured value per real input, in plain order, no correlation.
 * @param m the measured m
 * @param p the measured p
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_thin_naca4_u`.
 */
fun thinNaca4(m: Measured, p: Measured, alpha: Measured): UncertainResult = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Propagates uncertainty through thin_naca4: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_thin_naca4_propagate`.
 */
fun thinNaca4Propagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thinNaca4Propagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thin_naca4_fourier: one measured value per real input, in plain order, no correlation.
 * @param n the exact n
 * @param m the measured m
 * @param p the measured p
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_thin_naca4_fourier_u`.
 */
fun thinNaca4Fourier(m: Measured, p: Measured, n: Int): UncertainResult = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Propagates uncertainty through thin_naca4_fourier: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param n the exact n
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_thin_naca4_fourier_propagate`.
 */
fun thinNaca4FourierPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, n: Int): UncertainResult = AeroBasic.thinNaca4FourierPropagate(values, stdDevs, correlation, n)

/**
 * Propagates uncertainty through thwaites_lambda: one measured value per real input, in plain order, no correlation.
 * @param theta the measured theta
 * @param nu the measured nu
 * @param dudx the measured dudx
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_thwaites_lambda_u`.
 */
fun thwaitesLambda(theta: Measured, nu: Measured, dudx: Measured): UncertainResult = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Propagates uncertainty through thwaites_lambda: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_thwaites_lambda_propagate`.
 */
fun thwaitesLambdaPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesLambdaPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thwaites_l_cb: one measured value per real input, in plain order, no correlation.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_thwaites_l_cb_u`.
 */
fun thwaitesLCb(lambda: Measured): UncertainResult = AeroBasic.thwaitesLCb(lambda)

/**
 * Propagates uncertainty through thwaites_l_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_thwaites_l_cb_propagate`.
 */
fun thwaitesLCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesLCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thwaites_h_cb: one measured value per real input, in plain order, no correlation.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_thwaites_h_cb_u`.
 */
fun thwaitesHCb(lambda: Measured): UncertainResult = AeroBasic.thwaitesHCb(lambda)

/**
 * Propagates uncertainty through thwaites_h_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_thwaites_h_cb_propagate`.
 */
fun thwaitesHCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesHCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_delta_star_ratio: one measured value per real input, in plain order, no correlation.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_kp_delta_star_ratio_u`.
 */
fun kpDeltaStarRatio(lambda: Measured): UncertainResult = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Propagates uncertainty through kp_delta_star_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_kp_delta_star_ratio_propagate`.
 */
fun kpDeltaStarRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpDeltaStarRatioPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_theta_ratio: one measured value per real input, in plain order, no correlation.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_kp_theta_ratio_u`.
 */
fun kpThetaRatio(lambda: Measured): UncertainResult = AeroBasic.kpThetaRatio(lambda)

/**
 * Propagates uncertainty through kp_theta_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_kp_theta_ratio_propagate`.
 */
fun kpThetaRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpThetaRatioPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_wall_shear_parameter: one measured value per real input, in plain order, no correlation.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_kp_wall_shear_parameter_u`.
 */
fun kpWallShearParameter(lambda: Measured): UncertainResult = AeroBasic.kpWallShearParameter(lambda)

/**
 * Propagates uncertainty through kp_wall_shear_parameter: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_kp_wall_shear_parameter_propagate`.
 */
fun kpWallShearParameterPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpWallShearParameterPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through head_h1_cb: one measured value per real input, in plain order, no correlation.
 * @param h the measured h
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_head_h1_cb_u`.
 */
fun headH1Cb(h: Measured): UncertainResult = AeroBasic.headH1Cb(h)

/**
 * Propagates uncertainty through head_h1_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_head_h1_cb_propagate`.
 */
fun headH1CbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.headH1CbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through head_entrainment_f_cb: one measured value per real input, in plain order, no correlation.
 * @param h1 the measured h1
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_head_entrainment_f_cb_u`.
 */
fun headEntrainmentFCb(h1: Measured): UncertainResult = AeroBasic.headEntrainmentFCb(h1)

/**
 * Propagates uncertainty through head_entrainment_f_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_head_entrainment_f_cb_propagate`.
 */
fun headEntrainmentFCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.headEntrainmentFCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through ludwieg_tillmann_cf: one measured value per real input, in plain order, no correlation.
 * @param h the measured h
 * @param reTheta the measured reTheta
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_ludwieg_tillmann_cf_u`.
 */
fun ludwiegTillmannCf(h: Measured, reTheta: Measured): UncertainResult = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Propagates uncertainty through ludwieg_tillmann_cf: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_ludwieg_tillmann_cf_propagate`.
 */
fun ludwiegTillmannCfPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.ludwiegTillmannCfPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through mach_from_impact_pressure: one measured value per real input, in plain order, no correlation.
 * @param qc the measured impact pressure
 * @param staticPressure the measured static pressure
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_mach_from_impact_pressure_u`.
 */
fun machFromImpactPressure(qc: Measured, staticPressure: Measured): UncertainResult = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Propagates uncertainty through mach_from_impact_pressure: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_mach_from_impact_pressure_propagate`.
 */
fun machFromImpactPressurePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.machFromImpactPressurePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through cas_from_mach: one measured value per real input, in plain order, no correlation.
 * @param mach the measured Mach number
 * @param staticPressure the measured static pressure
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_cas_from_mach_u`.
 */
fun casFromMach(mach: Measured, staticPressure: Measured): UncertainResult = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Propagates uncertainty through cas_from_mach: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_cas_from_mach_propagate`.
 */
fun casFromMachPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.casFromMachPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through tas_from_cas: one measured value per real input, in plain order, no correlation.
 * @param cas the measured calibrated airspeed
 * @param staticPressure the measured static pressure
 * @param temperature the measured static temperature
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_tas_from_cas_u`.
 */
fun tasFromCas(cas: Measured, staticPressure: Measured, temperature: Measured): UncertainResult = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Propagates uncertainty through tas_from_cas: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_tas_from_cas_propagate`.
 */
fun tasFromCasPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.tasFromCasPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through total_temperature: one measured value per real input, in plain order, no correlation.
 * @param staticTemperature the measured static temperature
 * @param mach the measured Mach number
 * @param recoveryFactor the measured recovery factor
 * @return the outputs in plain order with their warnings
 * C function: `rm_aero_basic_total_temperature_u`.
 */
fun totalTemperature(staticTemperature: Measured, mach: Measured, recoveryFactor: Measured): UncertainResult = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)

/**
 * Propagates uncertainty through total_temperature: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 * C function: `rm_aerobasic_total_temperature_propagate`.
 */
fun totalTemperaturePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.totalTemperaturePropagate(values, stdDevs, correlation)

/**
 * Calls the C cas_from_mach function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_mach`.
 */
fun casFromMach(mach: Double, staticPressure: Double): Double = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Calls the C cas_from_mach function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_mach_f32`.
 */
fun casFromMach(mach: Float, staticPressure: Float): Float = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Calls the C cas_from_mach_at_altitude function.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_mach_at_altitude`.
 */
fun casFromMachAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.casFromMachAtAltitude(mach, altitude)

/**
 * Calls the C cas_from_mach_at_altitude function in single precision.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_mach_at_altitude_f32`.
 */
fun casFromMachAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.casFromMachAtAltitude(mach, altitude)

/**
 * Calls the C cas_from_tas function.
 * @param tas the tas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_tas`.
 */
fun casFromTas(tas: Double, staticPressure: Double, temperature: Double): Double = AeroBasic.casFromTas(tas, staticPressure, temperature)

/**
 * Calls the C cas_from_tas function in single precision.
 * @param tas the tas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_tas_f32`.
 */
fun casFromTas(tas: Float, staticPressure: Float, temperature: Float): Float = AeroBasic.casFromTas(tas, staticPressure, temperature)

/**
 * Calls the C cas_from_tas_at_altitude function.
 * @param tas the tas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_tas_at_altitude`.
 */
fun casFromTasAtAltitude(tas: Double, altitude: Double): Double = AeroBasic.casFromTasAtAltitude(tas, altitude)

/**
 * Calls the C cas_from_tas_at_altitude function in single precision.
 * @param tas the tas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_cas_from_tas_at_altitude_f32`.
 */
fun casFromTasAtAltitude(tas: Float, altitude: Float): Float = AeroBasic.casFromTasAtAltitude(tas, altitude)

/**
 * Calls the C compressibility_ratio function.
 * @param mach the mach input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_compressibility_ratio`.
 */
fun compressibilityRatio(mach: Double): Double = AeroBasic.compressibilityRatio(mach)

/**
 * Calls the C compressibility_ratio function in single precision.
 * @param mach the mach input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_compressibility_ratio_f32`.
 */
fun compressibilityRatio(mach: Float): Float = AeroBasic.compressibilityRatio(mach)

/**
 * Calls the C dynamic_pressure function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure`.
 */
fun dynamicPressure(mach: Double, staticPressure: Double): Double = AeroBasic.dynamicPressure(mach, staticPressure)

/**
 * Calls the C dynamic_pressure function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_f32`.
 */
fun dynamicPressure(mach: Float, staticPressure: Float): Float = AeroBasic.dynamicPressure(mach, staticPressure)

/**
 * Calls the C dynamic_pressure_at_altitude function.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_at_altitude`.
 */
fun dynamicPressureAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.dynamicPressureAtAltitude(mach, altitude)

/**
 * Calls the C dynamic_pressure_at_altitude function in single precision.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_at_altitude_f32`.
 */
fun dynamicPressureAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.dynamicPressureAtAltitude(mach, altitude)

/**
 * Calls the C dynamic_pressure_from_tas function.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_from_tas`.
 */
fun dynamicPressureFromTas(tas: Double, density: Double): Double = AeroBasic.dynamicPressureFromTas(tas, density)

/**
 * Calls the C dynamic_pressure_from_tas function in single precision.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_from_tas_f32`.
 */
fun dynamicPressureFromTas(tas: Float, density: Float): Float = AeroBasic.dynamicPressureFromTas(tas, density)

/**
 * Calls the C dynamic_pressure_gamma function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_gamma`.
 */
fun dynamicPressureGamma(mach: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.dynamicPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C dynamic_pressure_gamma function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_dynamic_pressure_gamma_f32`.
 */
fun dynamicPressureGamma(mach: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.dynamicPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C eas_from_cas function.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_cas`.
 */
fun easFromCas(cas: Double, staticPressure: Double): Double = AeroBasic.easFromCas(cas, staticPressure)

/**
 * Calls the C eas_from_cas function in single precision.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_cas_f32`.
 */
fun easFromCas(cas: Float, staticPressure: Float): Float = AeroBasic.easFromCas(cas, staticPressure)

/**
 * Calls the C eas_from_cas_at_altitude function.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_cas_at_altitude`.
 */
fun easFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.easFromCasAtAltitude(cas, altitude)

/**
 * Calls the C eas_from_cas_at_altitude function in single precision.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_cas_at_altitude_f32`.
 */
fun easFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.easFromCasAtAltitude(cas, altitude)

/**
 * Calls the C eas_from_mach function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_mach`.
 */
fun easFromMach(mach: Double, staticPressure: Double): Double = AeroBasic.easFromMach(mach, staticPressure)

/**
 * Calls the C eas_from_mach function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_mach_f32`.
 */
fun easFromMach(mach: Float, staticPressure: Float): Float = AeroBasic.easFromMach(mach, staticPressure)

/**
 * Calls the C eas_from_tas function.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_tas`.
 */
fun easFromTas(tas: Double, density: Double): Double = AeroBasic.easFromTas(tas, density)

/**
 * Calls the C eas_from_tas function in single precision.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_eas_from_tas_f32`.
 */
fun easFromTas(tas: Float, density: Float): Float = AeroBasic.easFromTas(tas, density)

/**
 * Calls the C feet_to_m function.
 * @param feet the feet input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_feet_to_m`.
 */
fun feetToM(feet: Double): Double = AeroBasic.feetToM(feet)

/**
 * Calls the C feet_to_m function in single precision.
 * @param feet the feet input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_feet_to_m_f32`.
 */
fun feetToM(feet: Float): Float = AeroBasic.feetToM(feet)

/**
 * Calls the C impact_pressure function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure`.
 */
fun impactPressure(mach: Double, staticPressure: Double): Double = AeroBasic.impactPressure(mach, staticPressure)

/**
 * Calls the C impact_pressure function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure_f32`.
 */
fun impactPressure(mach: Float, staticPressure: Float): Float = AeroBasic.impactPressure(mach, staticPressure)

/**
 * Calls the C impact_pressure_at_altitude function.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure_at_altitude`.
 */
fun impactPressureAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.impactPressureAtAltitude(mach, altitude)

/**
 * Calls the C impact_pressure_at_altitude function in single precision.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure_at_altitude_f32`.
 */
fun impactPressureAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.impactPressureAtAltitude(mach, altitude)

/**
 * Calls the C impact_pressure_gamma function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure_gamma`.
 */
fun impactPressureGamma(mach: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.impactPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C impact_pressure_gamma function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_impact_pressure_gamma_f32`.
 */
fun impactPressureGamma(mach: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.impactPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C kinematic_viscosity function.
 * @param mu the mu input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_kinematic_viscosity`.
 */
fun kinematicViscosity(mu: Double, density: Double): Double = AeroBasic.kinematicViscosity(mu, density)

/**
 * Calls the C kinematic_viscosity function in single precision.
 * @param mu the mu input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_kinematic_viscosity_f32`.
 */
fun kinematicViscosity(mu: Float, density: Float): Float = AeroBasic.kinematicViscosity(mu, density)

/**
 * Calls the C knots_to_ms function.
 * @param knots the knots input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_knots_to_ms`.
 */
fun knotsToMs(knots: Double): Double = AeroBasic.knotsToMs(knots)

/**
 * Calls the C knots_to_ms function in single precision.
 * @param knots the knots input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_knots_to_ms_f32`.
 */
fun knotsToMs(knots: Float): Float = AeroBasic.knotsToMs(knots)

/**
 * Calls the C mach_from_cas function.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_cas`.
 */
fun machFromCas(cas: Double, staticPressure: Double): Double = AeroBasic.machFromCas(cas, staticPressure)

/**
 * Calls the C mach_from_cas function in single precision.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_cas_f32`.
 */
fun machFromCas(cas: Float, staticPressure: Float): Float = AeroBasic.machFromCas(cas, staticPressure)

/**
 * Calls the C mach_from_cas_at_altitude function.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_cas_at_altitude`.
 */
fun machFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.machFromCasAtAltitude(cas, altitude)

/**
 * Calls the C mach_from_cas_at_altitude function in single precision.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_cas_at_altitude_f32`.
 */
fun machFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.machFromCasAtAltitude(cas, altitude)

/**
 * Calls the C mach_from_impact_pressure function.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_impact_pressure`.
 */
fun machFromImpactPressure(qc: Double, staticPressure: Double): Double = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Calls the C mach_from_impact_pressure function in single precision.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_impact_pressure_f32`.
 */
fun machFromImpactPressure(qc: Float, staticPressure: Float): Float = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Calls the C mach_from_impact_pressure_gamma function.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_impact_pressure_gamma`.
 */
fun machFromImpactPressureGamma(qc: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.machFromImpactPressureGamma(qc, staticPressure, gamma)

/**
 * Calls the C mach_from_impact_pressure_gamma function in single precision.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_impact_pressure_gamma_f32`.
 */
fun machFromImpactPressureGamma(qc: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.machFromImpactPressureGamma(qc, staticPressure, gamma)

/**
 * Calls the C mach_from_tas function.
 * @param tas the tas input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_tas`.
 */
fun machFromTas(tas: Double, temperature: Double): Double = AeroBasic.machFromTas(tas, temperature)

/**
 * Calls the C mach_from_tas function in single precision.
 * @param tas the tas input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_mach_from_tas_f32`.
 */
fun machFromTas(tas: Float, temperature: Float): Float = AeroBasic.machFromTas(tas, temperature)

/**
 * Calls the C reynolds_number function.
 * @param density the density input in SI units
 * @param speed the speed input in SI units
 * @param length the length input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_reynolds_number`.
 */
fun reynoldsNumber(density: Double, speed: Double, length: Double, mu: Double): Double = AeroBasic.reynoldsNumber(density, speed, length, mu)

/**
 * Calls the C reynolds_number function in single precision.
 * @param density the density input in SI units
 * @param speed the speed input in SI units
 * @param length the length input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_reynolds_number_f32`.
 */
fun reynoldsNumber(density: Float, speed: Float, length: Float, mu: Float): Float = AeroBasic.reynoldsNumber(density, speed, length, mu)

/**
 * Calls the C reynolds_per_length function.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_reynolds_per_length`.
 */
fun reynoldsPerLength(mach: Double, staticPressure: Double, temperature: Double, mu: Double): Double = AeroBasic.reynoldsPerLength(mach, staticPressure, temperature, mu)

/**
 * Calls the C reynolds_per_length function in single precision.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_reynolds_per_length_f32`.
 */
fun reynoldsPerLength(mach: Float, staticPressure: Float, temperature: Float, mu: Float): Float = AeroBasic.reynoldsPerLength(mach, staticPressure, temperature, mu)

/**
 * Calls the C static_temperature function.
 * @param totalTemperature the total temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_static_temperature`.
 */
fun staticTemperature(totalTemperature: Double, mach: Double, recoveryFactor: Double): Double = AeroBasic.staticTemperature(totalTemperature, mach, recoveryFactor)

/**
 * Calls the C static_temperature function in single precision.
 * @param totalTemperature the total temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_static_temperature_f32`.
 */
fun staticTemperature(totalTemperature: Float, mach: Float, recoveryFactor: Float): Float = AeroBasic.staticTemperature(totalTemperature, mach, recoveryFactor)

/**
 * Calls the C sutherland_viscosity function.
 * @param t the t input in SI units
 * @param muRef the mu ref input in SI units
 * @param tRef the t ref input in SI units
 * @param s the s input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_sutherland_viscosity`.
 */
fun sutherlandViscosity(t: Double, muRef: Double, tRef: Double, s: Double): Double = AeroBasic.sutherlandViscosity(t, muRef, tRef, s)

/**
 * Calls the C sutherland_viscosity function in single precision.
 * @param t the t input in SI units
 * @param muRef the mu ref input in SI units
 * @param tRef the t ref input in SI units
 * @param s the s input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_sutherland_viscosity_f32`.
 */
fun sutherlandViscosity(t: Float, muRef: Float, tRef: Float, s: Float): Float = AeroBasic.sutherlandViscosity(t, muRef, tRef, s)

/**
 * Calls the C tas_from_cas function.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_cas`.
 */
fun tasFromCas(cas: Double, staticPressure: Double, temperature: Double): Double = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Calls the C tas_from_cas function in single precision.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_cas_f32`.
 */
fun tasFromCas(cas: Float, staticPressure: Float, temperature: Float): Float = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Calls the C tas_from_cas_at_altitude function.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_cas_at_altitude`.
 */
fun tasFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.tasFromCasAtAltitude(cas, altitude)

/**
 * Calls the C tas_from_cas_at_altitude function in single precision.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_cas_at_altitude_f32`.
 */
fun tasFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.tasFromCasAtAltitude(cas, altitude)

/**
 * Calls the C tas_from_eas function.
 * @param eas the eas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_eas`.
 */
fun tasFromEas(eas: Double, density: Double): Double = AeroBasic.tasFromEas(eas, density)

/**
 * Calls the C tas_from_eas function in single precision.
 * @param eas the eas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_eas_f32`.
 */
fun tasFromEas(eas: Float, density: Float): Float = AeroBasic.tasFromEas(eas, density)

/**
 * Calls the C tas_from_mach function.
 * @param mach the mach input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_mach`.
 */
fun tasFromMach(mach: Double, temperature: Double): Double = AeroBasic.tasFromMach(mach, temperature)

/**
 * Calls the C tas_from_mach function in single precision.
 * @param mach the mach input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_mach_f32`.
 */
fun tasFromMach(mach: Float, temperature: Float): Float = AeroBasic.tasFromMach(mach, temperature)

/**
 * Calls the C tas_from_mach_at_altitude function.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_mach_at_altitude`.
 */
fun tasFromMachAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.tasFromMachAtAltitude(mach, altitude)

/**
 * Calls the C tas_from_mach_at_altitude function in single precision.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_tas_from_mach_at_altitude_f32`.
 */
fun tasFromMachAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.tasFromMachAtAltitude(mach, altitude)

/**
 * Calls the C total_temperature function.
 * @param staticTemperature the static temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_total_temperature`.
 */
fun totalTemperature(staticTemperature: Double, mach: Double, recoveryFactor: Double): Double = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)

/**
 * Calls the C total_temperature function in single precision.
 * @param staticTemperature the static temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 * C function: `rm_aerobasic_total_temperature_f32`.
 */
fun totalTemperature(staticTemperature: Float, mach: Float, recoveryFactor: Float): Float = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)
