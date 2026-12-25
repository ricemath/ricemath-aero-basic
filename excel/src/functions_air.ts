import { call, engine } from "./engine.ts";
import { invalid } from "./functions.ts";

// A speed unit as the exact ratio (numerator, denominator) of one unit in m/s:
// 1 kt = 1852/3600 m/s, 1 mph = 0.44704 m/s, 1 km/h = 1/3.6 m/s.
const SPEED_UNITS: Readonly<Record<string, readonly [number, number]>> = {
  kt: [1852, 3600],
  "m/s": [1, 1],
  "km/h": [1, 3.6],
  mph: [0.44704, 1],
};

/** The ratio of the unit text (no text means m/s); a wrong text is an invalid input. */
function ratio(unit: string | undefined): readonly [number, number] {
  if (unit === undefined || unit === "") return [1, 1];
  const found = SPEED_UNITS[unit.trim().toLowerCase()];
  if (found === undefined) invalid("unit", 'must be "kt", "m/s", "km/h" or "mph"');
  return found;
}
/** A speed of the unit text in m/s. */
function toMs(value: number, unit: string | undefined): number {
  const [n, d] = ratio(unit);
  return (value * n) / d;
}
/** A speed in m/s in the unit text. */
function fromMs(value: number, unit: string | undefined): number {
  const [n, d] = ratio(unit);
  return (value * d) / n;
}

/**
 * Returns the impact pressure qc, the pressure that a Pitot tube reads above the static pressure.
 * @customfunction IMPACT_PRESSURE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @returns Result in Pa.
 */
export function impact_pressure(mach: number, static_pressure: number): number {
  return call(() => engine().f64.impactPressure(mach, static_pressure));
}

/**
 * Returns the impact pressure for a gas with the ratio of specific heats gamma.
 * @customfunction IMPACT_PRESSURE_GAMMA
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param gamma Ratio of specific heats, no unit, finite, above 1.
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
 * Returns the Mach number from the impact pressure qc and the static pressure.
 * @customfunction MACH_FROM_IMPACT_PRESSURE
 * @param qc Impact pressure, Pa, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @returns Dimensionless result.
 */
export function mach_from_impact_pressure(qc: number, static_pressure: number): number {
  return call(() => engine().f64.machFromImpactPressure(qc, static_pressure));
}

/**
 * Returns the Mach number from qc and the static pressure for a gas with gamma.
 * @customfunction MACH_FROM_IMPACT_PRESSURE_GAMMA
 * @param qc Impact pressure, Pa, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param gamma Ratio of specific heats, no unit, finite, above 1.
 * @returns Dimensionless result.
 */
export function mach_from_impact_pressure_gamma(
  qc: number,
  static_pressure: number,
  gamma: number,
): number {
  return call(() => engine().f64.machFromImpactPressureGamma(qc, static_pressure, gamma));
}

/**
 * Returns the calibrated airspeed (CAS) from the Mach number and the static pressure, with an optional speed unit text.
 * @customfunction CAS_FROM_MACH
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function cas_from_mach(mach: number, static_pressure: number, unit?: string): number {
  return call(() => fromMs(engine().f64.casFromMach(mach, static_pressure), unit));
}

/**
 * Returns the Mach number from the calibrated airspeed and the static pressure, with an optional speed unit text.
 * @customfunction MACH_FROM_CAS
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Dimensionless result.
 */
export function mach_from_cas(cas: number, static_pressure: number, unit?: string): number {
  return call(() => engine().f64.machFromCas(toMs(cas, unit), static_pressure));
}

/**
 * Returns the true airspeed (TAS) from the Mach number and the static temperature, with an optional speed unit text.
 * @customfunction TAS_FROM_MACH
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param temperature Static temperature, K, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function tas_from_mach(mach: number, temperature: number, unit?: string): number {
  return call(() => fromMs(engine().f64.tasFromMach(mach, temperature), unit));
}

/**
 * Returns the Mach number from the true airspeed and the static temperature, with an optional speed unit text.
 * @customfunction MACH_FROM_TAS
 * @param tas True airspeed, m/s or the unit text, finite, 0 or more.
 * @param temperature Static temperature, K, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Dimensionless result.
 */
export function mach_from_tas(tas: number, temperature: number, unit?: string): number {
  return call(() => engine().f64.machFromTas(toMs(tas, unit), temperature));
}

