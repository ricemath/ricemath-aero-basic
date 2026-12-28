// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
@file:JvmName("Functions")

package com.ricemath.aerobasic.kotlin

import com.ricemath.aerobasic.AeroBasic
import com.ricemath.aerobasic.Measured
import com.ricemath.aerobasic.UncertainResult

/**
 * Calls the C solve_dense function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_solve_dense`.
 * @param a mutable flat array in C order
 * @param n the C n argument
 * @return the computed result
 */
fun solveDense(a: DoubleArray, n: Int): DoubleArray = AeroBasic.solveDense(a, n)

/**
 * Calls the C solve_dense function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_solve_dense_f32`.
 * @param a mutable flat array in C order
 * @param n the C n argument
 * @return the computed result
 */
fun solveDense(a: FloatArray, n: Int): FloatArray = AeroBasic.solveDense(a, n)

/**
 * Calls the C naca4_thickness function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_thickness`.
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4Thickness(t: Double, x: Double, te: Int): Double = AeroBasic.naca4Thickness(t, x, te)

/**
 * Calls the C naca4_thickness function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_thickness_f32`.
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4Thickness(t: Float, x: Float, te: Int): Float = AeroBasic.naca4Thickness(t, x, te)

/**
 * Calls the C naca4_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_camber`.
 * @param m the C m argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca4Camber(m: Double, p: Double, x: Double): Camber = AeroBasic.naca4Camber(m, p, x)

/**
 * Calls the C naca4_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_camber_f32`.
 * @param m the C m argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca4Camber(m: Float, p: Float, x: Float): CamberF = AeroBasic.naca4Camber(m, p, x)

/**
 * Calls the C naca4_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_surface`.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4Surface(m: Double, p: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Calls the C naca4_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_surface_f32`.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4Surface(m: Float, p: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Calls the C naca4_thickness_max function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_thickness_max`.
 * @param t the C t argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4ThicknessMax(t: Double, te: Int): ThicknessMax = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Calls the C naca4_thickness_max function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_thickness_max_f32`.
 * @param t the C t argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca4ThicknessMax(t: Float, te: Int): ThicknessMaxF = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Calls the C joukowski_point function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_point`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param theta the C theta argument
 * @return the computed result
 */
fun joukowskiPoint(mux: Double, muy: Double, theta: Double): Point = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Calls the C joukowski_point function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_point_f32`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param theta the C theta argument
 * @return the computed result
 */
fun joukowskiPoint(mux: Float, muy: Float, theta: Float): PointF = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Calls the C joukowski_lift function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_lift`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun joukowskiLift(mux: Double, muy: Double, alpha: Double): JoukowskiLift = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Calls the C joukowski_lift function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_lift_f32`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun joukowskiLift(mux: Float, muy: Float, alpha: Float): JoukowskiLiftF = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Calls the C joukowski_cp function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_cp`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @param theta the C theta argument
 * @return the computed result
 */
fun joukowskiCp(mux: Double, muy: Double, alpha: Double, theta: Double): Double = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Calls the C joukowski_cp function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_joukowski_cp_f32`.
 * @param mux the C mux argument
 * @param muy the C muy argument
 * @param alpha the C alpha argument
 * @param theta the C theta argument
 * @return the computed result
 */
fun joukowskiCp(mux: Float, muy: Float, alpha: Float, theta: Float): Float = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
 * C function: `rm_aerobasic_standard_atmosphere`.
 * @param h the geopotential altitude in m, -5000 to 84852
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun standardAtmosphere(h: Double): Atmosphere = AeroBasic.standardAtmosphere(h)

/**
 * Calls the C standard_atmosphere function: temperature, pressure, density and speed of sound at a geopotential altitude.
 * C function: `rm_aerobasic_standard_atmosphere_f32`.
 * @param h the geopotential altitude in m, -5000 to 84852
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun standardAtmosphere(h: Float): AtmosphereF = AeroBasic.standardAtmosphere(h)

/**
 * Calls the C geopotential_altitude function.
 * C function: `rm_aerobasic_geopotential_altitude`.
 * @param z the geometric altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun geopotentialAltitude(z: Double, r0: Double): Double = AeroBasic.geopotentialAltitude(z, r0)

/**
 * Calls the C geopotential_altitude function.
 * C function: `rm_aerobasic_geopotential_altitude_f32`.
 * @param z the geometric altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun geopotentialAltitude(z: Float, r0: Float): Float = AeroBasic.geopotentialAltitude(z, r0)

/**
 * Calls the C geometric_altitude function.
 * C function: `rm_aerobasic_geometric_altitude`.
 * @param h the geopotential altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun geometricAltitude(h: Double, r0: Double): Double = AeroBasic.geometricAltitude(h, r0)

/**
 * Calls the C geometric_altitude function.
 * C function: `rm_aerobasic_geometric_altitude_f32`.
 * @param h the geopotential altitude in m
 * @param r0 the earth radius in m
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun geometricAltitude(h: Float, r0: Float): Float = AeroBasic.geometricAltitude(h, r0)

/**
 * Calls the C pressure_altitude function.
 * C function: `rm_aerobasic_pressure_altitude`.
 * @param p the standard pressure in Pa
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun pressureAltitude(p: Double): Double = AeroBasic.pressureAltitude(p)

/**
 * Calls the C pressure_altitude function.
 * C function: `rm_aerobasic_pressure_altitude_f32`.
 * @param p the standard pressure in Pa
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun pressureAltitude(p: Float): Float = AeroBasic.pressureAltitude(p)

/**
 * Calls the C density_altitude function.
 * C function: `rm_aerobasic_density_altitude`.
 * @param rho the standard density in kg/m^3
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun densityAltitude(rho: Double): Double = AeroBasic.densityAltitude(rho)

/**
 * Calls the C density_altitude function.
 * C function: `rm_aerobasic_density_altitude_f32`.
 * @param rho the standard density in kg/m^3
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun densityAltitude(rho: Float): Float = AeroBasic.densityAltitude(rho)

/**
 * Calls the C prandtl_glauert function.
 * C function: `rm_aerobasic_prandtl_glauert`.
 * @param value the incompressible value
 * @param mach the Mach number, below 1
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun prandtlGlauert(value: Double, mach: Double): Double = AeroBasic.prandtlGlauert(value, mach)

/**
 * Calls the C prandtl_glauert function.
 * C function: `rm_aerobasic_prandtl_glauert_f32`.
 * @param value the incompressible value
 * @param mach the Mach number, below 1
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun prandtlGlauert(value: Float, mach: Float): Float = AeroBasic.prandtlGlauert(value, mach)

/**
 * Calls the C lifting_line function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_lifting_line`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alphaRoot the C alphaRoot argument
 * @param washout the C washout argument
 * @param a0 the C a0 argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 */
fun liftingLine(aspectRatio: Double, taper: Double, alphaRoot: Double, washout: Double, a0: Double, n: Int, work: DoubleArray): LiftingLine = AeroBasic.liftingLine(aspectRatio, taper, alphaRoot, washout, a0, n, work)

