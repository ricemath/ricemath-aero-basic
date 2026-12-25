import { AeroBasicError, STATUS } from "../../wasm/js/aero-basic.js";
import type { TrailingEdge } from "../../wasm/js/aero-basic.js";
import { call, engine } from "./engine.ts";

export function invalid(name: string, reason: string): never {
  throw new AeroBasicError(STATUS.INVALID_INPUT, "invalid_input", name, reason);
}
export function trailingEdge(te: number): TrailingEdge {
  if (te !== 0 && te !== 1) invalid("te", "must be 0 (open) or 1 (closed)");
  return te;
}

/**
 * Solves a dense linear system from an augmented matrix.
 * @customfunction SOLVE_DENSE
 * @param a Finite augmented matrix, n rows of n+1 columns; caller equation units.
 * @param n Dimensionless integer, at least 1, at most 2^53-1.
 * @returns Solution as a column, in the units of the caller equations.
 */
export function solve_dense(a: number[][], n: number): number[][] {
  return call(() => {
    if (!Number.isSafeInteger(n) || n < 1) invalid("n", "must be a positive safe integer");
    if (a.length !== n || a.some((row) => row.length !== n + 1)) {
      invalid("a", "must have n rows and n+1 columns");
    }
    return engine()
      .f64.solveDense(a.flat())
      .map((value) => [value]);
  });
}

/**
 * Returns the NACA 4-digit half thickness.
 * @customfunction NACA4_THICKNESS
 * @param t Thickness/chord, finite in (0, 1].
 * @param x Position in chord units, finite in [0, 1].
 * @param te Dimensionless trailing edge: 0 (open), 1 (closed).
 * @returns Half thickness in chord units.
 */
export function naca4_thickness(t: number, x: number, te: number): number {
  return call(() => engine().f64.naca4Thickness(t, x, trailingEdge(te)));
}

/**
 * Returns the NACA 4-digit mean line and slope.
 * @customfunction NACA4_CAMBER
 * @param m Camber/chord, finite in [0, 0.5].
 * @param p Camber position in chord units, finite in [0, 1); positive when m > 0.
 * @param x Position in chord units, finite in [0, 1].
 * @returns One row: yc in chord units, slope dimensionless.
 */
export function naca4_camber(m: number, p: number, x: number): number[][] {
  return call(() => {
    const { yc, slope } = engine().f64.naca4Camber(m, p, x);
    return [[yc, slope]];
  });
}

/**
 * Returns the upper and lower NACA 4-digit surface points.
 * @customfunction NACA4_SURFACE
 * @param m Camber/chord, finite in [0, 0.5].
 * @param p Camber position in chord units, finite in [0, 1); positive when m > 0.
 * @param t Thickness/chord, finite in (0, 1].
 * @param x Mean-line position in chord units, finite in [0, 1].
 * @param te Dimensionless trailing edge: 0 (open), 1 (closed).
 * @returns One row: xu, yu, xl, yl in chord units.
 */
export function naca4_surface(m: number, p: number, t: number, x: number, te: number): number[][] {
  return call(() => {
    const { xu, yu, xl, yl } = engine().f64.naca4Surface(m, p, t, x, trailingEdge(te));
    return [[xu, yu, xl, yl]];
  });
}

function integer(name: string, value: number): number {
  if (!Number.isSafeInteger(value) || value < 0 || value > 2 ** 32 - 1) {
    invalid(name, "must be a whole number in [0, 2^32-1]");
  }
  return value;
}

// Field order is explicit at each call, independent of object property order.
function row<T>(value: T, ...fields: (keyof T)[]): T[keyof T][][] {
  return [fields.map((field) => value[field])];
}
/**
 * Returns the maximum half thickness of a NACA 4-digit section.
 * @customfunction NACA4_THICKNESS_MAX
 * @param t Thickness/chord, finite in (0, 1].
 * @param te Dimensionless trailing edge: 0 (open), 1 (closed).
 * @returns One row: x position in chord units, value in chord units.
 */