/**
 * Returns the calibrated airspeed from the true airspeed, the static pressure and the static temperature, with an optional speed unit text.
 * @customfunction CAS_FROM_TAS
 * @param tas True airspeed, m/s or the unit text, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param temperature Static temperature, K, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function cas_from_tas(
  tas: number,
  static_pressure: number,
  temperature: number,
  unit?: string,
): number {
  return call(() =>
    fromMs(engine().f64.casFromTas(toMs(tas, unit), static_pressure, temperature), unit),
  );
}

/**
 * Returns the true airspeed from the calibrated airspeed, the static pressure and the static temperature, with an optional speed unit text.
 * @customfunction TAS_FROM_CAS
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param temperature Static temperature, K, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function tas_from_cas(
  cas: number,
  static_pressure: number,
  temperature: number,
  unit?: string,
): number {
  return call(() =>
    fromMs(engine().f64.tasFromCas(toMs(cas, unit), static_pressure, temperature), unit),
  );
}

/**
 * Returns the equivalent airspeed (EAS) from the Mach number and the static pressure, with an optional speed unit text.
 * @customfunction EAS_FROM_MACH
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function eas_from_mach(mach: number, static_pressure: number, unit?: string): number {
  return call(() => fromMs(engine().f64.easFromMach(mach, static_pressure), unit));
}

/**
 * Returns the equivalent airspeed from the true airspeed and the air density, with an optional speed unit text.
 * @customfunction EAS_FROM_TAS
 * @param tas True airspeed, m/s or the unit text, finite, 0 or more.
 * @param density Air density, kg/m^3, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function eas_from_tas(tas: number, density: number, unit?: string): number {
  return call(() => fromMs(engine().f64.easFromTas(toMs(tas, unit), density), unit));
}

/**
 * Returns the true airspeed from the equivalent airspeed and the air density, with an optional speed unit text.
 * @customfunction TAS_FROM_EAS
 * @param eas Equivalent airspeed, m/s or the unit text, finite, 0 or more.
 * @param density Air density, kg/m^3, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function tas_from_eas(eas: number, density: number, unit?: string): number {
  return call(() => fromMs(engine().f64.tasFromEas(toMs(eas, unit), density), unit));
}

/**
 * Returns the equivalent airspeed from the calibrated airspeed and the static pressure, with an optional speed unit text.
 * @customfunction EAS_FROM_CAS
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function eas_from_cas(cas: number, static_pressure: number, unit?: string): number {
  return call(() => fromMs(engine().f64.easFromCas(toMs(cas, unit), static_pressure), unit));
}

/**
 * Returns the dynamic pressure from the Mach number and the static pressure.
 * @customfunction DYNAMIC_PRESSURE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @returns Result in Pa.
 */
export function dynamic_pressure(mach: number, static_pressure: number): number {
  return call(() => engine().f64.dynamicPressure(mach, static_pressure));
}

/**
 * Returns the dynamic pressure from the Mach number, the static pressure and gamma.
 * @customfunction DYNAMIC_PRESSURE_GAMMA
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param gamma Ratio of specific heats, no unit, finite, above 1.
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
 * Returns the dynamic pressure from the true airspeed and the air density, with an optional speed unit text.
 * @customfunction DYNAMIC_PRESSURE_FROM_TAS
 * @param tas True airspeed, m/s or the unit text, finite, 0 or more.
 * @param density Air density, kg/m^3, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in Pa.
 */
export function dynamic_pressure_from_tas(tas: number, density: number, unit?: string): number {
  return call(() => engine().f64.dynamicPressureFromTas(toMs(tas, unit), density));
}

/**
 * Returns the ratio of the impact pressure to the dynamic pressure; it is 1 at Mach 0.
 * @customfunction COMPRESSIBILITY_RATIO
 * @param mach Mach number, no unit, finite, 0 or more.
 * @returns Dimensionless result.
 */
export function compressibility_ratio(mach: number): number {
  return call(() => engine().f64.compressibilityRatio(mach));
}

/**
 * Returns the total temperature from the static temperature, the Mach number and the recovery factor.
 * @customfunction TOTAL_TEMPERATURE
 * @param static_temperature Static temperature, K, finite, above 0.
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param recovery_factor Recovery factor, no unit, finite, 0 to 1.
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
 * @param total_temperature Total temperature, K, finite, above 0.
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param recovery_factor Recovery factor, no unit, finite, 0 to 1.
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
 * Changes a speed in knots to metres per second (1852/3600).
 * @customfunction KNOTS_TO_MS
 * @param knots Speed, kt, finite.
 * @returns Result in m/s.
 */
export function knots_to_ms(knots: number): number {
  return call(() => engine().f64.knotsToMs(knots));
}

/**
 * Changes a length in feet to metres (0.3048).
 * @customfunction FEET_TO_M
 * @param feet Length, ft, finite.
 * @returns Result in m.
 */
export function feet_to_m(feet: number): number {
  return call(() => engine().f64.feetToM(feet));
}