/**
 * Calls the C lifting_line function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_lifting_line_f32`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alphaRoot the C alphaRoot argument
 * @param washout the C washout argument
 * @param a0 the C a0 argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 */
fun liftingLine(aspectRatio: Float, taper: Float, alphaRoot: Float, washout: Float, a0: Float, n: Int, work: FloatArray): LiftingLineF = AeroBasic.liftingLine(aspectRatio, taper, alphaRoot, washout, a0, n, work)

/**
 * Calls the C elliptic_wing function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_elliptic_wing`.
 * @param aspectRatio the C aspectRatio argument
 * @param a0 the C a0 argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun ellipticWing(aspectRatio: Double, a0: Double, alpha: Double): WingLift = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Calls the C elliptic_wing function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_elliptic_wing_f32`.
 * @param aspectRatio the C aspectRatio argument
 * @param a0 the C a0 argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun ellipticWing(aspectRatio: Float, a0: Float, alpha: Float): WingLiftF = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Calls the C naca5_constants function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_constants`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @return the computed result
 */
fun naca5Constants(designCl: Double, p: Double): Naca5Constants = AeroBasic.naca5Constants(designCl, p)

/**
 * Calls the C naca5_constants function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_constants_f32`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @return the computed result
 */
fun naca5Constants(designCl: Float, p: Float): Naca5ConstantsF = AeroBasic.naca5Constants(designCl, p)

/**
 * Calls the C naca5_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_camber`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca5Camber(designCl: Double, p: Double, x: Double): Camber = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Calls the C naca5_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_camber_f32`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca5Camber(designCl: Float, p: Float, x: Float): CamberF = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Calls the C naca5_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_surface`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca5Surface(designCl: Double, p: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Calls the C naca5_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_surface_f32`.
 * @param designCl the C designCl argument
 * @param p the C p argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca5Surface(designCl: Float, p: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Calls the C naca5_reflex_constants function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_reflex_constants`.
 * @param designation the C designation argument
 * @return the computed result
 */
fun naca5ReflexConstants(designation: Int): Naca5ReflexConstants = AeroBasic.naca5ReflexConstants(designation)

/**
 * Calls the C naca5_reflex_constants function and fills a caller array, so that the argument types name the precision.
 * C function: `rm_aerobasic_naca5_reflex_constants`.
 * @param designation the C designation argument
 * @param out the array that receives m, k1 and k2/k1 (3 values)
 */
fun naca5ReflexConstants(designation: Int, out: DoubleArray) = AeroBasic.naca5ReflexConstants(designation, out)

/**
 * Calls the C naca5_reflex_constants_f32 function. The single precision form fills a caller array, because the arguments alone do not tell the precision.
 * C function: `rm_aerobasic_naca5_reflex_constants_f32`.
 * @param designation the C designation argument
 * @param out the array that receives m, k1 and k2/k1 (3 values)
 */
fun naca5ReflexConstants(designation: Int, out: FloatArray) = AeroBasic.naca5ReflexConstants(designation, out)

/**
 * Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_reflex_camber`.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca5ReflexCamber(designation: Int, designCl: Double, x: Double): Camber = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Calls the C naca5_reflex_camber function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_reflex_camber_f32`.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca5ReflexCamber(designation: Int, designCl: Float, x: Float): CamberF = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_reflex_surface`.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca5ReflexSurface(designation: Int, designCl: Double, t: Double, x: Double, te: Int): Surface = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Calls the C naca5_reflex_surface function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca5_reflex_surface_f32`.
 * @param designation the C designation argument
 * @param designCl the C designCl argument
 * @param t the C t argument
 * @param x the C x argument
 * @param te the C te argument
 * @return the computed result
 */
fun naca5ReflexSurface(designation: Int, designCl: Float, t: Float, x: Float, te: Int): SurfaceF = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Calls the C naca6_mean_line function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_mean_line`.
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6MeanLine(a: Double, designCl: Double, x: Double): Camber = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Calls the C naca6_mean_line function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_mean_line_f32`.
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6MeanLine(a: Float, designCl: Float, x: Float): CamberF = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_thickness`.
 * @param family the C family argument
 * @param t the C t argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6Thickness(family: Int, t: Double, x: Double): Thickness6 = AeroBasic.naca6Thickness(family, t, x)

/**
 * Calls the C naca6_thickness function: Half thickness and slope of a NACA 6-series section. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_thickness_f32`.
 * @param family the C family argument
 * @param t the C t argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6Thickness(family: Int, t: Float, x: Float): Thickness6F = AeroBasic.naca6Thickness(family, t, x)

/**
 * Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_thickness_max`.
 * @param family the C family argument
 * @return the computed result
 */
fun naca6ThicknessMax(family: Int): Double = AeroBasic.naca6ThicknessMax(family)

/**
 * Calls the C naca6_thickness_max function: x of the maximum thickness at t = 0.12. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_thickness_max`.
 * @param family the C family argument
 * @return the computed result
 */
fun naca6ThicknessMaxF32(family: Int): Float = AeroBasic.naca6ThicknessMaxF32(family)

/**
 * Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_leading_edge_radius`.
 * @param family the C family argument
 * @param t the C t argument
 * @return the computed result
 */
fun naca6LeadingEdgeRadius(family: Int, t: Double): Double = AeroBasic.naca6LeadingEdgeRadius(family, t)

/**
 * Calls the C naca6_leading_edge_radius function: leading edge radius. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_leading_edge_radius_f32`.
 * @param family the C family argument
 * @param t the C t argument
 * @return the computed result
 */
fun naca6LeadingEdgeRadius(family: Int, t: Float): Float = AeroBasic.naca6LeadingEdgeRadius(family, t)

/**
 * Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_surface`.
 * @param family the C family argument
 * @param t the C t argument
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6Surface(family: Int, t: Double, a: Double, designCl: Double, x: Double): Surface = AeroBasic.naca6Surface(family, t, a, designCl, x)

/**
 * Calls the C naca6_surface function: upper and lower surface points. The family is 63, 64, 65 or 66. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_surface_f32`.
 * @param family the C family argument
 * @param t the C t argument
 * @param a the C a argument
 * @param designCl the C designCl argument
 * @param x the C x argument
 * @return the computed result
 */
fun naca6Surface(family: Int, t: Float, a: Float, designCl: Float, x: Float): SurfaceF = AeroBasic.naca6Surface(family, t, a, designCl, x)

/**
 * Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_mean_line_g_h`.
 * @param a the C a argument
 * @return the computed result
 */
fun naca6MeanLineGH(a: Double): Naca6GH = AeroBasic.naca6MeanLineGH(a)

/**
 * Calls the C naca6_mean_line_g_h function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca6_mean_line_g_h_f32`.
 * @param a the C a argument
 * @return the computed result
 */
fun naca6MeanLineGH(a: Float): Naca6GHF = AeroBasic.naca6MeanLineGH(a)

/**
 * Calls the C naca4_nodes function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_nodes`.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param te the C te argument
 * @param out mutable flat array in C order
 */
fun naca4Nodes(m: Double, p: Double, t: Double, te: Int, out: DoubleArray) = AeroBasic.naca4Nodes(m, p, t, te, out)