export function naca4_thickness_max(t: number, te: number): number[][] {
  return call(() => row(engine().f64.naca4ThicknessMax(t, trailingEdge(te)), "x", "value"));
}
/**
 * Returns a point of the Joukowski airfoil.
 * @customfunction JOUKOWSKI_POINT
 * @param mux Circle offset in mapping units, finite in [0, 0.5].
 * @param muy Circle offset in mapping units, finite in [0, 0.5].
 * @param theta Circle angle in radians, finite.
 * @returns One row: x, y in mapping units.
 */
export function joukowski_point(mux: number, muy: number, theta: number): number[][] {
  return call(() => row(engine().f64.joukowskiPoint(mux, muy, theta), "x", "y"));
}
/**
 * Returns the lift of the Joukowski airfoil.
 * @customfunction JOUKOWSKI_LIFT
 * @param mux Circle offset in mapping units, finite in [0, 0.5].
 * @param muy Circle offset in mapping units, finite in [0, 0.5].
 * @param alpha Angle of attack in radians, finite.
 * @returns One row: cl dimensionless, chord in mapping units, gamma in mapping units.
 */
export function joukowski_lift(mux: number, muy: number, alpha: number): number[][] {
  return call(() => row(engine().f64.joukowskiLift(mux, muy, alpha), "cl", "chord", "gamma"));
}
/**
 * Returns the pressure coefficient on the Joukowski airfoil.
 * @customfunction JOUKOWSKI_CP
 * @param mux Circle offset in mapping units, finite in [0, 0.5].
 * @param muy Circle offset in mapping units, finite in [0, 0.5].
 * @param alpha Angle of attack in radians, finite.
 * @param theta Circle angle in radians, finite.
 * @returns Pressure coefficient, dimensionless.
 */
export function joukowski_cp(mux: number, muy: number, alpha: number, theta: number): number {
  return call(() => engine().f64.joukowskiCp(mux, muy, alpha, theta));
}
/**
 * Solves the lifting line of a tapered wing.
 * @customfunction LIFTING_LINE
 * @param aspect_ratio Dimensionless, finite and above 0.
 * @param taper Tip/root chord ratio, finite in [0, 10].
 * @param alpha_root Root angle in radians, finite.
 * @param washout Tip washout in radians, finite.
 * @param a0 Section lift slope per radian, finite and above 0.
 * @param n Dimensionless integer, in [1, 500]. The wrapper allocates the work space.
 * @returns One row: CL, CDi, e, all dimensionless.
 */
export function lifting_line(
  aspect_ratio: number,
  taper: number,
  alpha_root: number,
  washout: number,
  a0: number,
  n: number,
): number[][] {
  return call(() => {
    const { f64 } = engine();
    const r = f64.liftingLine(aspect_ratio, taper, alpha_root, washout, a0, integer("n", n));
    return row(r, "CL", "CDi", "e");
  });
}
/**
 * Returns the lift of an elliptic wing.
 * @customfunction ELLIPTIC_WING
 * @param aspect_ratio Dimensionless, finite and above 0.
 * @param a0 Section lift slope per radian, finite and above 0.
 * @param alpha Angle of attack in radians, finite.
 * @returns One row: CL, CDi, both dimensionless.
 */
export function elliptic_wing(aspect_ratio: number, a0: number, alpha: number): number[][] {
  return call(() => row(engine().f64.ellipticWing(aspect_ratio, a0, alpha), "CL", "CDi"));
}
/**
 * Returns the constants of a NACA 5-digit mean line.
 * @customfunction NACA5_CONSTANTS
 * @param design_cl Design lift coefficient, dimensionless, finite in (0, 2].
 * @param p Camber position in chord units, finite in [0.05, 0.4].
 * @returns One row: m in chord units, k1 dimensionless.
 */