/**
 * Returns the impact pressure at a geopotential altitude of the standard atmosphere.
 * @customfunction IMPACT_PRESSURE_AT_ALTITUDE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @returns Result in Pa.
 */
export function impact_pressure_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.impactPressureAtAltitude(mach, altitude));
}

/**
 * Returns the calibrated airspeed from the Mach number at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction CAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function cas_from_mach_at_altitude(mach: number, altitude: number, unit?: string): number {
  return call(() => fromMs(engine().f64.casFromMachAtAltitude(mach, altitude), unit));
}

/**
 * Returns the Mach number from the calibrated airspeed at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction MACH_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Dimensionless result.
 */
export function mach_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => engine().f64.machFromCasAtAltitude(toMs(cas, unit), altitude));
}

/**
 * Returns the true airspeed from the Mach number at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction TAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function tas_from_mach_at_altitude(mach: number, altitude: number, unit?: string): number {
  return call(() => fromMs(engine().f64.tasFromMachAtAltitude(mach, altitude), unit));
}

/**
 * Returns the true airspeed from the calibrated airspeed at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction TAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function tas_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => fromMs(engine().f64.tasFromCasAtAltitude(toMs(cas, unit), altitude), unit));
}

/**
 * Returns the calibrated airspeed from the true airspeed at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction CAS_FROM_TAS_AT_ALTITUDE
 * @param tas True airspeed, m/s or the unit text, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function cas_from_tas_at_altitude(tas: number, altitude: number, unit?: string): number {
  return call(() => fromMs(engine().f64.casFromTasAtAltitude(toMs(tas, unit), altitude), unit));
}

/**
 * Returns the equivalent airspeed from the calibrated airspeed at an altitude of the standard atmosphere, with an optional speed unit text.
 * @customfunction EAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed, m/s or the unit text, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Result in m/s or the unit text.
 */
export function eas_from_cas_at_altitude(cas: number, altitude: number, unit?: string): number {
  return call(() => fromMs(engine().f64.easFromCasAtAltitude(toMs(cas, unit), altitude), unit));
}

/**
 * Returns the dynamic pressure from the Mach number at an altitude of the standard atmosphere.
 * @customfunction DYNAMIC_PRESSURE_AT_ALTITUDE
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param altitude Geopotential altitude, m, finite, inside the standard atmosphere.
 * @returns Result in Pa.
 */
export function dynamic_pressure_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.dynamicPressureAtAltitude(mach, altitude));
}

/**
 * Returns the dynamic viscosity of a gas with the law of Sutherland.
 * @customfunction SUTHERLAND_VISCOSITY
 * @param t Temperature, K, finite, above 0.
 * @param mu_ref Reference viscosity, Pa s, finite, above 0.
 * @param t_ref Reference temperature, K, finite, above 0.
 * @param s Sutherland constant, K, finite, above 0.
 * @returns Result in Pa s.
 */
export function sutherland_viscosity(t: number, mu_ref: number, t_ref: number, s: number): number {
  return call(() => engine().f64.sutherlandViscosity(t, mu_ref, t_ref, s));
}

/**
 * Returns the kinematic viscosity: the dynamic viscosity divided by the density.
 * @customfunction KINEMATIC_VISCOSITY
 * @param mu Dynamic viscosity, Pa s, finite, above 0.
 * @param density Air density, kg/m^3, finite, above 0.
 * @returns Result in m^2/s.
 */
export function kinematic_viscosity(mu: number, density: number): number {
  return call(() => engine().f64.kinematicViscosity(mu, density));
}

/**
 * Returns the Reynolds number from the density, the speed, a length and the dynamic viscosity, with an optional speed unit text.
 * @customfunction REYNOLDS_NUMBER
 * @param density Air density, kg/m^3, finite, above 0.
 * @param speed Speed, m/s or the unit text, finite, 0 or more.
 * @param length Length, m, finite, above 0.
 * @param mu Dynamic viscosity, Pa s, finite, above 0.
 * @param unit Optional unit text for every speed of this function: "kt", "m/s" (default), "km/h" or "mph".
 * @returns Dimensionless result.
 */
export function reynolds_number(
  density: number,
  speed: number,
  length: number,
  mu: number,
  unit?: string,
): number {
  return call(() => engine().f64.reynoldsNumber(density, toMs(speed, unit), length, mu));
}

/**
 * Returns the Reynolds number for one metre of length from the Mach number, the static pressure, the static temperature and the dynamic viscosity.
 * @customfunction REYNOLDS_PER_LENGTH
 * @param mach Mach number, no unit, finite, 0 or more.
 * @param static_pressure Static pressure, Pa, finite, above 0.
 * @param temperature Static temperature, K, finite, above 0.
 * @param mu Dynamic viscosity, Pa s, finite, above 0.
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