/**
 * Calls the C naca4_nodes function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_naca4_nodes_f32`.
 * @param m the C m argument
 * @param p the C p argument
 * @param t the C t argument
 * @param te the C te argument
 * @param out mutable flat array in C order
 */
fun naca4Nodes(m: Float, p: Float, t: Float, te: Int, out: FloatArray) = AeroBasic.naca4Nodes(m, p, t, te, out)

/**
 * Calls the C hess_smith function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_hess_smith`.
 * @param nodes mutable flat array in C order
 * @param alpha the C alpha argument
 * @param work mutable flat array in C order
 * @param cp mutable flat array in C order
 * @return the computed result
 */
fun hessSmith(nodes: DoubleArray, alpha: Double, work: DoubleArray, cp: DoubleArray): Panel = AeroBasic.hessSmith(nodes, alpha, work, cp)

/**
 * Calls the C hess_smith function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_hess_smith_f32`.
 * @param nodes mutable flat array in C order
 * @param alpha the C alpha argument
 * @param work mutable flat array in C order
 * @param cp mutable flat array in C order
 * @return the computed result
 */
fun hessSmith(nodes: FloatArray, alpha: Float, work: FloatArray, cp: FloatArray): PanelF = AeroBasic.hessSmith(nodes, alpha, work, cp)

/**
 * Calls the C thin_naca4 function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thin_naca4`.
 * @param m the C m argument
 * @param p the C p argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun thinNaca4(m: Double, p: Double, alpha: Double): ThinAirfoil = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Calls the C thin_naca4 function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thin_naca4_f32`.
 * @param m the C m argument
 * @param p the C p argument
 * @param alpha the C alpha argument
 * @return the computed result
 */
fun thinNaca4(m: Float, p: Float, alpha: Float): ThinAirfoilF = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thin_naca4_fourier`.
 * @param m the C m argument
 * @param p the C p argument
 * @param n the C n argument
 * @return the computed result
 */
fun thinNaca4Fourier(m: Double, p: Double, n: Int): Double = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Calls the C thin_naca4_fourier function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thin_naca4_fourier_f32`.
 * @param m the C m argument
 * @param p the C p argument
 * @param n the C n argument
 * @return the computed result
 */
fun thinNaca4Fourier(m: Float, p: Float, n: Int): Float = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Calls the C vlm function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_vlm`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param sweep the C sweep argument
 * @param alpha the C alpha argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 */
fun vlm(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, n: Int, work: DoubleArray): WingLift = AeroBasic.vlm(aspectRatio, taper, sweep, alpha, n, work)

/**
 * Calls the C vlm function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_vlm_f32`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param sweep the C sweep argument
 * @param alpha the C alpha argument
 * @param n the C n argument
 * @param work mutable flat array in C order
 * @return the computed result
 */
fun vlm(aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, n: Int, work: FloatArray): WingLiftF = AeroBasic.vlm(aspectRatio, taper, sweep, alpha, n, work)

/**
 * Calls the C vlm_general function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_vlm_general`.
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
fun vlmGeneral(aspectRatio: Double, taper: Double, sweep: Double, alpha: Double, strips: Int, rows: Int, spacing: Spacing, dihedral: Double, camberSlope: DoubleArray, momentRef: DoubleArray, work: DoubleArray): WingMoment = AeroBasic.vlmGeneral(aspectRatio, taper, sweep, alpha, strips, rows, spacing, dihedral, camberSlope, momentRef, work)

/**
 * Calls the C vlm_general function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_vlm_general_f32`.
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
fun vlmGeneral(aspectRatio: Float, taper: Float, sweep: Float, alpha: Float, strips: Int, rows: Int, spacing: Spacing, dihedral: Float, camberSlope: FloatArray, momentRef: FloatArray, work: FloatArray): WingMomentF = AeroBasic.vlmGeneral(aspectRatio, taper, sweep, alpha, strips, rows, spacing, dihedral, camberSlope, momentRef, work)

/**
 * Calls the C lifting_line_general function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_lifting_line_general`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param a0 section lift slope per radian
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 */
fun liftingLineGeneral(aspectRatio: Double, taper: Double, alpha: DoubleArray, a0: Double, work: DoubleArray): WingMoment = AeroBasic.liftingLineGeneral(aspectRatio, taper, alpha, a0, work)

/**
 * Calls the C lifting_line_general function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_lifting_line_general_f32`.
 * @param aspectRatio the C aspectRatio argument
 * @param taper the C taper argument
 * @param alpha station angles in radians
 * @param a0 section lift slope per radian
 * @param work mutable flat array in C order
 * @return lift, induced drag and rolling moment
 */
fun liftingLineGeneral(aspectRatio: Float, taper: Float, alpha: FloatArray, a0: Float, work: FloatArray): WingMomentF = AeroBasic.liftingLineGeneral(aspectRatio, taper, alpha, a0, work)

/**
 * Calls the C lifting_line_nonlinear function. See the user page for units and input ranges. An exception thrown by the section function is kept and thrown again after the C call.
 * C function: `rm_aerobasic_lifting_line_nonlinear`.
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
fun liftingLineNonlinear(aspectRatio: Double, taper: Double, alpha: DoubleArray, section: Section, damping: Double, tolerance: Double, maxSteps: Int, work: DoubleArray): WingMoment = AeroBasic.liftingLineNonlinear(aspectRatio, taper, alpha, section, damping, tolerance, maxSteps, work)

/**
 * Calls the C lifting_line_nonlinear function. See the user page for units and input ranges. An exception thrown by the section function is kept and thrown again after the C call.
 * C function: `rm_aerobasic_lifting_line_nonlinear_f32`.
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
fun liftingLineNonlinear(aspectRatio: Float, taper: Float, alpha: FloatArray, section: SectionF, damping: Float, tolerance: Float, maxSteps: Int, work: FloatArray): WingMomentF = AeroBasic.liftingLineNonlinear(aspectRatio, taper, alpha, section, damping, tolerance, maxSteps, work)

/**
 * Calls the C thwaites_theta function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_theta`.
 * @param x mutable flat array in C order
 * @param u mutable flat array in C order
 * @param nu the C nu argument
 * @return the computed result
 */
fun thwaitesTheta(x: DoubleArray, u: DoubleArray, nu: Double): Double = AeroBasic.thwaitesTheta(x, u, nu)

/**
 * Calls the C thwaites_theta function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_theta_f32`.
 * @param x mutable flat array in C order
 * @param u mutable flat array in C order
 * @param nu the C nu argument
 * @return the computed result
 */
fun thwaitesTheta(x: FloatArray, u: FloatArray, nu: Float): Float = AeroBasic.thwaitesTheta(x, u, nu)

/**
 * Calls the C thwaites_lambda function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_lambda`.
 * @param theta the C theta argument
 * @param nu the C nu argument
 * @param dudx the C dudx argument
 * @return the computed result
 */