export function naca5_constants(design_cl: number, p: number): number[][] {
  return call(() => row(engine().f64.naca5Constants(design_cl, p), "m", "k1"));
}
/**
 * Returns the NACA 5-digit mean line and slope.
 * @customfunction NACA5_CAMBER
 * @param design_cl Design lift coefficient, dimensionless, finite in (0, 2].
 * @param p Camber position in chord units, finite in [0.05, 0.4].
 * @param x Position in chord units, finite in [0, 1].
 * @returns One row: yc in chord units, slope dimensionless.
 */
export function naca5_camber(design_cl: number, p: number, x: number): number[][] {
  return call(() => row(engine().f64.naca5Camber(design_cl, p, x), "yc", "slope"));
}
/**
 * Returns the upper and lower NACA 5-digit surface points.
 * @customfunction NACA5_SURFACE
 * @param design_cl Design lift coefficient, dimensionless, finite in (0, 2].
 * @param p Camber position in chord units, finite in [0.05, 0.4].
 * @param t Thickness/chord, finite in (0, 1].
 * @param x Mean-line position in chord units, finite in [0, 1].
 * @param te Dimensionless trailing edge: 0 (open), 1 (closed).
 * @returns One row: xu, yu, xl, yl in chord units.
 */
export function naca5_surface(
  design_cl: number,
  p: number,
  t: number,
  x: number,
  te: number,
): number[][] {
  return call(() =>
    row(engine().f64.naca5Surface(design_cl, p, t, x, trailingEdge(te)), "xu", "yu", "xl", "yl"),
  );
}
/**
 * Returns the nodes of a NACA 4-digit section.
 * @customfunction NACA4_NODES
 * @param m Camber/chord, finite in [0, 0.5].
 * @param p Camber position in chord units, finite in [0, 1); positive when m > 0.
 * @param t Thickness/chord, finite in (0, 1].
 * @param te Dimensionless trailing edge: 0 (open), 1 (closed).
 * @param n Dimensionless even panel count in [4, 100000]; wrapper allocates the output.
 * @returns Rows of x, y in chord units, one row per node.
 */
export function naca4_nodes(m: number, p: number, t: number, te: number, n: number): number[][] {
  return call(() => {
    const nodes = engine().f64.naca4Nodes(m, p, t, trailingEdge(te), integer("n", n));
    return nodes.map(([x, y]) => [x, y]);
  });
}
/**
 * Solves the Hess-Smith panel method for a section given as nodes.
 * @customfunction HESS_SMITH
 * @param nodes Range of x, y node pairs in chord units, row by row, finite.
 * @param alpha Angle of attack in radians, finite.
 * @returns One row: cl_circulation, cl_pressure, cm_origin, then cp per panel, dimensionless.
 */
export function hess_smith(nodes: number[][], alpha: number): number[][] {
  return call(() => {
    if (nodes.some((row) => row.length !== 2)) invalid("nodes", "must have 2 columns");
    const { cl_circulation, cl_pressure, cm_origin, cp } = engine().f64.hessSmith(alpha, nodes);
    return [[cl_circulation, cl_pressure, cm_origin, ...cp]];
  });
}
/**
 * Returns the thin-airfoil results of a NACA 4-digit mean line.
 * @customfunction THIN_NACA4
 * @param m Camber/chord, finite in [0, 0.5].
 * @param p Camber position in chord units, finite in [0, 1); positive when m > 0.
 * @param alpha Angle of attack in radians, finite.
 * @returns One row: alpha_l0 in radians, cl, cm_le, cm_c4, dimensionless.
 */
export function thin_naca4(m: number, p: number, alpha: number): number[][] {
  return call(() => row(engine().f64.thinNaca4(m, p, alpha), "alpha_l0", "cl", "cm_le", "cm_c4"));
}
/**
 * Returns a Fourier coefficient of a NACA 4-digit mean line.
 * @customfunction THIN_NACA4_FOURIER
 * @param m Camber/chord, finite in [0, 0.5].
 * @param p Camber position in chord units, finite in [0, 1); positive when m > 0.
 * @param n Dimensionless integer in [1, 100000].
 * @returns Coefficient A_n in radians.
 */
