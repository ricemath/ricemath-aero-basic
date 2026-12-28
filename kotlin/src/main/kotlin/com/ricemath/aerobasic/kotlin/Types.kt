// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
package com.ricemath.aerobasic.kotlin

import com.ricemath.aerobasic.AeroBasic
import com.ricemath.aerobasic.AeroBasicException

/** The Java type `Measured`. */
typealias Measured = com.ricemath.aerobasic.Measured

/** The Java type `UncertainResult`. */
typealias UncertainResult = com.ricemath.aerobasic.UncertainResult

/** The Java type `UncertainOutput`. */
typealias UncertainOutput = com.ricemath.aerobasic.UncertainOutput

/** The Java type `Warning`. */
typealias Warning = com.ricemath.aerobasic.Warning

/** The Java type `AeroBasicException`. */
typealias AeroBasicException = com.ricemath.aerobasic.AeroBasicException

/** The kind of an error. */
typealias ErrorKind = AeroBasicException.Kind

/** Incompressible aerodynamics through the C library; angles are radians and airfoil lengths are chord fractions. */ public final class AeroBasic { private AeroBasic() {} private static final Linker LINKER = Linker.nativeLinker(); private static final SymbolLookup LIBRARY = load(); private static final Map<String, MethodHandle> HANDLES = new ConcurrentHashMap<>(); private static SymbolLookup load() { String file = System.mapLibraryName("ricemath_aero_basic_capi"); String property = System.getProperty("ricemath.aero-basic.lib"); String environment = System.getenv("RICEMATH_AERO_BASIC_LIB"); var failures = new ArrayList<Throwable>(); for (String candidate : new String[] {property, environment}) { if (candidate == null || candidate.isBlank()) continue; try { System.load(Path.of(candidate).toAbsolutePath().toString()); return SymbolLookup.loaderLookup(); } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } } String platform = platform(); try (var input = AeroBasic.class.getResourceAsStream("/native/" + platform + "/" + file)) { if (input != null) { Path dir = Files.createTempDirectory("ricemath-aerobasic-"); Path path = dir.resolve(file); dir.toFile().deleteOnExit(); path.toFile().deleteOnExit(); Files.copy(input, path); try { System.load(path.toAbsolutePath().toString()); return SymbolLookup.loaderLookup(); } finally { // The mapped library stays valid on Unix; Windows keeps it until exit. try { Files.deleteIfExists(path); Files.deleteIfExists(dir); } catch (IOException ignored) { /* deleteOnExit retries */ } } } } catch (IOException | UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } try { System.loadLibrary("ricemath_aero_basic_capi"); return SymbolLookup.loaderLookup(); } catch (UnsatisfiedLinkError | RuntimeException e) { failures.add(e); } var error = new UnsatisfiedLinkError("Cannot load " + file + " for platform " + platform + " (jar resource /native/" + platform + "/" + file + " not found or not loadable)" + "; set -Dricemath.aero-basic.lib=/path/to/" + file + " or RICEMATH_AERO_BASIC_LIB, pack the native resource, or use java.library.path"); failures.forEach(error::addSuppressed); throw error; } /** Platform name used for the jar folder: os-arch, or the value of ricemath.aero-basic.platform. */ private static String platform() { String override = System.getProperty("ricemath.aero-basic.platform"); if (override != null && !override.isBlank()) return override; String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT); String arch = System.getProperty("os.arch", "").toLowerCase(Locale.ROOT); os = os.contains("win") ? "windows" : os.contains("mac") || os.contains("darwin") ? "macos" : os.contains("linux") ? "linux" : os.replace(' ', '_'); arch = arch.equals("amd64") || arch.equals("x86_64") ? "x86_64" : arch.equals("arm64") || arch.equals("aarch64") ? "aarch64" : arch; return os + "-" + arch; } private static MemoryLayout layout(Object value) { if (value instanceof Double) return JAVA_DOUBLE; if (value instanceof Float) return JAVA_FLOAT; if (value instanceof Long) return LINKER.canonicalLayouts().get("size_t"); if (value instanceof Integer) return JAVA_INT; if (value instanceof MemorySegment) return ADDRESS; throw new IllegalArgumentException("Unsupported native argument"); } // Required FFM boundary; signatures follow the repository C header. */
typealias Atmosphere = AeroBasic.Atmosphere

/** Result values in the order of the C output. */
typealias AtmosphereF = AeroBasic.AtmosphereF

/** Half thickness and slope of a NACA 6-series section. */
typealias Thickness6 = AeroBasic.Thickness6

/** Single precision half thickness and slope of a NACA 6-series section. */
typealias Thickness6F = AeroBasic.Thickness6F

/** Result values in the order of the C output. */
typealias Camber = AeroBasic.Camber

/** Result values in the order of the C output. */
typealias CamberF = AeroBasic.CamberF

/** Result values in the order of the C output. */
typealias Surface = AeroBasic.Surface

/** Result values in the order of the C output. */
typealias SurfaceF = AeroBasic.SurfaceF

/** Result values in the order of the C output. */
typealias ThicknessMax = AeroBasic.ThicknessMax

/** Result values in the order of the C output. */
typealias ThicknessMaxF = AeroBasic.ThicknessMaxF

/** Result values in the order of the C output. */
typealias Point = AeroBasic.Point

/** Result values in the order of the C output. */
typealias PointF = AeroBasic.PointF

/** Result values in the order of the C output. */
typealias JoukowskiLift = AeroBasic.JoukowskiLift

/** Result values in the order of the C output. */
typealias JoukowskiLiftF = AeroBasic.JoukowskiLiftF

/** Result values in the order of the C output. */
typealias LiftingLine = AeroBasic.LiftingLine

/** Result values in the order of the C output. */
typealias LiftingLineF = AeroBasic.LiftingLineF

/** Result values in the order of the C output. */
typealias WingLift = AeroBasic.WingLift

/** Result values in the order of the C output. */
typealias WingLiftF = AeroBasic.WingLiftF

/** Result values in the order of the C output. */
typealias Naca5ReflexConstants = AeroBasic.Naca5ReflexConstants

/** Result values in the order of the C output. */
typealias Naca5ReflexConstantsF = AeroBasic.Naca5ReflexConstantsF

/** Result values in the order of the C output. */
typealias Naca6GH = AeroBasic.Naca6GH

/** Result values in the order of the C output. */
typealias Naca6GHF = AeroBasic.Naca6GHF

/** Result values in the order of the C output. */
typealias Naca5Constants = AeroBasic.Naca5Constants

/** Result values in the order of the C output. */
typealias Naca5ConstantsF = AeroBasic.Naca5ConstantsF

/** Result values in the order of the C output. */
typealias Panel = AeroBasic.Panel

/** Result values in the order of the C output. */
typealias PanelF = AeroBasic.PanelF

/** Result values in the order of the C output. */
typealias ThinAirfoil = AeroBasic.ThinAirfoil

/** Result values in the order of the C output. */
typealias ThinAirfoilF = AeroBasic.ThinAirfoilF

/** Calls the C solve_dense function. See the user page for units and input ranges. */
typealias Spacing = AeroBasic.Spacing

/** Equal strip widths. */ EQUAL, /** Cosine spacing, narrow strips at the tips. */ COSINE } /** Section lift curve for the nonlinear lifting line. */ */
typealias WingMoment = AeroBasic.WingMoment

/** Single-precision { */
typealias WingMomentF = AeroBasic.WingMomentF

/**
 * Makes a measured input.
 * @param value the nominal value
 * @param stdDev the standard deviation; the default 0.0 means an exact input
 */
fun measured(value: Double, stdDev: Double = 0.0): Measured = Measured(value, stdDev)