fun thwaitesLambda(theta: Double, nu: Double, dudx: Double): Double = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Calls the C thwaites_lambda function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_lambda_f32`.
 * @param theta the C theta argument
 * @param nu the C nu argument
 * @param dudx the C dudx argument
 * @return the computed result
 */
fun thwaitesLambda(theta: Float, nu: Float, dudx: Float): Float = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Calls the C thwaites_l_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_l_cb`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun thwaitesLCb(lambda: Double): Double = AeroBasic.thwaitesLCb(lambda)

/**
 * Calls the C thwaites_l_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_l_cb_f32`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun thwaitesLCb(lambda: Float): Float = AeroBasic.thwaitesLCb(lambda)

/**
 * Calls the C thwaites_h_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_h_cb`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun thwaitesHCb(lambda: Double): Double = AeroBasic.thwaitesHCb(lambda)

/**
 * Calls the C thwaites_h_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_thwaites_h_cb_f32`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun thwaitesHCb(lambda: Float): Float = AeroBasic.thwaitesHCb(lambda)

/**
 * Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_delta_star_ratio`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpDeltaStarRatio(lambda: Double): Double = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Calls the C kp_delta_star_ratio function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_delta_star_ratio_f32`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpDeltaStarRatio(lambda: Float): Float = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Calls the C kp_theta_ratio function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_theta_ratio`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpThetaRatio(lambda: Double): Double = AeroBasic.kpThetaRatio(lambda)

/**
 * Calls the C kp_theta_ratio function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_theta_ratio_f32`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpThetaRatio(lambda: Float): Float = AeroBasic.kpThetaRatio(lambda)

/**
 * Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_wall_shear_parameter`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpWallShearParameter(lambda: Double): Double = AeroBasic.kpWallShearParameter(lambda)

/**
 * Calls the C kp_wall_shear_parameter function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_kp_wall_shear_parameter_f32`.
 * @param lambda the C lambda argument
 * @return the computed result
 */
fun kpWallShearParameter(lambda: Float): Float = AeroBasic.kpWallShearParameter(lambda)

/**
 * Calls the C head_h1_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_head_h1_cb`.
 * @param h the C h argument
 * @return the computed result
 */
fun headH1Cb(h: Double): Double = AeroBasic.headH1Cb(h)

/**
 * Calls the C head_h1_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_head_h1_cb_f32`.
 * @param h the C h argument
 * @return the computed result
 */
fun headH1Cb(h: Float): Float = AeroBasic.headH1Cb(h)

/**
 * Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_head_entrainment_f_cb`.
 * @param h1 the C h1 argument
 * @return the computed result
 */
fun headEntrainmentFCb(h1: Double): Double = AeroBasic.headEntrainmentFCb(h1)

/**
 * Calls the C head_entrainment_f_cb function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_head_entrainment_f_cb_f32`.
 * @param h1 the C h1 argument
 * @return the computed result
 */
fun headEntrainmentFCb(h1: Float): Float = AeroBasic.headEntrainmentFCb(h1)

/**
 * Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_ludwieg_tillmann_cf`.
 * @param h the C h argument
 * @param reTheta the C reTheta argument
 * @return the computed result
 */
fun ludwiegTillmannCf(h: Double, reTheta: Double): Double = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Calls the C ludwieg_tillmann_cf function. See the user page for units and input ranges.
 * C function: `rm_aerobasic_ludwieg_tillmann_cf_f32`.
 * @param h the C h argument
 * @param reTheta the C reTheta argument
 * @return the computed result
 */
fun ludwiegTillmannCf(h: Float, reTheta: Float): Float = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Decodes a packed C error code.
 * C function: `rm_aerobasic_error_kind`.
 * @param code the packed error code
 * @return the error kind
 */
fun errorKind(code: Int): ErrorKind = AeroBasic.errorKind(code)

/**
 * Calls AeroBasic.errorKindName.
 * C function: `rm_aerobasic_error_kind_name`.
 */
fun errorKindName(code: Int): String = AeroBasic.errorKindName(code)

/**
 * Calls AeroBasic.version.
 * C function: `rm_aerobasic_version`.
 */
fun version(): String = AeroBasic.version()

/**
 * Propagates uncertainty through naca4_thickness: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca4_thickness_u`.
 * @param te the exact te
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca4Thickness(t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca4Thickness(t, x, te)

/**
 * Propagates uncertainty through naca4_thickness: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca4_thickness_propagate`.
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca4ThicknessPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4ThicknessPropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca4_camber: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca4_camber_u`.
 * @param m the measured m
 * @param p the measured p
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca4Camber(m: Measured, p: Measured, x: Measured): UncertainResult = AeroBasic.naca4Camber(m, p, x)

/**
 * Propagates uncertainty through naca4_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca4_camber_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca4CamberPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca4CamberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca4_surface: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca4_surface_u`.
 * @param te the exact te
 * @param m the measured m
 * @param p the measured p
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca4Surface(m: Measured, p: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca4Surface(m, p, t, x, te)

/**
 * Propagates uncertainty through naca4_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca4_surface_propagate`.
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca4SurfacePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4SurfacePropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca4_thickness_max: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca4_thickness_max_u`.
 * @param te the exact te
 * @param t the measured t
 * @return the outputs in plain order with their warnings
 */
fun naca4ThicknessMax(t: Measured, te: Int): UncertainResult = AeroBasic.naca4ThicknessMax(t, te)

/**
 * Propagates uncertainty through naca4_thickness_max: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca4_thickness_max_propagate`.
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca4ThicknessMaxPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca4ThicknessMaxPropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through joukowski_point: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_joukowski_point_u`.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param theta the measured theta
 * @return the outputs in plain order with their warnings
 */
fun joukowskiPoint(mux: Measured, muy: Measured, theta: Measured): UncertainResult = AeroBasic.joukowskiPoint(mux, muy, theta)

/**
 * Propagates uncertainty through joukowski_point: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_joukowski_point_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun joukowskiPointPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiPointPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through joukowski_lift: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_joukowski_lift_u`.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 */
fun joukowskiLift(mux: Measured, muy: Measured, alpha: Measured): UncertainResult = AeroBasic.joukowskiLift(mux, muy, alpha)

/**
 * Propagates uncertainty through joukowski_lift: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_joukowski_lift_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun joukowskiLiftPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiLiftPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through joukowski_cp: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_joukowski_cp_u`.
 * @param mux the measured mux
 * @param muy the measured muy
 * @param alpha the measured alpha
 * @param theta the measured theta
 * @return the outputs in plain order with their warnings
 */
fun joukowskiCp(mux: Measured, muy: Measured, alpha: Measured, theta: Measured): UncertainResult = AeroBasic.joukowskiCp(mux, muy, alpha, theta)

/**
 * Propagates uncertainty through joukowski_cp: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_joukowski_cp_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun joukowskiCpPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.joukowskiCpPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through elliptic_wing: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_elliptic_wing_u`.
 * @param aspectRatio the measured aspectRatio
 * @param a0 the measured a0
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 */
fun ellipticWing(aspectRatio: Measured, a0: Measured, alpha: Measured): UncertainResult = AeroBasic.ellipticWing(aspectRatio, a0, alpha)