export function thin_naca4_fourier(m: number, p: number, n: number): number {
  return call(() => engine().f64.thinNaca4Fourier(m, p, integer("n", n)));
}
/**
 * Solves the vortex lattice method for a tapered, swept wing.
 * @customfunction VLM
 * @param aspect_ratio Dimensionless, finite and above 0.
 * @param taper Tip/root chord ratio, finite in [0, 10].
 * @param sweep Sweep angle in radians, finite in [-1.4, 1.4].
 * @param alpha Angle of attack in radians, finite.
 * @param n Dimensionless even panel count in [2, 500]; wrapper allocates the work space.
 * @returns One row: CL, CDi, both dimensionless.
 */
export function vlm(
  aspect_ratio: number,
  taper: number,
  sweep: number,
  alpha: number,
  n: number,
): number[][] {
  return call(() =>
    row(engine().f64.vlm(aspect_ratio, taper, sweep, alpha, integer("n", n)), "CL", "CDi"),
  );
}

/**
 * Returns the thwaites theta boundary-layer result.
 * @customfunction THWAITES_THETA
 * @param x Increasing stations from zero, in length units.
 * @param u Positive edge speeds in length per time.
 * @param nu Positive kinematic viscosity, length squared per time.
 * @returns Momentum thickness, in length units.
 */
export function thwaites_theta(x: number[][], u: number[][], nu: number): number {
  return call(() => {
    const stations = x.flat();
    const speeds = u.flat();
    if (stations.length < 2 || stations.length !== speeds.length) {
      invalid("x", "x and u need the same length, at least 2");
    }
    return engine().f64.thwaitesTheta(nu, stations, speeds);
  });
}

/**
 * Returns the thwaites lambda boundary-layer result.
 * @customfunction THWAITES_LAMBDA
 * @param theta Nonnegative momentum thickness, in length units.
 * @param nu Positive kinematic viscosity, length squared per time.
 * @param dudx Finite speed gradient per time.
 * @returns Dimensionless boundary-layer result.
 */
export function thwaites_lambda(theta: number, nu: number, dudx: number): number {
  return call(() => engine().f64.thwaitesLambda(theta, nu, dudx));
}

/**
 * Returns the thwaites l cb boundary-layer result.
 * @customfunction THWAITES_L_CB
 * @param lambda Dimensionless pressure-gradient parameter in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function thwaites_l_cb(lambda: number): number {
  return call(() => engine().f64.thwaitesLCb(lambda));
}

/**
 * Returns the thwaites h cb boundary-layer result.
 * @customfunction THWAITES_H_CB
 * @param lambda Dimensionless pressure-gradient parameter in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function thwaites_h_cb(lambda: number): number {
  return call(() => engine().f64.thwaitesHCb(lambda));
}

/**
 * Returns the kp delta star ratio boundary-layer result.
 * @customfunction KP_DELTA_STAR_RATIO
 * @param lambda Dimensionless pressure-gradient parameter in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function kp_delta_star_ratio(lambda: number): number {
  return call(() => engine().f64.kpDeltaStarRatio(lambda));
}

/**
 * Returns the kp theta ratio boundary-layer result.
 * @customfunction KP_THETA_RATIO
 * @param lambda Dimensionless pressure-gradient parameter in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function kp_theta_ratio(lambda: number): number {
  return call(() => engine().f64.kpThetaRatio(lambda));
}

/**
 * Returns the kp wall shear parameter boundary-layer result.
 * @customfunction KP_WALL_SHEAR_PARAMETER
 * @param lambda Dimensionless pressure-gradient parameter in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function kp_wall_shear_parameter(lambda: number): number {
  return call(() => engine().f64.kpWallShearParameter(lambda));
}

/**
 * Returns the head h1 cb boundary-layer result.
 * @customfunction HEAD_H1_CB
 * @param h Dimensionless shape factor in the model range.
 * @returns Dimensionless boundary-layer result.
 */
