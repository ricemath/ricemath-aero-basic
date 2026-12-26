// Dispatch of the fixture rows. Generated from capi/include/ricemath_aerobasic.h.
using RiceMath.AeroBasic;

namespace RiceMath.AeroBasic.Tests;

internal static partial class Dispatch
{
    internal static double[] Call64(string name, double[] a, TrailingEdge te, int n)
    {
        switch (name)
        {
            case "solve_dense": { int size = (int)((Math.Sqrt(1 + 4 * a.Length) - 1) / 2); if (size * (size + 1) != a.Length) size = 0; return Flat(Aero.SolveDense(Conv(a, new double[0]), size)); }
            case "naca4_thickness": return Flat(Aero.Naca4Thickness((double)a[0], (double)a[1], te));
            case "naca4_camber": return Flat(Aero.Naca4Camber((double)a[0], (double)a[1], (double)a[2]));
            case "naca4_surface": return Flat(Aero.Naca4Surface((double)a[0], (double)a[1], (double)a[2], (double)a[3], te));
            case "naca4_thickness_max": return Flat(Aero.Naca4ThicknessMax((double)a[0], te));
            case "joukowski_point": return Flat(Aero.JoukowskiPoint((double)a[0], (double)a[1], (double)a[2]));
            case "joukowski_lift": return Flat(Aero.JoukowskiLift((double)a[0], (double)a[1], (double)a[2]));
            case "joukowski_cp": return Flat(Aero.JoukowskiCp((double)a[0], (double)a[1], (double)a[2], (double)a[3]));
            case "lifting_line": return Flat(Aero.LiftingLine((double)a[0], (double)a[1], (double)a[2], (double)a[3], (double)a[4], n, new double[n * (n + 1)]));
            case "elliptic_wing": return Flat(Aero.EllipticWing((double)a[0], (double)a[1], (double)a[2]));
            case "naca5_constants": return Flat(Aero.Naca5Constants((double)a[0], (double)a[1]));
            case "naca5_camber": return Flat(Aero.Naca5Camber((double)a[0], (double)a[1], (double)a[2]));
            case "naca5_surface": return Flat(Aero.Naca5Surface((double)a[0], (double)a[1], (double)a[2], (double)a[3], te));
            case "naca4_nodes": { var o = new double[2 * (n + 1)]; Aero.Naca4Nodes((double)a[0], (double)a[1], (double)a[2], te, o); return Flat(o); }
            case "hess_smith": { int nodes = (a.Length - 1) / 2; var cp = new double[Math.Max(0, nodes - 1)]; var head = Aero.HessSmith(Conv(a[1..], new double[0]), (double)a[0], new double[nodes * (nodes + 1)], cp); return [.. Flat(head), .. Flat(cp)]; }
            case "naca5_reflex_constants": return Flat(Aero.Naca5ReflexConstants((int)a[0]));
            case "naca5_reflex_camber": return Flat(Aero.Naca5ReflexCamber((int)a[0], (double)a[1], (double)a[2]));
            case "naca5_reflex_surface": return Flat(Aero.Naca5ReflexSurface((int)a[0], (double)a[1], (double)a[2], (double)a[3], te));
            case "naca6_mean_line": return Flat(Aero.Naca6MeanLine((double)a[0], (double)a[1], (double)a[2]));
            case "naca6_mean_line_g_h": return Flat(Aero.Naca6MeanLineGH((double)a[0]));
            case "naca6_thickness": return Flat(Aero.Naca6Thickness((int)a[0], (double)a[1], (double)a[2]));
            case "naca6_thickness_max": return Flat(Aero.Naca6ThicknessMax((int)a[0]));
            case "naca6_leading_edge_radius": return Flat(Aero.Naca6LeadingEdgeRadius((int)a[0], (double)a[1]));
            case "naca6_surface": return Flat(Aero.Naca6Surface((int)a[0], (double)a[1], (double)a[2], (double)a[3], (double)a[4]));
            case "thin_naca4": return Flat(Aero.ThinNaca4((double)a[0], (double)a[1], (double)a[2]));
            case "thin_naca4_fourier": return Flat(Aero.ThinNaca4Fourier((double)a[0], (double)a[1], (uint)n));
            case "vlm": return Flat(Aero.Vlm((double)a[0], (double)a[1], (double)a[2], (double)a[3], n, new double[n * (n + 1)]));
            case "thwaites_lambda": return Flat(Aero.ThwaitesLambda((double)a[0], (double)a[1], (double)a[2]));
            case "thwaites_l_cb": return Flat(Aero.ThwaitesLCb((double)a[0]));
            case "thwaites_h_cb": return Flat(Aero.ThwaitesHCb((double)a[0]));
            case "kp_delta_star_ratio": return Flat(Aero.KpDeltaStarRatio((double)a[0]));
            case "kp_theta_ratio": return Flat(Aero.KpThetaRatio((double)a[0]));
            case "kp_wall_shear_parameter": return Flat(Aero.KpWallShearParameter((double)a[0]));
            case "head_h1_cb": return Flat(Aero.HeadH1Cb((double)a[0]));
            case "head_entrainment_f_cb": return Flat(Aero.HeadEntrainmentFCb((double)a[0]));
            case "ludwieg_tillmann_cf": return Flat(Aero.LudwiegTillmannCf((double)a[0], (double)a[1]));
            case "standard_atmosphere": return Flat(Aero.StandardAtmosphere((double)a[0]));
            case "geopotential_altitude": return Flat(Aero.GeopotentialAltitude((double)a[0], (double)a[1]));
            case "geometric_altitude": return Flat(Aero.GeometricAltitude((double)a[0], (double)a[1]));
            case "pressure_altitude": return Flat(Aero.PressureAltitude((double)a[0]));
            case "density_altitude": return Flat(Aero.DensityAltitude((double)a[0]));
            case "prandtl_glauert": return Flat(Aero.PrandtlGlauert((double)a[0], (double)a[1]));
            case "impact_pressure_gamma": return Flat(Aero.ImpactPressureGamma((double)a[0], (double)a[1], (double)a[2]));
            case "impact_pressure": return Flat(Aero.ImpactPressure((double)a[0], (double)a[1]));
            case "mach_from_impact_pressure_gamma": return Flat(Aero.MachFromImpactPressureGamma((double)a[0], (double)a[1], (double)a[2]));
            case "mach_from_impact_pressure": return Flat(Aero.MachFromImpactPressure((double)a[0], (double)a[1]));
            case "cas_from_mach": return Flat(Aero.CasFromMach((double)a[0], (double)a[1]));
            case "mach_from_cas": return Flat(Aero.MachFromCas((double)a[0], (double)a[1]));
            case "tas_from_mach": return Flat(Aero.TasFromMach((double)a[0], (double)a[1]));
            case "mach_from_tas": return Flat(Aero.MachFromTas((double)a[0], (double)a[1]));
            case "cas_from_tas": return Flat(Aero.CasFromTas((double)a[0], (double)a[1], (double)a[2]));
            case "tas_from_cas": return Flat(Aero.TasFromCas((double)a[0], (double)a[1], (double)a[2]));
            case "eas_from_mach": return Flat(Aero.EasFromMach((double)a[0], (double)a[1]));
            case "eas_from_tas": return Flat(Aero.EasFromTas((double)a[0], (double)a[1]));
            case "tas_from_eas": return Flat(Aero.TasFromEas((double)a[0], (double)a[1]));
            case "eas_from_cas": return Flat(Aero.EasFromCas((double)a[0], (double)a[1]));
            case "dynamic_pressure_gamma": return Flat(Aero.DynamicPressureGamma((double)a[0], (double)a[1], (double)a[2]));
            case "dynamic_pressure": return Flat(Aero.DynamicPressure((double)a[0], (double)a[1]));
            case "dynamic_pressure_from_tas": return Flat(Aero.DynamicPressureFromTas((double)a[0], (double)a[1]));
            case "compressibility_ratio": return Flat(Aero.CompressibilityRatio((double)a[0]));
            case "total_temperature": return Flat(Aero.TotalTemperature((double)a[0], (double)a[1], (double)a[2]));
            case "static_temperature": return Flat(Aero.StaticTemperature((double)a[0], (double)a[1], (double)a[2]));
            case "knots_to_ms": return Flat(Aero.KnotsToMs((double)a[0]));
            case "feet_to_m": return Flat(Aero.FeetToM((double)a[0]));
            case "impact_pressure_at_altitude": return Flat(Aero.ImpactPressureAtAltitude((double)a[0], (double)a[1]));
            case "cas_from_mach_at_altitude": return Flat(Aero.CasFromMachAtAltitude((double)a[0], (double)a[1]));
            case "mach_from_cas_at_altitude": return Flat(Aero.MachFromCasAtAltitude((double)a[0], (double)a[1]));
            case "tas_from_mach_at_altitude": return Flat(Aero.TasFromMachAtAltitude((double)a[0], (double)a[1]));
            case "tas_from_cas_at_altitude": return Flat(Aero.TasFromCasAtAltitude((double)a[0], (double)a[1]));
            case "cas_from_tas_at_altitude": return Flat(Aero.CasFromTasAtAltitude((double)a[0], (double)a[1]));
            case "eas_from_cas_at_altitude": return Flat(Aero.EasFromCasAtAltitude((double)a[0], (double)a[1]));
            case "dynamic_pressure_at_altitude": return Flat(Aero.DynamicPressureAtAltitude((double)a[0], (double)a[1]));
            case "sutherland_viscosity": return Flat(Aero.SutherlandViscosity((double)a[0], (double)a[1], (double)a[2], (double)a[3]));
            case "kinematic_viscosity": return Flat(Aero.KinematicViscosity((double)a[0], (double)a[1]));
            case "reynolds_number": return Flat(Aero.ReynoldsNumber((double)a[0], (double)a[1], (double)a[2], (double)a[3]));
            case "reynolds_per_length": return Flat(Aero.ReynoldsPerLength((double)a[0], (double)a[1], (double)a[2], (double)a[3]));
            default: throw new ArgumentException("unknown function " + name);
        }
    }