/**
 * Propagates uncertainty through elliptic_wing: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_elliptic_wing_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun ellipticWingPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.ellipticWingPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_constants: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca5_constants_u`.
 * @param designCl the measured designCl
 * @param p the measured p
 * @return the outputs in plain order with their warnings
 */
fun naca5Constants(designCl: Measured, p: Measured): UncertainResult = AeroBasic.naca5Constants(designCl, p)

/**
 * Propagates uncertainty through naca5_constants: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca5_constants_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca5ConstantsPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5ConstantsPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_camber: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca5_camber_u`.
 * @param designCl the measured designCl
 * @param p the measured p
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca5Camber(designCl: Measured, p: Measured, x: Measured): UncertainResult = AeroBasic.naca5Camber(designCl, p, x)

/**
 * Propagates uncertainty through naca5_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca5_camber_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca5CamberPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5CamberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_surface: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca5_surface_u`.
 * @param te the exact te
 * @param designCl the measured designCl
 * @param p the measured p
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca5Surface(designCl: Measured, p: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca5Surface(designCl, p, t, x, te)

/**
 * Propagates uncertainty through naca5_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca5_surface_propagate`.
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca5SurfacePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca5SurfacePropagate(values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca5_reflex_camber: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca5_reflex_camber_u`.
 * @param designation the exact designation
 * @param designCl the measured designCl
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca5ReflexCamber(designation: Int, designCl: Measured, x: Measured): UncertainResult = AeroBasic.naca5ReflexCamber(designation, designCl, x)

/**
 * Propagates uncertainty through naca5_reflex_camber: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca5_reflex_camber_propagate`.
 * @param designation the exact designation
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca5ReflexCamberPropagate(designation: Int, values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca5ReflexCamberPropagate(designation, values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca5_reflex_surface: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca5_reflex_surface_u`.
 * @param designation the exact designation
 * @param te the exact te
 * @param designCl the measured designCl
 * @param t the measured t
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca5ReflexSurface(designation: Int, designCl: Measured, t: Measured, x: Measured, te: Int): UncertainResult = AeroBasic.naca5ReflexSurface(designation, designCl, t, x, te)

/**
 * Propagates uncertainty through naca5_reflex_surface: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca5_reflex_surface_propagate`.
 * @param designation the exact designation
 * @param te the exact te
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca5ReflexSurfacePropagate(designation: Int, values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, te: Int): UncertainResult = AeroBasic.naca5ReflexSurfacePropagate(designation, values, stdDevs, correlation, te)

/**
 * Propagates uncertainty through naca6_mean_line: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca6_mean_line_u`.
 * @param a the measured a
 * @param designCl the measured designCl
 * @param x the measured x
 * @return the outputs in plain order with their warnings
 */
fun naca6MeanLine(a: Measured, designCl: Measured, x: Measured): UncertainResult = AeroBasic.naca6MeanLine(a, designCl, x)

/**
 * Propagates uncertainty through naca6_mean_line: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca6_mean_line_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca6MeanLinePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca6MeanLinePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through naca6_mean_line_g_h: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_naca6_mean_line_g_h_u`.
 * @param a the measured a
 * @return the outputs in plain order with their warnings
 */
fun naca6MeanLineGH(a: Measured): UncertainResult = AeroBasic.naca6MeanLineGH(a)

/**
 * Propagates uncertainty through naca6_mean_line_g_h: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_naca6_mean_line_g_h_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun naca6MeanLineGHPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.naca6MeanLineGHPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thin_naca4: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_thin_naca4_u`.
 * @param m the measured m
 * @param p the measured p
 * @param alpha the measured alpha
 * @return the outputs in plain order with their warnings
 */
fun thinNaca4(m: Measured, p: Measured, alpha: Measured): UncertainResult = AeroBasic.thinNaca4(m, p, alpha)

/**
 * Propagates uncertainty through thin_naca4: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_thin_naca4_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun thinNaca4Propagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thinNaca4Propagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thin_naca4_fourier: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_thin_naca4_fourier_u`.
 * @param n the exact n
 * @param m the measured m
 * @param p the measured p
 * @return the outputs in plain order with their warnings
 */
fun thinNaca4Fourier(m: Measured, p: Measured, n: Int): UncertainResult = AeroBasic.thinNaca4Fourier(m, p, n)

/**
 * Propagates uncertainty through thin_naca4_fourier: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_thin_naca4_fourier_propagate`.
 * @param n the exact n
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun thinNaca4FourierPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null, n: Int): UncertainResult = AeroBasic.thinNaca4FourierPropagate(values, stdDevs, correlation, n)

/**
 * Propagates uncertainty through thwaites_lambda: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_thwaites_lambda_u`.
 * @param theta the measured theta
 * @param nu the measured nu
 * @param dudx the measured dudx
 * @return the outputs in plain order with their warnings
 */
fun thwaitesLambda(theta: Measured, nu: Measured, dudx: Measured): UncertainResult = AeroBasic.thwaitesLambda(theta, nu, dudx)

/**
 * Propagates uncertainty through thwaites_lambda: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_thwaites_lambda_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun thwaitesLambdaPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesLambdaPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thwaites_l_cb: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_thwaites_l_cb_u`.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 */
fun thwaitesLCb(lambda: Measured): UncertainResult = AeroBasic.thwaitesLCb(lambda)

/**
 * Propagates uncertainty through thwaites_l_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_thwaites_l_cb_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun thwaitesLCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesLCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through thwaites_h_cb: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_thwaites_h_cb_u`.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 */
fun thwaitesHCb(lambda: Measured): UncertainResult = AeroBasic.thwaitesHCb(lambda)

/**
 * Propagates uncertainty through thwaites_h_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_thwaites_h_cb_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun thwaitesHCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.thwaitesHCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_delta_star_ratio: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_kp_delta_star_ratio_u`.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 */
fun kpDeltaStarRatio(lambda: Measured): UncertainResult = AeroBasic.kpDeltaStarRatio(lambda)

/**
 * Propagates uncertainty through kp_delta_star_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_kp_delta_star_ratio_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun kpDeltaStarRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpDeltaStarRatioPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_theta_ratio: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_kp_theta_ratio_u`.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 */
fun kpThetaRatio(lambda: Measured): UncertainResult = AeroBasic.kpThetaRatio(lambda)

/**
 * Propagates uncertainty through kp_theta_ratio: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_kp_theta_ratio_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun kpThetaRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpThetaRatioPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through kp_wall_shear_parameter: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_kp_wall_shear_parameter_u`.
 * @param lambda the measured lambda
 * @return the outputs in plain order with their warnings
 */
fun kpWallShearParameter(lambda: Measured): UncertainResult = AeroBasic.kpWallShearParameter(lambda)

/**
 * Propagates uncertainty through kp_wall_shear_parameter: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_kp_wall_shear_parameter_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun kpWallShearParameterPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.kpWallShearParameterPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through head_h1_cb: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_head_h1_cb_u`.
 * @param h the measured h
 * @return the outputs in plain order with their warnings
 */