export function head_h1_cb(h: number): number {
  return call(() => engine().f64.headH1Cb(h));
}

/**
 * Returns the head entrainment f cb boundary-layer result.
 * @customfunction HEAD_ENTRAINMENT_F_CB
 * @param h1 Dimensionless entrainment shape parameter, above 3.
 * @returns Dimensionless boundary-layer result.
 */
export function head_entrainment_f_cb(h1: number): number {
  return call(() => engine().f64.headEntrainmentFCb(h1));
}

/**
 * Returns the ludwieg tillmann cf boundary-layer result.
 * @customfunction LUDWIEG_TILLMANN_CF
 * @param h Dimensionless shape factor in the model range.
 * @param re_theta Positive momentum-thickness Reynolds number.
 * @returns Dimensionless boundary-layer result.
 */
export function ludwieg_tillmann_cf(h: number, re_theta: number): number {
  return call(() => engine().f64.ludwiegTillmannCf(h, re_theta));
}

/**
 * Returns full-span lift, induced drag and rolling moment.
 * @customfunction LIFTING_LINE_GENERAL
 * @param aspect_ratio Positive finite span squared over area.
 * @param taper Finite tip/root chord ratio in [0,10].
 * @param a0 Positive finite section slope per radian.
 * @param alpha Station angles in radians, 1 to 500 values, read by row.
 * @returns One row of dimensionless CL, CDi, Cl.
 */
export function lifting_line_general(
  aspect_ratio: number,
  taper: number,
  a0: number,
  alpha: number[][],
): number[][] {
  return call(() =>
    row(engine().f64.liftingLineGeneral(aspect_ratio, taper, a0, alpha.flat()), "CL", "CDi", "Cl"),
  );
}

/**
 * Returns lattice lift, induced drag and pitching moment.
 * @customfunction VLM_GENERAL
 * @param aspect_ratio Positive finite span squared over area.
 * @param taper Finite tip/root chord ratio in [0,10].
 * @param sweep Leading-edge sweep in radians, absolute value at most 1.4.
 * @param alpha Finite angle of attack in radians.
 * @param strips Even integer in [2,100].
 * @param rows Chordwise rows in [1,8], strips times rows at most 200.
 * @param spacing Optional spacing: 0 equal, 1 cosine; default 0.
 * @param dihedral Optional dihedral in radians, absolute value at most 1.2; default 0.
 * @param xref Optional moment reference x in half-span units; default 0.
 * @param zref Optional moment reference z in half-span units; default 0.
 * @param camber_slope Optional panel slopes in [-1,1], read by row; default empty.
 * @returns One row of dimensionless CL, CDi, CM.
 */
export function vlm_general(
  aspect_ratio: number,
  taper: number,
  sweep: number,
  alpha: number,
  strips: number,
  rows: number,
  spacing?: number,
  dihedral?: number,
  xref?: number,
  zref?: number,
  camber_slope?: number[][],
): number[][] {
  return call(() =>
    row(
      engine().f64.vlmGeneral(
        aspect_ratio,
        taper,
        sweep,
        alpha,
        strips,
        rows,
        spacing ?? 0,
        dihedral ?? 0,
        xref ?? 0,
        zref ?? 0,
        camber_slope?.flat() ?? [],
      ),
      "CL",
      "CDi",
      "CM",
    ),
  );
}

/**
 * Returns the dimensionless constants of a reflexed 5-digit mean line.
 * @customfunction NACA5_REFLEX_CONSTANTS
 * @param designation Dimensionless designation: 221, 231, 241 or 251.
 * @returns One row: m, k1, k2k1.
 */
