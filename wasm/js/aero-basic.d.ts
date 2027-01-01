import type { NumberForms } from './number-forms.js';
export type { NumberForms, Ratio, RatioInput } from './number-forms.js';

// Hand-written declarations of wasm/js/aero-basic.js (see docs/wasm.md).

/** Status codes: the kinds of the C library and the bad-call status of the module. */
export declare const STATUS: Readonly<{
  OK: 0;
  INVALID_INPUT: 1;
  NOT_FINITE: 2;
  NOT_CONVERGED: 3;
  SINGULAR: 4;
  NULL_POINTER: 5;
  PANIC: 6;
  UNKNOWN_ERROR: 7;
  BAD_STD_DEV: 8;
  BAD_CORRELATION: 9;
  UNAVAILABLE: 10;
  BAD_CALL: 100;
}>;

/** An error of the module: a core error with its C code and detail, or a bad call (100). */
export declare class AeroBasicError extends Error {
  constructor(status: number, code: string, input: string, reason: string);
  /** The status of the call: the C code, or 100 for a bad call. */
  readonly status: number;
  /** The name of the status, for example `invalid_input` or `bad_call`. */
  readonly code: string;
  /** The `field` of the detail record: the name of the wrong argument. */
  readonly input: string;
  /** The `reason` of the detail record. */
  readonly reason: string;
}

/** An argument: a number, or a list (of numbers or of lists) that is flattened in order. */
export type Arg = number | ArrayLike<Arg>;
/** `te`: 0 (open trailing edge) or 1 (closed). */
export type TrailingEdge = 0 | 1;

export type Camber = Readonly<{ yc: number; slope: number }>;
export type Surface = Readonly<{ xu: number; yu: number; xl: number; yl: number }>;
export type ThicknessMax = Readonly<{ x: number; value: number }>;
export type Point = Readonly<{ x: number; y: number }>;
export type JoukowskiLift = Readonly<{ cl: number; chord: number; gamma: number }>;
export type LiftingLine = Readonly<{ CL: number; CDi: number; e: number }>;
export type WingLift = Readonly<{ CL: number; CDi: number }>;
export type Naca5Constants = Readonly<{ m: number; k1: number }>;
export type StandardAir = Readonly<{ T: number; P: number; rho: number; a: number }>;
export type ThinAirfoil = Readonly<{ alpha_l0: number; cl: number; cm_le: number; cm_c4: number }>;
export type Panel = Readonly<{ cl_circulation: number; cl_pressure: number; cm_origin: number; cp: readonly number[] }>;
/** A number or a measured record: `{ value, stdDev }`; a plain number is exact. */
export type Measurable = number | Readonly<{ value: number; stdDev?: number }>;
/** One measured output: nominal value, standard deviation and gradient (null when unavailable). */
export type Quantity = Readonly<{ value: number | null; stdDev: number | null; gradient: readonly number[] | null }>;
/** A near_limit warning that names the input. */
export type MeasuredWarning = Readonly<{ kind: 'near_limit'; input: string; output: string }>;
/** Warnings and unavailable outputs (with the reason) of a measured call. */
export type MeasuredNotes = Readonly<{ warnings: readonly MeasuredWarning[]; unavailable: Readonly<Record<string, string>> }>;
/** The result of a measured call with one output. */
export type MeasuredValue = Quantity & MeasuredNotes;
/** The result of a measured call with named outputs. */
export type MeasuredFields<K extends string> = Readonly<Record<K, Quantity>> & MeasuredNotes;
export type Node = readonly [number, number];

/** The functions of one precision (`f64` or `f32`): the members of `load(...).f64`. */
export type FullSpanLift = Readonly<{ CL: number; CDi: number; Cl: number }>;
export type LatticeLift = Readonly<{ CL: number; CDi: number; CM: number }>;