fun headH1Cb(h: Measured): UncertainResult = AeroBasic.headH1Cb(h)

/**
 * Propagates uncertainty through head_h1_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_head_h1_cb_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun headH1CbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.headH1CbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through head_entrainment_f_cb: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_head_entrainment_f_cb_u`.
 * @param h1 the measured h1
 * @return the outputs in plain order with their warnings
 */
fun headEntrainmentFCb(h1: Measured): UncertainResult = AeroBasic.headEntrainmentFCb(h1)

/**
 * Propagates uncertainty through head_entrainment_f_cb: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_head_entrainment_f_cb_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun headEntrainmentFCbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.headEntrainmentFCbPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through ludwieg_tillmann_cf: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_ludwieg_tillmann_cf_u`.
 * @param h the measured h
 * @param reTheta the measured reTheta
 * @return the outputs in plain order with their warnings
 */
fun ludwiegTillmannCf(h: Measured, reTheta: Measured): UncertainResult = AeroBasic.ludwiegTillmannCf(h, reTheta)

/**
 * Propagates uncertainty through ludwieg_tillmann_cf: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_ludwieg_tillmann_cf_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun ludwiegTillmannCfPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.ludwiegTillmannCfPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through mach_from_impact_pressure: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_mach_from_impact_pressure_u`.
 * @param qc the measured impact pressure
 * @param staticPressure the measured static pressure
 * @return the outputs in plain order with their warnings
 */
fun machFromImpactPressure(qc: Measured, staticPressure: Measured): UncertainResult = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Propagates uncertainty through mach_from_impact_pressure: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_mach_from_impact_pressure_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun machFromImpactPressurePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.machFromImpactPressurePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through cas_from_mach: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_cas_from_mach_u`.
 * @param mach the measured Mach number
 * @param staticPressure the measured static pressure
 * @return the outputs in plain order with their warnings
 */
fun casFromMach(mach: Measured, staticPressure: Measured): UncertainResult = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Propagates uncertainty through cas_from_mach: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_cas_from_mach_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun casFromMachPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.casFromMachPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through tas_from_cas: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_tas_from_cas_u`.
 * @param cas the measured calibrated airspeed
 * @param staticPressure the measured static pressure
 * @param temperature the measured static temperature
 * @return the outputs in plain order with their warnings
 */
fun tasFromCas(cas: Measured, staticPressure: Measured, temperature: Measured): UncertainResult = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Propagates uncertainty through tas_from_cas: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_tas_from_cas_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun tasFromCasPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.tasFromCasPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through total_temperature: one measured value per real input, in plain order, no correlation.
 * C function: `rm_aero_basic_total_temperature_u`.
 * @param staticTemperature the measured static temperature
 * @param mach the measured Mach number
 * @param recoveryFactor the measured recovery factor
 * @return the outputs in plain order with their warnings
 */
fun totalTemperature(staticTemperature: Measured, mach: Measured, recoveryFactor: Measured): UncertainResult = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)

/**
 * Propagates uncertainty through total_temperature: arrays of values and standard deviations and an optional row-major correlation matrix (null is identity).
 * C function: `rm_aerobasic_total_temperature_propagate`.
 * @param values the nominal values
 * @param stdDevs the standard deviations
 * @param correlation the correlation matrix or null
 * @return the outputs in plain order with their warnings
 */
fun totalTemperaturePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: DoubleArray? = null): UncertainResult = AeroBasic.totalTemperaturePropagate(values, stdDevs, correlation)

