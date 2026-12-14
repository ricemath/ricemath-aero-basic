import { AeroBasicError, STATUS } from "../../wasm/js/aero-basic.js";
import type { TrailingEdge } from "../../wasm/js/aero-basic.js";
import { call, engine } from "./engine.ts";

function invalid(name: string, reason: string): never {
  throw new AeroBasicError(STATUS.INVALID_INPUT, "invalid_input", name, reason);
}
function trailingEdge(te: number): TrailingEdge {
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
