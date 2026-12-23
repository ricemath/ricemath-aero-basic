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
export type ThinAirfoil = Readonly<{ alpha_l0: number; cl: number; cm_le: number; cm_c4: number }>;
export type Panel = Readonly<{ cl_circulation: number; cl_pressure: number; cm_origin: number; cp: readonly number[] }>;
export type Node = readonly [number, number];

/** The functions of one precision (`f64` or `f32`): the members of `load(...).f64`. */
export type FullSpanLift = Readonly<{ CL: number; CDi: number; Cl: number }>;
export type LatticeLift = Readonly<{ CL: number; CDi: number; CM: number }>;

export type ReflexConstants = Readonly<{ m: number; k1: number; k2k1: number }>;
export type MeanLineGH = Readonly<{ g: number; h: number }>;
export interface Functions {
  naca5ReflexConstants(designation: number): ReflexConstants;
  naca5ReflexCamber(designation: number, design_cl: number, x: number): Camber;
  naca5ReflexSurface(designation: number, design_cl: number, t: number, x: number, te: TrailingEdge): Surface;
  naca6MeanLine(a: number, design_cl: number, x: number): Camber;
  naca6MeanLineGH(a: number): MeanLineGH;
  liftingLineGeneral(aspect_ratio: number, taper: number, a0: number, alpha: ArrayLike<number>): FullSpanLift;
  vlmGeneral(aspect_ratio: number, taper: number, sweep: number, alpha: number, strips: number, rows: number, spacing?: number, dihedral?: number, xref?: number, zref?: number, camber_slope?: ArrayLike<number>): LatticeLift;
  call(name: string, args: ArrayLike<Arg>): readonly number[];
  solveDense(a: ArrayLike<number>): readonly number[];
  naca4Thickness(t: number, x: number, te: TrailingEdge): number;
  naca4Camber(m: number, p: number, x: number): Camber;
  naca4Surface(m: number, p: number, t: number, x: number, te: TrailingEdge): Surface;
  naca4ThicknessMax(t: number, te: TrailingEdge): ThicknessMax;
  joukowskiPoint(mux: number, muy: number, theta: number): Point;
  joukowskiLift(mux: number, muy: number, alpha: number): JoukowskiLift;
  joukowskiCp(mux: number, muy: number, alpha: number, theta: number): number;
  liftingLine(aspect_ratio: number, taper: number, alpha_root: number, washout: number, a0: number, n: number): LiftingLine;
  ellipticWing(aspect_ratio: number, a0: number, alpha: number): WingLift;
  naca5Constants(design_cl: number, p: number): Naca5Constants;
  naca5Camber(design_cl: number, p: number, x: number): Camber;
  naca5Surface(design_cl: number, p: number, t: number, x: number, te: TrailingEdge): Surface;
  naca4Nodes(m: number, p: number, t: number, te: TrailingEdge, n: number): readonly Node[];
  hessSmith(alpha: number, nodes: ArrayLike<Arg>): Panel;
  thinNaca4(m: number, p: number, alpha: number): ThinAirfoil;
  thinNaca4Fourier(m: number, p: number, n: number): number;
  vlm(aspect_ratio: number, taper: number, sweep: number, alpha: number, n: number): WingLift;
  thwaitesTheta(nu: number, x: ArrayLike<number>, u: ArrayLike<number>): number;
  thwaitesLambda(theta: number, nu: number, dudx: number): number;
  thwaitesLCb(lambda: number): number;
  thwaitesHCb(lambda: number): number;
  kpDeltaStarRatio(lambda: number): number;
  kpThetaRatio(lambda: number): number;
  kpWallShearParameter(lambda: number): number;
  headH1Cb(h: number): number;
  headEntrainmentFCb(h1: number): number;
  ludwiegTillmannCf(h: number, re_theta: number): number;
}

/** The loaded module. */
export interface AeroBasic {
  readonly version: string;
  readonly exports: WebAssembly.Exports;
  readonly functionNames: readonly string[];
  readonly f64: Functions;
  readonly f32: Functions;
}

/**
 * Instantiates the module (no import): the bytes or the compiled module. With no argument, loads
 * the packaged module `aero-basic.wasm` next to `aero-basic.js`.
 */
export declare function load(source?: ArrayBuffer | ArrayBufferView | WebAssembly.Module): Promise<AeroBasic>;
