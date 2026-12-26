import { call, engine } from "./engine.ts";
import { invalid } from "./functions.ts";

/** Metres per second for one unit text: 1 kt = 1852/3600, 1 mph = 0.44704, 1 km/h = 1/3.6 (exact). */
const SPEED_UNITS = new Map<string, number>([
  ["kt", 1852 / 3600],
  ["m/s", 1],
  ["km/h", 1 / 3.6],
  ["mph", 0.44704],
]);
function factor(unit: string | undefined): number {
  if (unit === undefined || unit === "") return 1;
  const value = SPEED_UNITS.get(unit.trim().toLowerCase());
  return value ?? invalid("unit", "must be kt, m/s, km/h or mph");
}
/** A speed given in the unit text, in m/s. */
function inp(value: number, unit: string | undefined): number {
  return value * factor(unit);
}
/** A speed in m/s, in the unit text. */
function out(value: number, unit: string | undefined): number {
  return value / factor(unit);
}

/**
 * Returns the impact pressure for a gas with your own ratio of specific heats.
 * @customfunction IMPACT_PRESSURE_GAMMA
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param gamma Ratio of specific heats (no unit), above 1.
 * @returns Result in Pa.
 */
export function impact_pressure_gamma(
  mach: number,
  static_pressure: number,
  gamma: number,
): number {
  return call(() => engine().f64.impactPressureGamma(mach, static_pressure, gamma));
}

/**
 * Returns the impact pressure (total minus static pressure) of air at a Mach number.
 * @customfunction IMPACT_PRESSURE
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @returns Result in Pa.
 */
export function impact_pressure(mach: number, static_pressure: number): number {
  return call(() => engine().f64.impactPressure(mach, static_pressure));
}

/**
 * Returns the Mach number from the impact pressure for a gas with your own gamma.
 * @customfunction MACH_FROM_IMPACT_PRESSURE_GAMMA
 * @param qc Impact pressure in Pa, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param gamma Ratio of specific heats (no unit), above 1.
 * @returns Result with no unit.
 */
export function mach_from_impact_pressure_gamma(
  qc: number,
  static_pressure: number,
  gamma: number,
): number {
  return call(() => engine().f64.machFromImpactPressureGamma(qc, static_pressure, gamma));
}

/**
 * Returns the Mach number from the impact pressure and the static pressure.
 * @customfunction MACH_FROM_IMPACT_PRESSURE
 * @param qc Impact pressure in Pa, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @returns Result with no unit.
 */
export function mach_from_impact_pressure(qc: number, static_pressure: number): number {
  return call(() => engine().f64.machFromImpactPressure(qc, static_pressure));
}

/**
 * Returns the calibrated airspeed from the Mach number and the static pressure.
 * @customfunction CAS_FROM_MACH
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function cas_from_mach(mach: number, static_pressure: number, unit?: string): number {
  return call(() => out(engine().f64.casFromMach(mach, static_pressure), unit));
}

/**
 * Returns the Mach number from the calibrated airspeed and the static pressure.
 * @customfunction MACH_FROM_CAS
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result with no unit.
 */
export function mach_from_cas(cas: number, static_pressure: number, unit?: string): number {
  return call(() => engine().f64.machFromCas(inp(cas, unit), static_pressure));
}

/**
 * Returns the true airspeed from the Mach number and the static temperature.
 * @customfunction TAS_FROM_MACH
 * @param mach Mach number (no unit), at least 0.
 * @param temperature Static temperature in K, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function tas_from_mach(mach: number, temperature: number, unit?: string): number {
  return call(() => out(engine().f64.tasFromMach(mach, temperature), unit));
}

/**
 * Returns the Mach number from the true airspeed and the static temperature.
 * @customfunction MACH_FROM_TAS
 * @param tas True airspeed in m/s, at least 0.
 * @param temperature Static temperature in K, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result with no unit.
 */
export function mach_from_tas(tas: number, temperature: number, unit?: string): number {
  return call(() => engine().f64.machFromTas(inp(tas, unit), temperature));
}