export type ReflexConstants = Readonly<{ m: number; k1: number; k2k1: number }>;
export type Thickness = Readonly<{ y: number; slope: number }>;
export type MeanLineGH = Readonly<{ g: number; h: number }>;
/** The 6-series family: the number 63, 64, 65 or 66. */
export type Naca6Family = 63 | 64 | 65 | 66;
export interface Functions {
  naca5ReflexConstants(designation: number): ReflexConstants;
  naca5ReflexCamber(designation: number, design_cl: number, x: number): Camber;
  naca5ReflexCamber(designation: number, design_cl: Measurable, x: Measurable): MeasuredFields<'yc' | 'slope'>;
  naca5ReflexSurface(designation: number, design_cl: number, t: number, x: number, te: TrailingEdge): Surface;
  naca5ReflexSurface(designation: number, design_cl: Measurable, t: Measurable, x: Measurable, te: TrailingEdge): MeasuredFields<'xu' | 'yu' | 'xl' | 'yl'>;
  naca6MeanLine(a: number, design_cl: number, x: number): Camber;
  naca6MeanLine(a: Measurable, design_cl: Measurable, x: Measurable): MeasuredFields<'yc' | 'slope'>;
  naca6MeanLineGH(a: number): MeanLineGH;
  naca6MeanLineGH(a: Measurable): MeasuredFields<'g' | 'h'>;
  naca6Thickness(family: Naca6Family, t: number, x: number): Thickness;
  naca6ThicknessMax(family: Naca6Family): number;
  naca6LeadingEdgeRadius(family: Naca6Family, t: number): number;
  naca6Surface(family: Naca6Family, t: number, a: number, design_cl: number, x: number): Surface;
  liftingLineGeneral(aspect_ratio: number, taper: number, a0: number, alpha: ArrayLike<number>): FullSpanLift;
  vlmGeneral(aspect_ratio: number, taper: number, sweep: number, alpha: number, strips: number, rows: number, spacing?: number, dihedral?: number, xref?: number, zref?: number, camber_slope?: ArrayLike<number>): LatticeLift;
  call(name: string, args: ArrayLike<Arg>): readonly number[];
  solveDense(a: ArrayLike<number>): readonly number[];
  naca4Thickness(t: number, x: number, te: TrailingEdge): number;
  naca4Thickness(t: Measurable, x: Measurable, te: TrailingEdge): MeasuredValue;
  naca4Camber(m: number, p: number, x: number): Camber;
  naca4Camber(m: Measurable, p: Measurable, x: Measurable): MeasuredFields<'yc' | 'slope'>;
  naca4Surface(m: number, p: number, t: number, x: number, te: TrailingEdge): Surface;
  naca4Surface(m: Measurable, p: Measurable, t: Measurable, x: Measurable, te: TrailingEdge): MeasuredFields<'xu' | 'yu' | 'xl' | 'yl'>;
  naca4ThicknessMax(t: number, te: TrailingEdge): ThicknessMax;
  naca4ThicknessMax(t: Measurable, te: TrailingEdge): MeasuredFields<'x' | 'value'>;
  joukowskiPoint(mux: number, muy: number, theta: number): Point;
  joukowskiPoint(mux: Measurable, muy: Measurable, theta: Measurable): MeasuredFields<'x' | 'y'>;
  joukowskiLift(mux: number, muy: number, alpha: number): JoukowskiLift;
  joukowskiLift(mux: Measurable, muy: Measurable, alpha: Measurable): MeasuredFields<'cl' | 'chord' | 'gamma'>;
  joukowskiCp(mux: number, muy: number, alpha: number, theta: number): number;
  joukowskiCp(mux: Measurable, muy: Measurable, alpha: Measurable, theta: Measurable): MeasuredValue;
  liftingLine(aspect_ratio: number, taper: number, alpha_root: number, washout: number, a0: number, n: number): LiftingLine;
  ellipticWing(aspect_ratio: number, a0: number, alpha: number): WingLift;
  ellipticWing(aspect_ratio: Measurable, a0: Measurable, alpha: Measurable): MeasuredFields<'CL' | 'CDi'>;
  naca5Constants(design_cl: number, p: number): Naca5Constants;
  naca5Constants(design_cl: Measurable, p: Measurable): MeasuredFields<'m' | 'k1'>;
  naca5Camber(design_cl: number, p: number, x: number): Camber;
  naca5Camber(design_cl: Measurable, p: Measurable, x: Measurable): MeasuredFields<'yc' | 'slope'>;
  naca5Surface(design_cl: number, p: number, t: number, x: number, te: TrailingEdge): Surface;
  naca5Surface(design_cl: Measurable, p: Measurable, t: Measurable, x: Measurable, te: TrailingEdge): MeasuredFields<'xu' | 'yu' | 'xl' | 'yl'>;
  naca4Nodes(m: number, p: number, t: number, te: TrailingEdge, n: number): readonly Node[];
  hessSmith(alpha: number, nodes: ArrayLike<Arg>): Panel;
  thinNaca4(m: number, p: number, alpha: number): ThinAirfoil;
  thinNaca4(m: Measurable, p: Measurable, alpha: Measurable): MeasuredFields<'alpha_l0' | 'cl' | 'cm_le' | 'cm_c4'>;
  thinNaca4Fourier(m: number, p: number, n: number): number;
  thinNaca4Fourier(m: Measurable, p: Measurable, n: number): MeasuredValue;
  vlm(aspect_ratio: number, taper: number, sweep: number, alpha: number, n: number): WingLift;
  thwaitesTheta(nu: number, x: ArrayLike<number>, u: ArrayLike<number>): number;
  thwaitesLambda(theta: number, nu: number, dudx: number): number;
  thwaitesLambda(theta: Measurable, nu: Measurable, dudx: Measurable): MeasuredValue;
  thwaitesLCb(lambda: number): number;
  thwaitesLCb(lambda: Measurable): MeasuredValue;
  thwaitesHCb(lambda: number): number;
  thwaitesHCb(lambda: Measurable): MeasuredValue;
  kpDeltaStarRatio(lambda: number): number;
  kpDeltaStarRatio(lambda: Measurable): MeasuredValue;
  kpThetaRatio(lambda: number): number;
  kpThetaRatio(lambda: Measurable): MeasuredValue;
  kpWallShearParameter(lambda: number): number;
  kpWallShearParameter(lambda: Measurable): MeasuredValue;
  headH1Cb(h: number): number;
  headH1Cb(h: Measurable): MeasuredValue;
  headEntrainmentFCb(h1: number): number;
  headEntrainmentFCb(h1: Measurable): MeasuredValue;
  ludwiegTillmannCf(h: number, re_theta: number): number;
  ludwiegTillmannCf(h: Measurable, re_theta: Measurable): MeasuredValue;
  standardAtmosphere(h: number): StandardAir;
  geopotentialAltitude(z: number, r0: number): number;
  geometricAltitude(h: number, r0: number): number;
  pressureAltitude(p: number): number;
  densityAltitude(rho: number): number;
  prandtlGlauert(value: number, mach: number): number;
  impactPressureGamma(mach: number, static_pressure: number, gamma: number): number;
  impactPressure(mach: number, static_pressure: number): number;
  machFromImpactPressureGamma(qc: number, static_pressure: number, gamma: number): number;
  machFromImpactPressure(qc: number, static_pressure: number): number;
  machFromImpactPressure(qc: Measurable, static_pressure: Measurable): MeasuredValue;
  casFromMach(mach: number, static_pressure: number): number;
  casFromMach(mach: Measurable, static_pressure: Measurable): MeasuredValue;
  machFromCas(cas: number, static_pressure: number): number;
  tasFromMach(mach: number, temperature: number): number;
  machFromTas(tas: number, temperature: number): number;
  casFromTas(tas: number, static_pressure: number, temperature: number): number;
  tasFromCas(cas: number, static_pressure: number, temperature: number): number;
  tasFromCas(cas: Measurable, static_pressure: Measurable, temperature: Measurable): MeasuredValue;
  easFromMach(mach: number, static_pressure: number): number;
  easFromTas(tas: number, density: number): number;
  tasFromEas(eas: number, density: number): number;
  easFromCas(cas: number, static_pressure: number): number;
  dynamicPressureGamma(mach: number, static_pressure: number, gamma: number): number;
  dynamicPressure(mach: number, static_pressure: number): number;
  dynamicPressureFromTas(tas: number, density: number): number;
  compressibilityRatio(mach: number): number;
  totalTemperature(static_temperature: number, mach: number, recovery_factor: number): number;
  totalTemperature(static_temperature: Measurable, mach: Measurable, recovery_factor: Measurable): MeasuredValue;
  staticTemperature(total_temperature: number, mach: number, recovery_factor: number): number;
  knotsToMs(knots: number): number;
  feetToM(feet: number): number;
  impactPressureAtAltitude(mach: number, altitude: number): number;
  casFromMachAtAltitude(mach: number, altitude: number): number;
  machFromCasAtAltitude(cas: number, altitude: number): number;
  tasFromMachAtAltitude(mach: number, altitude: number): number;
  tasFromCasAtAltitude(cas: number, altitude: number): number;
  casFromTasAtAltitude(tas: number, altitude: number): number;
  easFromCasAtAltitude(cas: number, altitude: number): number;
  dynamicPressureAtAltitude(mach: number, altitude: number): number;
  sutherlandViscosity(t: number, mu_ref: number, t_ref: number, s: number): number;
  kinematicViscosity(mu: number, density: number): number;
  reynoldsNumber(density: number, speed: number, length: number, mu: number): number;
  reynoldsPerLength(mach: number, static_pressure: number, temperature: number, mu: number): number;
}

/** The loaded module. */
export interface AeroBasic {
  readonly version: string;
  readonly exports: WebAssembly.Exports;
  readonly functionNames: readonly string[];
  readonly f64: Functions & NumberForms;
  readonly f32: Functions;
}

/**
 * Instantiates the module (no import): the bytes or the compiled module. With no argument, loads
 * the packaged module `aero-basic.wasm` next to `aero-basic.js`.
 */
export declare function load(source?: ArrayBuffer | ArrayBufferView | WebAssembly.Module): Promise<AeroBasic>;