/**
 * Calls the C cas_from_mach function.
 * C function: `rm_aerobasic_cas_from_mach`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromMach(mach: Double, staticPressure: Double): Double = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Calls the C cas_from_mach function in single precision.
 * C function: `rm_aerobasic_cas_from_mach_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromMach(mach: Float, staticPressure: Float): Float = AeroBasic.casFromMach(mach, staticPressure)

/**
 * Calls the C cas_from_mach_at_altitude function.
 * C function: `rm_aerobasic_cas_from_mach_at_altitude`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromMachAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.casFromMachAtAltitude(mach, altitude)

/**
 * Calls the C cas_from_mach_at_altitude function in single precision.
 * C function: `rm_aerobasic_cas_from_mach_at_altitude_f32`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromMachAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.casFromMachAtAltitude(mach, altitude)

/**
 * Calls the C cas_from_tas function.
 * C function: `rm_aerobasic_cas_from_tas`.
 * @param tas the tas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromTas(tas: Double, staticPressure: Double, temperature: Double): Double = AeroBasic.casFromTas(tas, staticPressure, temperature)

/**
 * Calls the C cas_from_tas function in single precision.
 * C function: `rm_aerobasic_cas_from_tas_f32`.
 * @param tas the tas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromTas(tas: Float, staticPressure: Float, temperature: Float): Float = AeroBasic.casFromTas(tas, staticPressure, temperature)

/**
 * Calls the C cas_from_tas_at_altitude function.
 * C function: `rm_aerobasic_cas_from_tas_at_altitude`.
 * @param tas the tas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromTasAtAltitude(tas: Double, altitude: Double): Double = AeroBasic.casFromTasAtAltitude(tas, altitude)

/**
 * Calls the C cas_from_tas_at_altitude function in single precision.
 * C function: `rm_aerobasic_cas_from_tas_at_altitude_f32`.
 * @param tas the tas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun casFromTasAtAltitude(tas: Float, altitude: Float): Float = AeroBasic.casFromTasAtAltitude(tas, altitude)

/**
 * Calls the C compressibility_ratio function.
 * C function: `rm_aerobasic_compressibility_ratio`.
 * @param mach the mach input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun compressibilityRatio(mach: Double): Double = AeroBasic.compressibilityRatio(mach)

/**
 * Calls the C compressibility_ratio function in single precision.
 * C function: `rm_aerobasic_compressibility_ratio_f32`.
 * @param mach the mach input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun compressibilityRatio(mach: Float): Float = AeroBasic.compressibilityRatio(mach)

/**
 * Calls the C dynamic_pressure function.
 * C function: `rm_aerobasic_dynamic_pressure`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressure(mach: Double, staticPressure: Double): Double = AeroBasic.dynamicPressure(mach, staticPressure)

/**
 * Calls the C dynamic_pressure function in single precision.
 * C function: `rm_aerobasic_dynamic_pressure_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressure(mach: Float, staticPressure: Float): Float = AeroBasic.dynamicPressure(mach, staticPressure)

/**
 * Calls the C dynamic_pressure_at_altitude function.
 * C function: `rm_aerobasic_dynamic_pressure_at_altitude`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.dynamicPressureAtAltitude(mach, altitude)

/**
 * Calls the C dynamic_pressure_at_altitude function in single precision.
 * C function: `rm_aerobasic_dynamic_pressure_at_altitude_f32`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.dynamicPressureAtAltitude(mach, altitude)

/**
 * Calls the C dynamic_pressure_from_tas function.
 * C function: `rm_aerobasic_dynamic_pressure_from_tas`.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureFromTas(tas: Double, density: Double): Double = AeroBasic.dynamicPressureFromTas(tas, density)

/**
 * Calls the C dynamic_pressure_from_tas function in single precision.
 * C function: `rm_aerobasic_dynamic_pressure_from_tas_f32`.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureFromTas(tas: Float, density: Float): Float = AeroBasic.dynamicPressureFromTas(tas, density)

/**
 * Calls the C dynamic_pressure_gamma function.
 * C function: `rm_aerobasic_dynamic_pressure_gamma`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureGamma(mach: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.dynamicPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C dynamic_pressure_gamma function in single precision.
 * C function: `rm_aerobasic_dynamic_pressure_gamma_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun dynamicPressureGamma(mach: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.dynamicPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C eas_from_cas function.
 * C function: `rm_aerobasic_eas_from_cas`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromCas(cas: Double, staticPressure: Double): Double = AeroBasic.easFromCas(cas, staticPressure)

/**
 * Calls the C eas_from_cas function in single precision.
 * C function: `rm_aerobasic_eas_from_cas_f32`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromCas(cas: Float, staticPressure: Float): Float = AeroBasic.easFromCas(cas, staticPressure)

/**
 * Calls the C eas_from_cas_at_altitude function.
 * C function: `rm_aerobasic_eas_from_cas_at_altitude`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.easFromCasAtAltitude(cas, altitude)

/**
 * Calls the C eas_from_cas_at_altitude function in single precision.
 * C function: `rm_aerobasic_eas_from_cas_at_altitude_f32`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.easFromCasAtAltitude(cas, altitude)

/**
 * Calls the C eas_from_mach function.
 * C function: `rm_aerobasic_eas_from_mach`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromMach(mach: Double, staticPressure: Double): Double = AeroBasic.easFromMach(mach, staticPressure)

/**
 * Calls the C eas_from_mach function in single precision.
 * C function: `rm_aerobasic_eas_from_mach_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromMach(mach: Float, staticPressure: Float): Float = AeroBasic.easFromMach(mach, staticPressure)

/**
 * Calls the C eas_from_tas function.
 * C function: `rm_aerobasic_eas_from_tas`.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromTas(tas: Double, density: Double): Double = AeroBasic.easFromTas(tas, density)

/**
 * Calls the C eas_from_tas function in single precision.
 * C function: `rm_aerobasic_eas_from_tas_f32`.
 * @param tas the tas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun easFromTas(tas: Float, density: Float): Float = AeroBasic.easFromTas(tas, density)

/**
 * Calls the C feet_to_m function.
 * C function: `rm_aerobasic_feet_to_m`.
 * @param feet the feet input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun feetToM(feet: Double): Double = AeroBasic.feetToM(feet)

/**
 * Calls the C feet_to_m function in single precision.
 * C function: `rm_aerobasic_feet_to_m_f32`.
 * @param feet the feet input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun feetToM(feet: Float): Float = AeroBasic.feetToM(feet)

/**
 * Calls the C impact_pressure function.
 * C function: `rm_aerobasic_impact_pressure`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressure(mach: Double, staticPressure: Double): Double = AeroBasic.impactPressure(mach, staticPressure)

/**
 * Calls the C impact_pressure function in single precision.
 * C function: `rm_aerobasic_impact_pressure_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressure(mach: Float, staticPressure: Float): Float = AeroBasic.impactPressure(mach, staticPressure)

/**
 * Calls the C impact_pressure_at_altitude function.
 * C function: `rm_aerobasic_impact_pressure_at_altitude`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressureAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.impactPressureAtAltitude(mach, altitude)

/**
 * Calls the C impact_pressure_at_altitude function in single precision.
 * C function: `rm_aerobasic_impact_pressure_at_altitude_f32`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressureAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.impactPressureAtAltitude(mach, altitude)

/**
 * Calls the C impact_pressure_gamma function.
 * C function: `rm_aerobasic_impact_pressure_gamma`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressureGamma(mach: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.impactPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C impact_pressure_gamma function in single precision.
 * C function: `rm_aerobasic_impact_pressure_gamma_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun impactPressureGamma(mach: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.impactPressureGamma(mach, staticPressure, gamma)

/**
 * Calls the C kinematic_viscosity function.
 * C function: `rm_aerobasic_kinematic_viscosity`.
 * @param mu the mu input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun kinematicViscosity(mu: Double, density: Double): Double = AeroBasic.kinematicViscosity(mu, density)

/**
 * Calls the C kinematic_viscosity function in single precision.
 * C function: `rm_aerobasic_kinematic_viscosity_f32`.
 * @param mu the mu input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun kinematicViscosity(mu: Float, density: Float): Float = AeroBasic.kinematicViscosity(mu, density)

/**
 * Calls the C knots_to_ms function.
 * C function: `rm_aerobasic_knots_to_ms`.
 * @param knots the knots input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun knotsToMs(knots: Double): Double = AeroBasic.knotsToMs(knots)

/**
 * Calls the C knots_to_ms function in single precision.
 * C function: `rm_aerobasic_knots_to_ms_f32`.
 * @param knots the knots input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun knotsToMs(knots: Float): Float = AeroBasic.knotsToMs(knots)

/**
 * Calls the C mach_from_cas function.
 * C function: `rm_aerobasic_mach_from_cas`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromCas(cas: Double, staticPressure: Double): Double = AeroBasic.machFromCas(cas, staticPressure)

/**
 * Calls the C mach_from_cas function in single precision.
 * C function: `rm_aerobasic_mach_from_cas_f32`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromCas(cas: Float, staticPressure: Float): Float = AeroBasic.machFromCas(cas, staticPressure)

/**
 * Calls the C mach_from_cas_at_altitude function.
 * C function: `rm_aerobasic_mach_from_cas_at_altitude`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.machFromCasAtAltitude(cas, altitude)

/**
 * Calls the C mach_from_cas_at_altitude function in single precision.
 * C function: `rm_aerobasic_mach_from_cas_at_altitude_f32`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.machFromCasAtAltitude(cas, altitude)

/**
 * Calls the C mach_from_impact_pressure function.
 * C function: `rm_aerobasic_mach_from_impact_pressure`.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromImpactPressure(qc: Double, staticPressure: Double): Double = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Calls the C mach_from_impact_pressure function in single precision.
 * C function: `rm_aerobasic_mach_from_impact_pressure_f32`.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromImpactPressure(qc: Float, staticPressure: Float): Float = AeroBasic.machFromImpactPressure(qc, staticPressure)

/**
 * Calls the C mach_from_impact_pressure_gamma function.
 * C function: `rm_aerobasic_mach_from_impact_pressure_gamma`.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromImpactPressureGamma(qc: Double, staticPressure: Double, gamma: Double): Double = AeroBasic.machFromImpactPressureGamma(qc, staticPressure, gamma)

/**
 * Calls the C mach_from_impact_pressure_gamma function in single precision.
 * C function: `rm_aerobasic_mach_from_impact_pressure_gamma_f32`.
 * @param qc the qc input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param gamma the gamma input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromImpactPressureGamma(qc: Float, staticPressure: Float, gamma: Float): Float = AeroBasic.machFromImpactPressureGamma(qc, staticPressure, gamma)

/**
 * Calls the C mach_from_tas function.
 * C function: `rm_aerobasic_mach_from_tas`.
 * @param tas the tas input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromTas(tas: Double, temperature: Double): Double = AeroBasic.machFromTas(tas, temperature)

/**
 * Calls the C mach_from_tas function in single precision.
 * C function: `rm_aerobasic_mach_from_tas_f32`.
 * @param tas the tas input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun machFromTas(tas: Float, temperature: Float): Float = AeroBasic.machFromTas(tas, temperature)

/**
 * Calls the C reynolds_number function.
 * C function: `rm_aerobasic_reynolds_number`.
 * @param density the density input in SI units
 * @param speed the speed input in SI units
 * @param length the length input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun reynoldsNumber(density: Double, speed: Double, length: Double, mu: Double): Double = AeroBasic.reynoldsNumber(density, speed, length, mu)

/**
 * Calls the C reynolds_number function in single precision.
 * C function: `rm_aerobasic_reynolds_number_f32`.
 * @param density the density input in SI units
 * @param speed the speed input in SI units
 * @param length the length input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun reynoldsNumber(density: Float, speed: Float, length: Float, mu: Float): Float = AeroBasic.reynoldsNumber(density, speed, length, mu)

/**
 * Calls the C reynolds_per_length function.
 * C function: `rm_aerobasic_reynolds_per_length`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun reynoldsPerLength(mach: Double, staticPressure: Double, temperature: Double, mu: Double): Double = AeroBasic.reynoldsPerLength(mach, staticPressure, temperature, mu)

/**
 * Calls the C reynolds_per_length function in single precision.
 * C function: `rm_aerobasic_reynolds_per_length_f32`.
 * @param mach the mach input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @param mu the mu input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun reynoldsPerLength(mach: Float, staticPressure: Float, temperature: Float, mu: Float): Float = AeroBasic.reynoldsPerLength(mach, staticPressure, temperature, mu)

/**
 * Calls the C static_temperature function.
 * C function: `rm_aerobasic_static_temperature`.
 * @param totalTemperature the total temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun staticTemperature(totalTemperature: Double, mach: Double, recoveryFactor: Double): Double = AeroBasic.staticTemperature(totalTemperature, mach, recoveryFactor)

/**
 * Calls the C static_temperature function in single precision.
 * C function: `rm_aerobasic_static_temperature_f32`.
 * @param totalTemperature the total temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun staticTemperature(totalTemperature: Float, mach: Float, recoveryFactor: Float): Float = AeroBasic.staticTemperature(totalTemperature, mach, recoveryFactor)

/**
 * Calls the C sutherland_viscosity function.
 * C function: `rm_aerobasic_sutherland_viscosity`.
 * @param t the t input in SI units
 * @param muRef the mu ref input in SI units
 * @param tRef the t ref input in SI units
 * @param s the s input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun sutherlandViscosity(t: Double, muRef: Double, tRef: Double, s: Double): Double = AeroBasic.sutherlandViscosity(t, muRef, tRef, s)

/**
 * Calls the C sutherland_viscosity function in single precision.
 * C function: `rm_aerobasic_sutherland_viscosity_f32`.
 * @param t the t input in SI units
 * @param muRef the mu ref input in SI units
 * @param tRef the t ref input in SI units
 * @param s the s input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun sutherlandViscosity(t: Float, muRef: Float, tRef: Float, s: Float): Float = AeroBasic.sutherlandViscosity(t, muRef, tRef, s)

/**
 * Calls the C tas_from_cas function.
 * C function: `rm_aerobasic_tas_from_cas`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromCas(cas: Double, staticPressure: Double, temperature: Double): Double = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Calls the C tas_from_cas function in single precision.
 * C function: `rm_aerobasic_tas_from_cas_f32`.
 * @param cas the cas input in SI units
 * @param staticPressure the static pressure input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromCas(cas: Float, staticPressure: Float, temperature: Float): Float = AeroBasic.tasFromCas(cas, staticPressure, temperature)

/**
 * Calls the C tas_from_cas_at_altitude function.
 * C function: `rm_aerobasic_tas_from_cas_at_altitude`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromCasAtAltitude(cas: Double, altitude: Double): Double = AeroBasic.tasFromCasAtAltitude(cas, altitude)

/**
 * Calls the C tas_from_cas_at_altitude function in single precision.
 * C function: `rm_aerobasic_tas_from_cas_at_altitude_f32`.
 * @param cas the cas input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromCasAtAltitude(cas: Float, altitude: Float): Float = AeroBasic.tasFromCasAtAltitude(cas, altitude)

/**
 * Calls the C tas_from_eas function.
 * C function: `rm_aerobasic_tas_from_eas`.
 * @param eas the eas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromEas(eas: Double, density: Double): Double = AeroBasic.tasFromEas(eas, density)

/**
 * Calls the C tas_from_eas function in single precision.
 * C function: `rm_aerobasic_tas_from_eas_f32`.
 * @param eas the eas input in SI units
 * @param density the density input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromEas(eas: Float, density: Float): Float = AeroBasic.tasFromEas(eas, density)

/**
 * Calls the C tas_from_mach function.
 * C function: `rm_aerobasic_tas_from_mach`.
 * @param mach the mach input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromMach(mach: Double, temperature: Double): Double = AeroBasic.tasFromMach(mach, temperature)

/**
 * Calls the C tas_from_mach function in single precision.
 * C function: `rm_aerobasic_tas_from_mach_f32`.
 * @param mach the mach input in SI units
 * @param temperature the temperature input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromMach(mach: Float, temperature: Float): Float = AeroBasic.tasFromMach(mach, temperature)

/**
 * Calls the C tas_from_mach_at_altitude function.
 * C function: `rm_aerobasic_tas_from_mach_at_altitude`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromMachAtAltitude(mach: Double, altitude: Double): Double = AeroBasic.tasFromMachAtAltitude(mach, altitude)

/**
 * Calls the C tas_from_mach_at_altitude function in single precision.
 * C function: `rm_aerobasic_tas_from_mach_at_altitude_f32`.
 * @param mach the mach input in SI units
 * @param altitude the altitude input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun tasFromMachAtAltitude(mach: Float, altitude: Float): Float = AeroBasic.tasFromMachAtAltitude(mach, altitude)

/**
 * Calls the C total_temperature function.
 * C function: `rm_aerobasic_total_temperature`.
 * @param staticTemperature the static temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun totalTemperature(staticTemperature: Double, mach: Double, recoveryFactor: Double): Double = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)

/**
 * Calls the C total_temperature function in single precision.
 * C function: `rm_aerobasic_total_temperature_f32`.
 * @param staticTemperature the static temperature input in SI units
 * @param mach the mach input in SI units
 * @param recoveryFactor the recovery factor input in SI units
 * @return the computed result
 * @throws AeroBasicException when an input is out of range
 */
fun totalTemperature(staticTemperature: Float, mach: Float, recoveryFactor: Float): Float = AeroBasic.totalTemperature(staticTemperature, mach, recoveryFactor)