/**
 * Returns the calibrated airspeed from the true airspeed, static pressure and static temperature.
 * @customfunction CAS_FROM_TAS
 * @param tas True airspeed in m/s, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param temperature Static temperature in K, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function cas_from_tas(
  tas: number,
  static_pressure: number,
  temperature: number,
  unit?: string,
): number {
  return call(() =>
    out(engine().f64.casFromTas(inp(tas, unit), static_pressure, temperature), unit),
  );
}

/**
 * Returns the true airspeed from the calibrated airspeed, static pressure and static temperature.
 * @customfunction TAS_FROM_CAS
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param temperature Static temperature in K, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function tas_from_cas(
  cas: number,
  static_pressure: number,
  temperature: number,
  unit?: string,
): number {
  return call(() =>
    out(engine().f64.tasFromCas(inp(cas, unit), static_pressure, temperature), unit),
  );
}

/**
 * Returns the equivalent airspeed from the Mach number and the static pressure.
 * @customfunction EAS_FROM_MACH
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function eas_from_mach(mach: number, static_pressure: number, unit?: string): number {
  return call(() => out(engine().f64.easFromMach(mach, static_pressure), unit));
}

/**
 * Returns the equivalent airspeed from the true airspeed and the air density.
 * @customfunction EAS_FROM_TAS
 * @param tas True airspeed in m/s, at least 0.
 * @param density Air density in kg/m^3, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function eas_from_tas(tas: number, density: number, unit?: string): number {
  return call(() => out(engine().f64.easFromTas(inp(tas, unit), density), unit));
}

/**
 * Returns the true airspeed from the equivalent airspeed and the air density.
 * @customfunction TAS_FROM_EAS
 * @param eas Equivalent airspeed in m/s, at least 0.
 * @param density Air density in kg/m^3, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function tas_from_eas(eas: number, density: number, unit?: string): number {
  return call(() => out(engine().f64.tasFromEas(inp(eas, unit), density), unit));
}

/**
 * Returns the equivalent airspeed from the calibrated airspeed and the static pressure.
 * @customfunction EAS_FROM_CAS
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function eas_from_cas(cas: number, static_pressure: number, unit?: string): number {
  return call(() => out(engine().f64.easFromCas(inp(cas, unit), static_pressure), unit));
}

/**
 * Returns the dynamic pressure for a gas with your own gamma.
 * @customfunction DYNAMIC_PRESSURE_GAMMA
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param gamma Ratio of specific heats (no unit), above 1.
 * @returns Result in Pa.
 */
export function dynamic_pressure_gamma(
  mach: number,
  static_pressure: number,
  gamma: number,
): number {
  return call(() => engine().f64.dynamicPressureGamma(mach, static_pressure, gamma));
}

/**
 * Returns the dynamic pressure, (gamma/2) P M^2, from the Mach number and the static pressure.
 * @customfunction DYNAMIC_PRESSURE
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @returns Result in Pa.
 */
export function dynamic_pressure(mach: number, static_pressure: number): number {
  return call(() => engine().f64.dynamicPressure(mach, static_pressure));
}

/**
 * Returns the dynamic pressure, rho V^2 / 2, from the density and the true airspeed.
 * @customfunction DYNAMIC_PRESSURE_FROM_TAS
 * @param tas True airspeed in m/s, at least 0.
 * @param density Air density in kg/m^3, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in Pa.
 */
export function dynamic_pressure_from_tas(tas: number, density: number, unit?: string): number {
  return call(() => engine().f64.dynamicPressureFromTas(inp(tas, unit), density));
}

/**
 * Returns the ratio of the impact pressure to the dynamic pressure at a Mach number.
 * @customfunction COMPRESSIBILITY_RATIO
 * @param mach Mach number (no unit), at least 0.
 * @returns Result with no unit.
 */
export function compressibility_ratio(mach: number): number {
  return call(() => engine().f64.compressibilityRatio(mach));
}

/**
 * Returns the total temperature from the static temperature, the Mach number and the recovery factor.
 * @customfunction TOTAL_TEMPERATURE
 * @param static_temperature Static temperature in K, above 0.
 * @param mach Mach number (no unit), at least 0.
 * @param recovery_factor Recovery factor (no unit), 0 to 1.
 * @returns Result in K.
 */
export function total_temperature(
  static_temperature: number,
  mach: number,
  recovery_factor: number,
): number {
  return call(() => engine().f64.totalTemperature(static_temperature, mach, recovery_factor));
}

/**
 * Returns the static temperature from the total temperature, the Mach number and the recovery factor.
 * @customfunction STATIC_TEMPERATURE
 * @param total_temperature Total temperature in K, above 0.
 * @param mach Mach number (no unit), at least 0.
 * @param recovery_factor Recovery factor (no unit), 0 to 1.
 * @returns Result in K.
 */
export function static_temperature(
  total_temperature: number,
  mach: number,
  recovery_factor: number,
): number {
  return call(() => engine().f64.staticTemperature(total_temperature, mach, recovery_factor));
}

/**
 * Turns a speed in knots into metres per second (1852/3600).
 * @customfunction KNOTS_TO_MS
 * @param knots Speed in kt, at least 0.
 * @returns Result in m/s.
 */
export function knots_to_ms(knots: number): number {
  return call(() => engine().f64.knotsToMs(knots));
}

/**
 * Turns a length in feet into metres (0.3048).
 * @customfunction FEET_TO_M
 * @param feet Length in ft, finite.
 * @returns Result in m.
 */
export function feet_to_m(feet: number): number {
  return call(() => engine().f64.feetToM(feet));
}