export function naca5_reflex_constants(designation: number): number[][] {
  return call(() =>
    row(engine().f64.naca5ReflexConstants(integer("designation", designation)), "m", "k1", "k2k1"),
  );
}

/**
 * Returns height in chord units and dimensionless slope of a reflexed mean line.
 * @customfunction NACA5_REFLEX_CAMBER
 * @param designation Dimensionless designation: 221, 231, 241 or 251.
 * @param design_cl Dimensionless design lift, finite in (0, 2].
 * @param x Position in chord units, finite in [0, 1].
 * @returns One row: yc, slope.
 */
export function naca5_reflex_camber(designation: number, design_cl: number, x: number): number[][] {
  return call(() =>
    row(
      engine().f64.naca5ReflexCamber(integer("designation", designation), design_cl, x),
      "yc",
      "slope",
    ),
  );
}

/**
 * Returns upper and lower reflexed surface points in chord units.
 * @customfunction NACA5_REFLEX_SURFACE
 * @param designation Dimensionless designation: 221, 231, 241 or 251.
 * @param design_cl Dimensionless design lift, finite in (0, 2].
 * @param t Thickness/chord, finite in (0, 1].
 * @param x Position in chord units, finite in [0, 1].
 * @param te Dimensionless edge: 0 open or 1 closed.
 * @returns One row: xu, yu, xl, yl.
 */
export function naca5_reflex_surface(
  designation: number,
  design_cl: number,
  t: number,
  x: number,
  te: number,
): number[][] {
  return call(() =>
    row(
      engine().f64.naca5ReflexSurface(
        integer("designation", designation),
        design_cl,
        t,
        x,
        trailingEdge(te),
      ),
      "xu",
      "yu",
      "xl",
      "yl",
    ),
  );
}

/**
 * Returns height in chord units and dimensionless slope of a 6-series mean line.
 * @customfunction NACA6_MEAN_LINE
 * @param a Dimensionless loaded chord fraction, finite in [0, 1).
 * @param design_cl Dimensionless design lift, finite in (0, 2].
 * @param x Position in chord units, finite in (0, 1].
 * @returns One row: yc, slope.
 */
export function naca6_mean_line(a: number, design_cl: number, x: number): number[][] {
  return call(() => row(engine().f64.naca6MeanLine(a, design_cl, x), "yc", "slope"));
}

/**
 * Returns the dimensionless g and h of a 6-series mean line.
 * @customfunction NACA6_MEAN_LINE_G_H
 * @param a Dimensionless loaded chord fraction, finite in [0, 1).
 * @returns One row: g, h.
 */
export function naca6_mean_line_g_h(a: number): number[][] {
  return call(() => row(engine().f64.naca6MeanLineGH(a), "g", "h"));
}

/**
 * Returns the 1976 standard atmosphere at a geopotential altitude.
 * @customfunction STANDARD_ATMOSPHERE
 * @param h Geopotential altitude in metres, finite in [-5000, 84852].
 * @returns One row: T in kelvin, P in pascal, rho in kg/m^3, a in m/s.
 */
export function standard_atmosphere(h: number): number[][] {
  return call(() => row(engine().f64.standardAtmosphere(h), "T", "P", "rho", "a"));
}

/**
 * Returns the geopotential altitude of a geometric altitude.
 * @customfunction GEOPOTENTIAL_ALTITUDE
 * @param z Geometric altitude in metres, finite and above -r0.
 * @param r0 Earth radius in metres, finite and above 0 (the standard uses 6356766).
 * @returns Geopotential altitude in metres.
 */
export function geopotential_altitude(z: number, r0: number): number {
  return call(() => engine().f64.geopotentialAltitude(z, r0));
}

/**
 * Returns the geometric altitude of a geopotential altitude.
 * @customfunction GEOMETRIC_ALTITUDE
 * @param h Geopotential altitude in metres, finite and below r0.
 * @param r0 Earth radius in metres, finite and above 0 (the standard uses 6356766).
 * @returns Geometric altitude in metres.
 */
