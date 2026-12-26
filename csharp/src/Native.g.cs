// Native declarations. Generated from capi/include/ricemath_aerobasic.h.
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace RiceMath.AeroBasic;

internal static unsafe partial class Native
{
    internal const string Library = "ricemath_aero_basic_capi";

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_solve_dense(double* a, nuint aLen, nuint n, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_solve_dense_f32(float* a, nuint aLen, nuint n, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness(double t, double x, int te, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness_f32(float t, float x, int te, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_camber(double m, double p, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_camber_f32(float m, float p, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_surface(double m, double p, double t, double x, int te, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_surface_f32(float m, float p, float t, float x, int te, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness_max(double t, int te, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_thickness_max_f32(float t, int te, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_point(double mux, double muy, double theta, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_point_f32(float mux, float muy, float theta, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_lift(double mux, double muy, double alpha, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_lift_f32(float mux, float muy, float alpha, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_cp(double mux, double muy, double alpha, double theta, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_joukowski_cp_f32(float mux, float muy, float alpha, float theta, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line(double aspectRatio, double taper, double alphaRoot, double washout, double a0, nuint n, double* work, nuint workLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line_f32(float aspectRatio, float taper, float alphaRoot, float washout, float a0, nuint n, float* work, nuint workLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_elliptic_wing(double aspectRatio, double a0, double alpha, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_elliptic_wing_f32(float aspectRatio, float a0, float alpha, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_constants(double designCl, double p, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_constants_f32(float designCl, float p, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_camber(double designCl, double p, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_camber_f32(float designCl, float p, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_surface(double designCl, double p, double t, double x, int te, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_surface_f32(float designCl, float p, float t, float x, int te, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_nodes(double m, double p, double t, int te, double* @out, nuint outLen, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca4_nodes_f32(float m, float p, float t, int te, float* @out, nuint outLen, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_hess_smith(double* nodes, nuint nodesLen, double alpha, double* work, nuint workLen, double* cp, nuint cpLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_hess_smith_f32(float* nodes, nuint nodesLen, float alpha, float* work, nuint workLen, float* cp, nuint cpLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_constants(int designation, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_constants_f32(int designation, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_camber(int designation, double designCl, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_camber_f32(int designation, float designCl, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_surface(int designation, double designCl, double t, double x, int te, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca5_reflex_surface_f32(int designation, float designCl, float t, float x, int te, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line(double a, double designCl, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line_f32(float a, float designCl, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line_g_h(double a, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_mean_line_g_h_f32(float a, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_thickness(int family, double t, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_thickness_f32(int family, float t, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_thickness_max(int family, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_thickness_max_f32(int family, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_leading_edge_radius(int family, double t, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_leading_edge_radius_f32(int family, float t, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_surface(int family, double t, double a, double designCl, double x, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_naca6_surface_f32(int family, float t, float a, float designCl, float x, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4(double m, double p, double alpha, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4_f32(float m, float p, float alpha, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4_fourier(double m, double p, uint n, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thin_naca4_fourier_f32(float m, float p, uint n, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_vlm(double aspectRatio, double taper, double sweep, double alpha, nuint n, double* work, nuint workLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_vlm_f32(float aspectRatio, float taper, float sweep, float alpha, nuint n, float* work, nuint workLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_theta(double* x, double* u, nuint len, double nu, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_theta_f32(float* x, float* u, nuint len, float nu, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_lambda(double theta, double nu, double dudx, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_lambda_f32(float theta, float nu, float dudx, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_l_cb(double lambda, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_l_cb_f32(float lambda, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_h_cb(double lambda, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_thwaites_h_cb_f32(float lambda, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_delta_star_ratio(double lambda, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_delta_star_ratio_f32(float lambda, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_theta_ratio(double lambda, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_theta_ratio_f32(float lambda, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_wall_shear_parameter(double lambda, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kp_wall_shear_parameter_f32(float lambda, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_h1_cb(double h, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_h1_cb_f32(float h, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_entrainment_f_cb(double h1, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_head_entrainment_f_cb_f32(float h1, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_ludwieg_tillmann_cf(double h, double reTheta, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_ludwieg_tillmann_cf_f32(float h, float reTheta, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_vlm_general(double aspectRatio, double taper, double sweep, double alpha, nuint strips, nuint rows, int spacing, double dihedral, double* camberSlope, nuint camberSlopeLen, double* momentRef, double* work, nuint workLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_vlm_general_f32(float aspectRatio, float taper, float sweep, float alpha, nuint strips, nuint rows, int spacing, float dihedral, float* camberSlope, nuint camberSlopeLen, float* momentRef, float* work, nuint workLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line_general(double aspectRatio, double taper, double* alpha, nuint alphaLen, double a0, double* work, nuint workLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line_general_f32(float aspectRatio, float taper, float* alpha, nuint alphaLen, float a0, float* work, nuint workLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line_nonlinear(double aspectRatio, double taper, double* alpha, nuint alphaLen, nint section, nint context, double damping, double tolerance, uint maxSteps, double* work, nuint workLen, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_lifting_line_nonlinear_f32(float aspectRatio, float taper, float* alpha, nuint alphaLen, nint section, nint context, float damping, float tolerance, uint maxSteps, float* work, nuint workLen, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_standard_atmosphere(double h, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_standard_atmosphere_f32(float h, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_geopotential_altitude(double z, double r0, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_geopotential_altitude_f32(float z, float r0, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_geometric_altitude(double h, double r0, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_geometric_altitude_f32(float h, float r0, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_pressure_altitude(double p, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_pressure_altitude_f32(float p, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_density_altitude(double rho, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_density_altitude_f32(float rho, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_prandtl_glauert(double value, double mach, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_prandtl_glauert_f32(float value, float mach, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure_gamma(double mach, double staticPressure, double gamma, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure_gamma_f32(float mach, float staticPressure, float gamma, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure(double mach, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure_f32(float mach, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_impact_pressure_gamma(double qc, double staticPressure, double gamma, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_impact_pressure_gamma_f32(float qc, float staticPressure, float gamma, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_impact_pressure(double qc, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_impact_pressure_f32(float qc, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_mach(double mach, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_mach_f32(float mach, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_cas(double cas, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_cas_f32(float cas, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_mach(double mach, double temperature, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_mach_f32(float mach, float temperature, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_tas(double tas, double temperature, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_tas_f32(float tas, float temperature, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_tas(double tas, double staticPressure, double temperature, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_tas_f32(float tas, float staticPressure, float temperature, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_cas(double cas, double staticPressure, double temperature, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_cas_f32(float cas, float staticPressure, float temperature, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_mach(double mach, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_mach_f32(float mach, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_tas(double tas, double density, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_tas_f32(float tas, float density, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_eas(double eas, double density, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_eas_f32(float eas, float density, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_cas(double cas, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_cas_f32(float cas, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_gamma(double mach, double staticPressure, double gamma, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_gamma_f32(float mach, float staticPressure, float gamma, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure(double mach, double staticPressure, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_f32(float mach, float staticPressure, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_from_tas(double tas, double density, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_from_tas_f32(float tas, float density, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_compressibility_ratio(double mach, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_compressibility_ratio_f32(float mach, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_total_temperature(double staticTemperature, double mach, double recoveryFactor, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_total_temperature_f32(float staticTemperature, float mach, float recoveryFactor, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_static_temperature(double totalTemperature, double mach, double recoveryFactor, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_static_temperature_f32(float totalTemperature, float mach, float recoveryFactor, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_knots_to_ms(double knots, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_knots_to_ms_f32(float knots, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_feet_to_m(double feet, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_feet_to_m_f32(float feet, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure_at_altitude(double mach, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_impact_pressure_at_altitude_f32(float mach, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_mach_at_altitude(double mach, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_mach_at_altitude_f32(float mach, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_cas_at_altitude(double cas, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_mach_from_cas_at_altitude_f32(float cas, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_mach_at_altitude(double mach, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_mach_at_altitude_f32(float mach, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_cas_at_altitude(double cas, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_tas_from_cas_at_altitude_f32(float cas, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_tas_at_altitude(double tas, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_cas_from_tas_at_altitude_f32(float tas, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_cas_at_altitude(double cas, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_eas_from_cas_at_altitude_f32(float cas, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_at_altitude(double mach, double altitude, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_dynamic_pressure_at_altitude_f32(float mach, float altitude, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_sutherland_viscosity(double t, double muRef, double tRef, double s, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_sutherland_viscosity_f32(float t, float muRef, float tRef, float s, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kinematic_viscosity(double mu, double density, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_kinematic_viscosity_f32(float mu, float density, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_reynolds_number(double density, double speed, double length, double mu, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_reynolds_number_f32(float density, float speed, float length, float mu, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_reynolds_per_length(double mach, double staticPressure, double temperature, double mu, double* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_reynolds_per_length_f32(float mach, float staticPressure, float temperature, float mu, float* @out, NativeDetail* detail);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial int rm_aerobasic_error_kind(int code);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial nint rm_aerobasic_error_kind_name(int code);

    [LibraryImport(Library)]
    [UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])]
    internal static partial nint rm_aerobasic_version();

}