/**
 * Returns the impact pressure at a Mach number and a geopotential altitude of the standard air.
 * @customfunction IMPACT_PRESSURE_AT_ALTITUDE
 * @param mach Mach number (no unit), at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @returns Result in Pa.
 */
export function impact_pressure_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.impactPressureAtAltitude(mach, altitude));
}

/**
 * Returns the calibrated airspeed at a Mach number and an altitude of the standard air.
 * @customfunction CAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number (no unit), at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function cas_from_mach_at_altitude(mach: number, altitude: number, unit?: string): number {
  return call(() => out(engine().f64.casFromMachAtAltitude(mach, altitude), unit));
}

/**
 * Returns the Mach number from the calibrated airspeed at an altitude of the standard air.
 * @customfunction MACH_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result with no unit.
 */
export function mach_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => engine().f64.machFromCasAtAltitude(inp(cas, unit), altitude));
}

/**
 * Returns the true airspeed at a Mach number and an altitude of the standard air.
 * @customfunction TAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number (no unit), at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function tas_from_mach_at_altitude(mach: number, altitude: number, unit?: string): number {
  return call(() => out(engine().f64.tasFromMachAtAltitude(mach, altitude), unit));
}

/**
 * Returns the true airspeed from the calibrated airspeed at an altitude of the standard air.
 * @customfunction TAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function tas_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => out(engine().f64.tasFromCasAtAltitude(inp(cas, unit), altitude), unit));
}

/**
 * Returns the calibrated airspeed from the true airspeed at an altitude of the standard air.
 * @customfunction CAS_FROM_TAS_AT_ALTITUDE
 * @param tas True airspeed in m/s, at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function cas_from_tas_at_altitude(tas: number, altitude: number, unit?: string): number {
  return call(() => out(engine().f64.casFromTasAtAltitude(inp(tas, unit), altitude), unit));
}

/**
 * Returns the equivalent airspeed from the calibrated airspeed at an altitude of the standard air.
 * @customfunction EAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result in the speed unit.
 */
export function eas_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => out(engine().f64.easFromCasAtAltitude(inp(cas, unit), altitude), unit));
}

/**
 * Returns the dynamic pressure at a Mach number and an altitude of the standard air.
 * @customfunction DYNAMIC_PRESSURE_AT_ALTITUDE
 * @param mach Mach number (no unit), at least 0.
 * @param altitude Geopotential altitude in m, inside the standard air.
 * @returns Result in Pa.
 */
export function dynamic_pressure_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.dynamicPressureAtAltitude(mach, altitude));
}

/**
 * Returns the dynamic viscosity of a gas at a temperature with the law of Sutherland.
 * @customfunction SUTHERLAND_VISCOSITY
 * @param t Temperature in K, above 0.
 * @param mu_ref Reference viscosity in Pa s, above 0.
 * @param t_ref Reference temperature in K, above 0.
 * @param s Sutherland temperature in K, above 0.
 * @returns Result in Pa s.
 */
export function sutherland_viscosity(t: number, mu_ref: number, t_ref: number, s: number): number {
  return call(() => engine().f64.sutherlandViscosity(t, mu_ref, t_ref, s));
}

/**
 * Returns the kinematic viscosity, the dynamic viscosity divided by the density.
 * @customfunction KINEMATIC_VISCOSITY
 * @param mu Dynamic viscosity in Pa s, above 0.
 * @param density Air density in kg/m^3, above 0.
 * @returns Result in m^2/s.
 */
export function kinematic_viscosity(mu: number, density: number): number {
  return call(() => engine().f64.kinematicViscosity(mu, density));
}

/**
 * Returns the Reynolds number from the density, speed, length and dynamic viscosity.
 * @customfunction REYNOLDS_NUMBER
 * @param density Air density in kg/m^3, above 0.
 * @param speed Airspeed in m/s, at least 0.
 * @param length Length in m, above 0.
 * @param mu Dynamic viscosity in Pa s, above 0.
 * @param unit Optional speed unit text kt, m/s, km/h or mph; empty means m/s.
 * @returns Result with no unit.
 */
export function reynolds_number(
  density: number,
  speed: number,
  length: number,
  mu: number,
  unit?: string,
): number {
  return call(() => engine().f64.reynoldsNumber(density, inp(speed, unit), length, mu));
}

/**
 * Returns the Reynolds number per metre at a Mach number, static pressure, temperature and dynamic viscosity.
 * @customfunction REYNOLDS_PER_LENGTH
 * @param mach Mach number (no unit), at least 0.
 * @param static_pressure Static pressure in Pa, above 0.
 * @param temperature Static temperature in K, above 0.
 * @param mu Dynamic viscosity in Pa s, above 0.
 * @returns Result in 1/m.
 */
export function reynolds_per_length(
  mach: number,
  static_pressure: number,
  temperature: number,
  mu: number,
): number {
  return call(() => engine().f64.reynoldsPerLength(mach, static_pressure, temperature, mu));
}