export function geometric_altitude(h: number, r0: number): number {
  return call(() => engine().f64.geometricAltitude(h, r0));
}

/**
 * Returns the pressure altitude of a static pressure.
 * @customfunction PRESSURE_ALTITUDE
 * @param p Static pressure in pascal, finite and in the range of the model.
 * @returns Geopotential altitude in metres.
 */
export function pressure_altitude(p: number): number {
  return call(() => engine().f64.pressureAltitude(p));
}

/**
 * Returns the density altitude of an air density.
 * @customfunction DENSITY_ALTITUDE
 * @param rho Air density in kg/m^3, finite and in the range of the model.
 * @returns Geopotential altitude in metres.
 */
export function density_altitude(rho: number): number {
  return call(() => engine().f64.densityAltitude(rho));
}

/**
 * Returns the Prandtl-Glauert corrected coefficient.
 * @customfunction PRANDTL_GLAUERT
 * @param value Incompressible coefficient, dimensionless, finite.
 * @param mach Mach number, dimensionless, finite and below 1.
 * @returns Corrected coefficient, dimensionless.
 */
export function prandtl_glauert(value: number, mach: number): number {
  return call(() => engine().f64.prandtlGlauert(value, mach));
}

/**
 * Returns the calibrated airspeed from a Mach number at a standard altitude.
 * @customfunction CAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number, dimensionless, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns Calibrated airspeed in m/s.
 */
export function cas_from_mach_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.casFromMachAtAltitude(mach, altitude));
}

/**
 * Returns the Mach number from a calibrated airspeed at a standard altitude.
 * @customfunction MACH_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns Mach number, dimensionless.
 */
export function mach_from_cas_at_altitude(cas: number, altitude: number): number {
  return call(() => engine().f64.machFromCasAtAltitude(cas, altitude));
}

/**
 * Returns the true airspeed from a Mach number at a standard altitude.
 * @customfunction TAS_FROM_MACH_AT_ALTITUDE
 * @param mach Mach number, dimensionless, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns True airspeed in m/s.
 */
export function tas_from_mach_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.tasFromMachAtAltitude(mach, altitude));
}

/**
 * Returns the true airspeed from a calibrated airspeed at a standard altitude.
 * @customfunction TAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns True airspeed in m/s.
 */
export function tas_from_cas_at_altitude(cas: number, altitude: number): number {
  return call(() => engine().f64.tasFromCasAtAltitude(cas, altitude));
}

/**
 * Returns the calibrated airspeed from a true airspeed at a standard altitude.
 * @customfunction CAS_FROM_TAS_AT_ALTITUDE
 * @param tas True airspeed in m/s, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns Calibrated airspeed in m/s.
 */
export function cas_from_tas_at_altitude(tas: number, altitude: number): number {
  return call(() => engine().f64.casFromTasAtAltitude(tas, altitude));
}

/**
 * Returns the equivalent airspeed from a calibrated airspeed at a standard altitude.
 * @customfunction EAS_FROM_CAS_AT_ALTITUDE
 * @param cas Calibrated airspeed in m/s, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns Equivalent airspeed in m/s.
 */
export function eas_from_cas_at_altitude(cas: number, altitude: number): number {
  return call(() => engine().f64.easFromCasAtAltitude(cas, altitude));
}

/**
 * Returns the dynamic pressure from a Mach number at a standard altitude.
 * @customfunction DYNAMIC_PRESSURE_AT_ALTITUDE
 * @param mach Mach number, dimensionless, 0 or more.
 * @param altitude Geopotential altitude in metres, from -5000 to 84852.
 * @returns Dynamic pressure in Pa.
 */
export function dynamic_pressure_at_altitude(mach: number, altitude: number): number {
  return call(() => engine().f64.dynamicPressureAtAltitude(mach, altitude));
}