    internal static double[] Call32(string name, double[] a, TrailingEdge te, int n)
    {
        switch (name)
        {
            case "solve_dense": { int size = (int)((Math.Sqrt(1 + 4 * a.Length) - 1) / 2); if (size * (size + 1) != a.Length) size = 0; return Flat(Aero.SolveDense(Conv(a, new float[0]), size)); }
            case "naca4_thickness": return Flat(Aero.Naca4Thickness((float)a[0], (float)a[1], te));
            case "naca4_camber": return Flat(Aero.Naca4Camber((float)a[0], (float)a[1], (float)a[2]));
            case "naca4_surface": return Flat(Aero.Naca4Surface((float)a[0], (float)a[1], (float)a[2], (float)a[3], te));
            case "naca4_thickness_max": return Flat(Aero.Naca4ThicknessMax((float)a[0], te));
            case "joukowski_point": return Flat(Aero.JoukowskiPoint((float)a[0], (float)a[1], (float)a[2]));
            case "joukowski_lift": return Flat(Aero.JoukowskiLift((float)a[0], (float)a[1], (float)a[2]));
            case "joukowski_cp": return Flat(Aero.JoukowskiCp((float)a[0], (float)a[1], (float)a[2], (float)a[3]));
            case "lifting_line": return Flat(Aero.LiftingLine((float)a[0], (float)a[1], (float)a[2], (float)a[3], (float)a[4], n, new float[n * (n + 1)]));
            case "elliptic_wing": return Flat(Aero.EllipticWing((float)a[0], (float)a[1], (float)a[2]));
            case "naca5_constants": return Flat(Aero.Naca5Constants((float)a[0], (float)a[1]));
            case "naca5_camber": return Flat(Aero.Naca5Camber((float)a[0], (float)a[1], (float)a[2]));
            case "naca5_surface": return Flat(Aero.Naca5Surface((float)a[0], (float)a[1], (float)a[2], (float)a[3], te));
            case "naca4_nodes": { var o = new float[2 * (n + 1)]; Aero.Naca4Nodes((float)a[0], (float)a[1], (float)a[2], te, o); return Flat(o); }
            case "hess_smith": { int nodes = (a.Length - 1) / 2; var cp = new float[Math.Max(0, nodes - 1)]; var head = Aero.HessSmith(Conv(a[1..], new float[0]), (float)a[0], new float[nodes * (nodes + 1)], cp); return [.. Flat(head), .. Flat(cp)]; }
            case "naca5_reflex_constants": return Flat(Aero.Naca5ReflexConstantsF32((int)a[0]));
            case "naca5_reflex_camber": return Flat(Aero.Naca5ReflexCamber((int)a[0], (float)a[1], (float)a[2]));
            case "naca5_reflex_surface": return Flat(Aero.Naca5ReflexSurface((int)a[0], (float)a[1], (float)a[2], (float)a[3], te));
            case "naca6_mean_line": return Flat(Aero.Naca6MeanLine((float)a[0], (float)a[1], (float)a[2]));
            case "naca6_mean_line_g_h": return Flat(Aero.Naca6MeanLineGH((float)a[0]));
            case "naca6_thickness": return Flat(Aero.Naca6Thickness((int)a[0], (float)a[1], (float)a[2]));
            case "naca6_thickness_max": return Flat(Aero.Naca6ThicknessMaxF32((int)a[0]));
            case "naca6_leading_edge_radius": return Flat(Aero.Naca6LeadingEdgeRadius((int)a[0], (float)a[1]));
            case "naca6_surface": return Flat(Aero.Naca6Surface((int)a[0], (float)a[1], (float)a[2], (float)a[3], (float)a[4]));
            case "thin_naca4": return Flat(Aero.ThinNaca4((float)a[0], (float)a[1], (float)a[2]));
            case "thin_naca4_fourier": return Flat(Aero.ThinNaca4Fourier((float)a[0], (float)a[1], (uint)n));
            case "vlm": return Flat(Aero.Vlm((float)a[0], (float)a[1], (float)a[2], (float)a[3], n, new float[n * (n + 1)]));
            case "thwaites_lambda": return Flat(Aero.ThwaitesLambda((float)a[0], (float)a[1], (float)a[2]));
            case "thwaites_l_cb": return Flat(Aero.ThwaitesLCb((float)a[0]));
            case "thwaites_h_cb": return Flat(Aero.ThwaitesHCb((float)a[0]));
            case "kp_delta_star_ratio": return Flat(Aero.KpDeltaStarRatio((float)a[0]));
            case "kp_theta_ratio": return Flat(Aero.KpThetaRatio((float)a[0]));
            case "kp_wall_shear_parameter": return Flat(Aero.KpWallShearParameter((float)a[0]));
            case "head_h1_cb": return Flat(Aero.HeadH1Cb((float)a[0]));
            case "head_entrainment_f_cb": return Flat(Aero.HeadEntrainmentFCb((float)a[0]));
            case "ludwieg_tillmann_cf": return Flat(Aero.LudwiegTillmannCf((float)a[0], (float)a[1]));
            case "standard_atmosphere": return Flat(Aero.StandardAtmosphere((float)a[0]));
            case "geopotential_altitude": return Flat(Aero.GeopotentialAltitude((float)a[0], (float)a[1]));
            case "geometric_altitude": return Flat(Aero.GeometricAltitude((float)a[0], (float)a[1]));
            case "pressure_altitude": return Flat(Aero.PressureAltitude((float)a[0]));
            case "density_altitude": return Flat(Aero.DensityAltitude((float)a[0]));
            case "prandtl_glauert": return Flat(Aero.PrandtlGlauert((float)a[0], (float)a[1]));
            case "impact_pressure_gamma": return Flat(Aero.ImpactPressureGamma((float)a[0], (float)a[1], (float)a[2]));
            case "impact_pressure": return Flat(Aero.ImpactPressure((float)a[0], (float)a[1]));
            case "mach_from_impact_pressure_gamma": return Flat(Aero.MachFromImpactPressureGamma((float)a[0], (float)a[1], (float)a[2]));
            case "mach_from_impact_pressure": return Flat(Aero.MachFromImpactPressure((float)a[0], (float)a[1]));
            case "cas_from_mach": return Flat(Aero.CasFromMach((float)a[0], (float)a[1]));
            case "mach_from_cas": return Flat(Aero.MachFromCas((float)a[0], (float)a[1]));
            case "tas_from_mach": return Flat(Aero.TasFromMach((float)a[0], (float)a[1]));
            case "mach_from_tas": return Flat(Aero.MachFromTas((float)a[0], (float)a[1]));
            case "cas_from_tas": return Flat(Aero.CasFromTas((float)a[0], (float)a[1], (float)a[2]));
            case "tas_from_cas": return Flat(Aero.TasFromCas((float)a[0], (float)a[1], (float)a[2]));
            case "eas_from_mach": return Flat(Aero.EasFromMach((float)a[0], (float)a[1]));
            case "eas_from_tas": return Flat(Aero.EasFromTas((float)a[0], (float)a[1]));
            case "tas_from_eas": return Flat(Aero.TasFromEas((float)a[0], (float)a[1]));
            case "eas_from_cas": return Flat(Aero.EasFromCas((float)a[0], (float)a[1]));
            case "dynamic_pressure_gamma": return Flat(Aero.DynamicPressureGamma((float)a[0], (float)a[1], (float)a[2]));
            case "dynamic_pressure": return Flat(Aero.DynamicPressure((float)a[0], (float)a[1]));
            case "dynamic_pressure_from_tas": return Flat(Aero.DynamicPressureFromTas((float)a[0], (float)a[1]));
            case "compressibility_ratio": return Flat(Aero.CompressibilityRatio((float)a[0]));
            case "total_temperature": return Flat(Aero.TotalTemperature((float)a[0], (float)a[1], (float)a[2]));
            case "static_temperature": return Flat(Aero.StaticTemperature((float)a[0], (float)a[1], (float)a[2]));
            case "knots_to_ms": return Flat(Aero.KnotsToMs((float)a[0]));
            case "feet_to_m": return Flat(Aero.FeetToM((float)a[0]));
            case "impact_pressure_at_altitude": return Flat(Aero.ImpactPressureAtAltitude((float)a[0], (float)a[1]));
            case "cas_from_mach_at_altitude": return Flat(Aero.CasFromMachAtAltitude((float)a[0], (float)a[1]));
            case "mach_from_cas_at_altitude": return Flat(Aero.MachFromCasAtAltitude((float)a[0], (float)a[1]));
            case "tas_from_mach_at_altitude": return Flat(Aero.TasFromMachAtAltitude((float)a[0], (float)a[1]));
            case "tas_from_cas_at_altitude": return Flat(Aero.TasFromCasAtAltitude((float)a[0], (float)a[1]));
            case "cas_from_tas_at_altitude": return Flat(Aero.CasFromTasAtAltitude((float)a[0], (float)a[1]));
            case "eas_from_cas_at_altitude": return Flat(Aero.EasFromCasAtAltitude((float)a[0], (float)a[1]));
            case "dynamic_pressure_at_altitude": return Flat(Aero.DynamicPressureAtAltitude((float)a[0], (float)a[1]));
            case "sutherland_viscosity": return Flat(Aero.SutherlandViscosity((float)a[0], (float)a[1], (float)a[2], (float)a[3]));
            case "kinematic_viscosity": return Flat(Aero.KinematicViscosity((float)a[0], (float)a[1]));
            case "reynolds_number": return Flat(Aero.ReynoldsNumber((float)a[0], (float)a[1], (float)a[2], (float)a[3]));
            case "reynolds_per_length": return Flat(Aero.ReynoldsPerLength((float)a[0], (float)a[1], (float)a[2], (float)a[3]));
            default: throw new ArgumentException("unknown function " + name);
        }
    }
}
