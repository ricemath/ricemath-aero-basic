import { load } from "../../wasm/js/aero-basic.js";
import { setEngine, setErrorFactory } from "./engine.ts";
import type { ExcelErrorCode } from "./engine.ts";
import * as fns from "./functions.ts";
import * as air from "./functions_air.ts";
import * as ufns from "./functions_u.ts";

// The few Office.js declarations this page needs (no typings package).
declare const Office: { onReady: (callback?: () => void) => Promise<unknown> };
declare const CustomFunctions: {
  associate: (id: string, fn: (...args: never[]) => unknown) => void;
  Error: new (code: string, message?: string) => Error;
};
declare const ErrorCode: Readonly<{
  invalidNumber: string;
  notAvailable: string;
  invalidValue: string;
}>;

/** Every custom function id of functions.json, mapped to its implementation. */
export const FUNCTION_MAP: Readonly<Record<string, (...args: never[]) => unknown>> = {
  LIFTING_LINE_GENERAL: fns.lifting_line_general,
  VLM_GENERAL: fns.vlm_general,
  NACA5_REFLEX_CONSTANTS: fns.naca5_reflex_constants,
  NACA5_REFLEX_CAMBER: fns.naca5_reflex_camber,
  NACA5_REFLEX_SURFACE: fns.naca5_reflex_surface,
  NACA6_MEAN_LINE: fns.naca6_mean_line,
  NACA6_MEAN_LINE_G_H: fns.naca6_mean_line_g_h,
  NACA6_THICKNESS: fns.naca6_thickness,
  NACA6_THICKNESS_MAX: fns.naca6_thickness_max,
  NACA6_LEADING_EDGE_RADIUS: fns.naca6_leading_edge_radius,
  NACA6_SURFACE: fns.naca6_surface,
  SOLVE_DENSE: fns.solve_dense,
  NACA4_THICKNESS: fns.naca4_thickness,
  NACA4_CAMBER: fns.naca4_camber,
  NACA4_SURFACE: fns.naca4_surface,
  NACA4_THICKNESS_MAX: fns.naca4_thickness_max,
  JOUKOWSKI_POINT: fns.joukowski_point,
  JOUKOWSKI_LIFT: fns.joukowski_lift,
  JOUKOWSKI_CP: fns.joukowski_cp,
  LIFTING_LINE: fns.lifting_line,
  ELLIPTIC_WING: fns.elliptic_wing,
  NACA5_CONSTANTS: fns.naca5_constants,
  NACA5_CAMBER: fns.naca5_camber,
  NACA5_SURFACE: fns.naca5_surface,
  NACA4_NODES: fns.naca4_nodes,
  HESS_SMITH: fns.hess_smith,
  THIN_NACA4: fns.thin_naca4,
  THIN_NACA4_FOURIER: fns.thin_naca4_fourier,
  VLM: fns.vlm,
  THWAITES_THETA: fns.thwaites_theta,
  THWAITES_LAMBDA: fns.thwaites_lambda,
  THWAITES_L_CB: fns.thwaites_l_cb,
  THWAITES_H_CB: fns.thwaites_h_cb,
  KP_DELTA_STAR_RATIO: fns.kp_delta_star_ratio,
  KP_THETA_RATIO: fns.kp_theta_ratio,
  KP_WALL_SHEAR_PARAMETER: fns.kp_wall_shear_parameter,
  HEAD_H1_CB: fns.head_h1_cb,
  HEAD_ENTRAINMENT_F_CB: fns.head_entrainment_f_cb,
  LUDWIEG_TILLMANN_CF: fns.ludwieg_tillmann_cf,
  STANDARD_ATMOSPHERE: fns.standard_atmosphere,
  GEOPOTENTIAL_ALTITUDE: fns.geopotential_altitude,
  GEOMETRIC_ALTITUDE: fns.geometric_altitude,
  PRESSURE_ALTITUDE: fns.pressure_altitude,
  DENSITY_ALTITUDE: fns.density_altitude,
  PRANDTL_GLAUERT: fns.prandtl_glauert,
  IMPACT_PRESSURE_GAMMA: air.impact_pressure_gamma,
  IMPACT_PRESSURE: air.impact_pressure,
  MACH_FROM_IMPACT_PRESSURE_GAMMA: air.mach_from_impact_pressure_gamma,
  MACH_FROM_IMPACT_PRESSURE: air.mach_from_impact_pressure,
  CAS_FROM_MACH: air.cas_from_mach,
  MACH_FROM_CAS: air.mach_from_cas,
  TAS_FROM_MACH: air.tas_from_mach,
  MACH_FROM_TAS: air.mach_from_tas,
  CAS_FROM_TAS: air.cas_from_tas,
  TAS_FROM_CAS: air.tas_from_cas,
  EAS_FROM_MACH: air.eas_from_mach,
  EAS_FROM_TAS: air.eas_from_tas,
  TAS_FROM_EAS: air.tas_from_eas,
  EAS_FROM_CAS: air.eas_from_cas,
  DYNAMIC_PRESSURE_GAMMA: air.dynamic_pressure_gamma,
  DYNAMIC_PRESSURE: air.dynamic_pressure,
  DYNAMIC_PRESSURE_FROM_TAS: air.dynamic_pressure_from_tas,
  COMPRESSIBILITY_RATIO: air.compressibility_ratio,
  TOTAL_TEMPERATURE: air.total_temperature,
  STATIC_TEMPERATURE: air.static_temperature,
  KNOTS_TO_MS: air.knots_to_ms,
  FEET_TO_M: air.feet_to_m,
  IMPACT_PRESSURE_AT_ALTITUDE: air.impact_pressure_at_altitude,
  CAS_FROM_MACH_AT_ALTITUDE: air.cas_from_mach_at_altitude,
  MACH_FROM_CAS_AT_ALTITUDE: air.mach_from_cas_at_altitude,
  TAS_FROM_MACH_AT_ALTITUDE: air.tas_from_mach_at_altitude,
  TAS_FROM_CAS_AT_ALTITUDE: air.tas_from_cas_at_altitude,
  CAS_FROM_TAS_AT_ALTITUDE: air.cas_from_tas_at_altitude,
  EAS_FROM_CAS_AT_ALTITUDE: air.eas_from_cas_at_altitude,
  DYNAMIC_PRESSURE_AT_ALTITUDE: air.dynamic_pressure_at_altitude,
  SUTHERLAND_VISCOSITY: air.sutherland_viscosity,
  KINEMATIC_VISCOSITY: air.kinematic_viscosity,
  REYNOLDS_NUMBER: air.reynolds_number,
  REYNOLDS_PER_LENGTH: air.reynolds_per_length,
  NACA4_THICKNESS_U: ufns.naca4_thickness_u,
  NACA4_CAMBER_U: ufns.naca4_camber_u,
  NACA4_SURFACE_U: ufns.naca4_surface_u,
  NACA4_THICKNESS_MAX_U: ufns.naca4_thickness_max_u,
  JOUKOWSKI_POINT_U: ufns.joukowski_point_u,
  JOUKOWSKI_LIFT_U: ufns.joukowski_lift_u,
  JOUKOWSKI_CP_U: ufns.joukowski_cp_u,
  ELLIPTIC_WING_U: ufns.elliptic_wing_u,
  NACA5_CONSTANTS_U: ufns.naca5_constants_u,
  NACA5_CAMBER_U: ufns.naca5_camber_u,
  NACA5_SURFACE_U: ufns.naca5_surface_u,
  THIN_NACA4_U: ufns.thin_naca4_u,
  THIN_NACA4_FOURIER_U: ufns.thin_naca4_fourier_u,
  THWAITES_LAMBDA_U: ufns.thwaites_lambda_u,
  THWAITES_L_CB_U: ufns.thwaites_l_cb_u,
  THWAITES_H_CB_U: ufns.thwaites_h_cb_u,
  KP_DELTA_STAR_RATIO_U: ufns.kp_delta_star_ratio_u,
  KP_THETA_RATIO_U: ufns.kp_theta_ratio_u,
  KP_WALL_SHEAR_PARAMETER_U: ufns.kp_wall_shear_parameter_u,
  HEAD_H1_CB_U: ufns.head_h1_cb_u,
  HEAD_ENTRAINMENT_F_CB_U: ufns.head_entrainment_f_cb_u,
  LUDWIEG_TILLMANN_CF_U: ufns.ludwieg_tillmann_cf_u,
  NACA5_REFLEX_CAMBER_U: ufns.naca5_reflex_camber_u,
  NACA5_REFLEX_SURFACE_U: ufns.naca5_reflex_surface_u,
  NACA6_MEAN_LINE_U: ufns.naca6_mean_line_u,
  NACA6_MEAN_LINE_G_H_U: ufns.naca6_mean_line_g_h_u,
  MACH_FROM_IMPACT_PRESSURE_U: ufns.mach_from_impact_pressure_u,
  CAS_FROM_MACH_U: ufns.cas_from_mach_u,
  TAS_FROM_CAS_U: ufns.tas_from_cas_u,
  TOTAL_TEMPERATURE_U: ufns.total_temperature_u,
};

const CODES: Readonly<Record<ExcelErrorCode, string>> = {
  "#NUM!": "invalidNumber",
  "#N/A": "notAvailable",
  "#VALUE!": "invalidValue",
};

async function start(): Promise<void> {
  await Office.onReady();
  const response = await fetch(new URL("ricemath_aero_basic_wasm.wasm", import.meta.url));
  setEngine(await load(await response.arrayBuffer()));
  setErrorFactory((code, message) => {
    const name = CODES[code] as keyof typeof ErrorCode;
    return new CustomFunctions.Error(ErrorCode[name], message);
  });
  for (const [id, fn] of Object.entries(FUNCTION_MAP)) CustomFunctions.associate(id, fn);
}

if (typeof Office !== "undefined") await start();
