// @ts-check
/**
 * JavaScript wrapper of the WebAssembly module of `ricemath-aero-basic` (see docs/wasm.md).
 * The wrapper computes nothing: it finds each function number by its name, copies the
 * arguments into the module memory, calls the module and gives the result list a shape.
 * ES module for Node 22 and browsers. `load()` with no argument reads the packaged module
 * `aero-basic.wasm` next to this file (Node: `node:fs/promises`; browser: `fetch`).
 * @module
 */

import { FORMS } from './number-forms.js';

/** Status codes: the kinds of the C library and the bad-call status of the module. */
export const STATUS = Object.freeze({
  OK: 0,
  INVALID_INPUT: 1,
  NOT_FINITE: 2,
  NOT_CONVERGED: 3,
  SINGULAR: 4,
  NULL_POINTER: 5,
  PANIC: 6,
  UNKNOWN_ERROR: 7,
  BAD_STD_DEV: 8,
  BAD_CORRELATION: 9,
  UNAVAILABLE: 10,
  BAD_CALL: 100,
});

/** An error of the module: a core error with its C code and detail, or a bad call (100). */
export class AeroBasicError extends Error {
  /**
   * @param {number} status the status of the call (the C code, or 100 for a bad call)
   * @param {string} code the name of the status (for example `invalid_input`)
   * @param {string} input the `field` of the detail record: the name of the wrong argument
   * @param {string} reason the `reason` of the detail record
   */
  constructor(status, code, input, reason) {
    super(`${code}${input === '' ? '' : ` (${input})`}: ${reason}`);
    this.name = 'AeroBasicError';
    /** @readonly */
    this.status = status;
    /** @readonly */
    this.code = code;
    /** @readonly */
    this.input = input;
    /** @readonly */
    this.reason = reason;
  }
}

/**
 * The exports of the module that the wrapper uses (prefix `rm_aerobasic_wasm_`).
 * @typedef {{
 *   memory: WebAssembly.Memory,
 *   rm_aerobasic_wasm_args: (count: number) => number,
 *   rm_aerobasic_wasm_call: (fn: number) => number,
 *   rm_aerobasic_wasm_call_f32: (fn: number) => number,
 *   rm_aerobasic_wasm_args_i64: (count: number) => number,
 *   rm_aerobasic_wasm_call_ratio: (fn: number) => number,
 *   rm_aerobasic_wasm_call_i64: (fn: number) => number,
 *   rm_aerobasic_wasm_exact_ptr: () => number,
 *   rm_aerobasic_wasm_exact_len: () => number,
 *   rm_aerobasic_wasm_measured: (fn: number) => number,
 *   rm_aerobasic_wasm_measured_f32: (fn: number) => number,
 *   rm_aerobasic_wasm_measured_info: (fn: number) => number,
 *   rm_aerobasic_wasm_note_text: (note: number) => number,
 *   rm_aerobasic_wasm_result_ptr: () => number,
 *   rm_aerobasic_wasm_result_len: () => number,
 *   rm_aerobasic_wasm_error_ptr: () => number,
 *   rm_aerobasic_wasm_function_count: () => number,
 *   rm_aerobasic_wasm_function_name: (fn: number) => number,
 *   rm_aerobasic_wasm_status_name: (status: number) => number,
 *   rm_aerobasic_wasm_version: () => number,
 * }} Raw
 */
/** An argument: a number, or a list (of numbers or of lists) that is flattened in order. @typedef {number | { readonly length: number, readonly [index: number]: Arg }} Arg */
/** The shape of a result: field names, one value, the list, x, y pairs or the panel result. @typedef {readonly string[] | 'value' | 'list' | 'pairs' | 'panel'} Shape */

/**
 * The member table: camelCase member, function name of the module, argument names, result shape.
 * The field names are the names of the result values in the Rust documentation of each function.
 * @type {ReadonlyArray<readonly [string, string, readonly string[], Shape]>}
 */
const MEMBERS = [
  ['naca5ReflexConstants', 'naca5_reflex_constants', ['designation'], ['m', 'k1', 'k2k1']],
  ['naca5ReflexCamber', 'naca5_reflex_camber', ['designation', 'design_cl', 'x'], ['yc', 'slope']],
  ['naca5ReflexSurface', 'naca5_reflex_surface', ['designation', 'design_cl', 't', 'x', 'te'], ['xu', 'yu', 'xl', 'yl']],
  ['naca6MeanLine', 'naca6_mean_line', ['a', 'design_cl', 'x'], ['yc', 'slope']],
  ['naca6MeanLineGH', 'naca6_mean_line_g_h', ['a'], ['g', 'h']],
  ['naca6Thickness', 'naca6_thickness', ['family', 't', 'x'], ['y', 'slope']],
  ['naca6ThicknessMax', 'naca6_thickness_max', ['family'], 'value'],
  ['naca6LeadingEdgeRadius', 'naca6_leading_edge_radius', ['family', 't'], 'value'],
  ['naca6Surface', 'naca6_surface', ['family', 't', 'a', 'design_cl', 'x'], ['xu', 'yu', 'xl', 'yl']],
  ['solveDense', 'solve_dense', ['a'], 'list'],
  ['naca4Thickness', 'naca4_thickness', ['t', 'x', 'te'], 'value'],
  ['naca4Camber', 'naca4_camber', ['m', 'p', 'x'], ['yc', 'slope']],
  ['naca4Surface', 'naca4_surface', ['m', 'p', 't', 'x', 'te'], ['xu', 'yu', 'xl', 'yl']],
  ['naca4ThicknessMax', 'naca4_thickness_max', ['t', 'te'], ['x', 'value']],
  ['joukowskiPoint', 'joukowski_point', ['mux', 'muy', 'theta'], ['x', 'y']],
  ['joukowskiLift', 'joukowski_lift', ['mux', 'muy', 'alpha'], ['cl', 'chord', 'gamma']],
  ['joukowskiCp', 'joukowski_cp', ['mux', 'muy', 'alpha', 'theta'], 'value'],
  ['liftingLine', 'lifting_line', ['aspect_ratio', 'taper', 'alpha_root', 'washout', 'a0', 'n'], ['CL', 'CDi', 'e']],
  ['ellipticWing', 'elliptic_wing', ['aspect_ratio', 'a0', 'alpha'], ['CL', 'CDi']],
  ['naca5Constants', 'naca5_constants', ['design_cl', 'p'], ['m', 'k1']],
  ['naca5Camber', 'naca5_camber', ['design_cl', 'p', 'x'], ['yc', 'slope']],
  ['naca5Surface', 'naca5_surface', ['design_cl', 'p', 't', 'x', 'te'], ['xu', 'yu', 'xl', 'yl']],
  ['naca4Nodes', 'naca4_nodes', ['m', 'p', 't', 'te', 'n'], 'pairs'],
  ['hessSmith', 'hess_smith', ['alpha', 'nodes'], 'panel'],
  ['thinNaca4', 'thin_naca4', ['m', 'p', 'alpha'], ['alpha_l0', 'cl', 'cm_le', 'cm_c4']],
  ['thinNaca4Fourier', 'thin_naca4_fourier', ['m', 'p', 'n'], 'value'],
  ['vlm', 'vlm', ['aspect_ratio', 'taper', 'sweep', 'alpha', 'n'], ['CL', 'CDi']],
  ['liftingLineGeneral', 'lifting_line_general', ['aspect_ratio', 'taper', 'a0', 'alpha'], ['CL', 'CDi', 'Cl']],
  ['vlmGeneral', 'vlm_general', ['aspect_ratio', 'taper', 'sweep', 'alpha', 'strips', 'rows', 'spacing', 'dihedral', 'xref', 'zref', 'camber_slope'], ['CL', 'CDi', 'CM']],
  ['thwaitesTheta', 'thwaites_theta', ['nu', 'x', 'u'], 'value'],
  ['thwaitesLambda', 'thwaites_lambda', ['theta', 'nu', 'dudx'], 'value'],
  ['thwaitesLCb', 'thwaites_l_cb', ['lambda'], 'value'],
  ['thwaitesHCb', 'thwaites_h_cb', ['lambda'], 'value'],
  ['kpDeltaStarRatio', 'kp_delta_star_ratio', ['lambda'], 'value'],
  ['kpThetaRatio', 'kp_theta_ratio', ['lambda'], 'value'],
  ['kpWallShearParameter', 'kp_wall_shear_parameter', ['lambda'], 'value'],
  ['headH1Cb', 'head_h1_cb', ['h'], 'value'],
  ['headEntrainmentFCb', 'head_entrainment_f_cb', ['h1'], 'value'],
  ['ludwiegTillmannCf', 'ludwieg_tillmann_cf', ['h', 're_theta'], 'value'],
  ['standardAtmosphere', 'standard_atmosphere', ['h'], ['T', 'P', 'rho', 'a']],
  ['geopotentialAltitude', 'geopotential_altitude', ['z', 'r0'], 'value'],
  ['geometricAltitude', 'geometric_altitude', ['h', 'r0'], 'value'],
  ['pressureAltitude', 'pressure_altitude', ['p'], 'value'],
  ['densityAltitude', 'density_altitude', ['rho'], 'value'],
  ['prandtlGlauert', 'prandtl_glauert', ['value', 'mach'], 'value'],
  ['impactPressureGamma', 'impact_pressure_gamma', ['mach', 'static_pressure', 'gamma'], 'value'],
  ['impactPressure', 'impact_pressure', ['mach', 'static_pressure'], 'value'],
  ['machFromImpactPressureGamma', 'mach_from_impact_pressure_gamma', ['qc', 'static_pressure', 'gamma'], 'value'],
  ['machFromImpactPressure', 'mach_from_impact_pressure', ['qc', 'static_pressure'], 'value'],
  ['casFromMach', 'cas_from_mach', ['mach', 'static_pressure'], 'value'],
  ['machFromCas', 'mach_from_cas', ['cas', 'static_pressure'], 'value'],
  ['tasFromMach', 'tas_from_mach', ['mach', 'temperature'], 'value'],
  ['machFromTas', 'mach_from_tas', ['tas', 'temperature'], 'value'],
  ['casFromTas', 'cas_from_tas', ['tas', 'static_pressure', 'temperature'], 'value'],
  ['tasFromCas', 'tas_from_cas', ['cas', 'static_pressure', 'temperature'], 'value'],
  ['easFromMach', 'eas_from_mach', ['mach', 'static_pressure'], 'value'],
  ['easFromTas', 'eas_from_tas', ['tas', 'density'], 'value'],
  ['tasFromEas', 'tas_from_eas', ['eas', 'density'], 'value'],
  ['easFromCas', 'eas_from_cas', ['cas', 'static_pressure'], 'value'],
  ['dynamicPressureGamma', 'dynamic_pressure_gamma', ['mach', 'static_pressure', 'gamma'], 'value'],
  ['dynamicPressure', 'dynamic_pressure', ['mach', 'static_pressure'], 'value'],
  ['dynamicPressureFromTas', 'dynamic_pressure_from_tas', ['tas', 'density'], 'value'],
  ['compressibilityRatio', 'compressibility_ratio', ['mach'], 'value'],
  ['totalTemperature', 'total_temperature', ['static_temperature', 'mach', 'recovery_factor'], 'value'],
  ['staticTemperature', 'static_temperature', ['total_temperature', 'mach', 'recovery_factor'], 'value'],
  ['knotsToMs', 'knots_to_ms', ['knots'], 'value'],
  ['feetToM', 'feet_to_m', ['feet'], 'value'],
  ['impactPressureAtAltitude', 'impact_pressure_at_altitude', ['mach', 'altitude'], 'value'],
  ['casFromMachAtAltitude', 'cas_from_mach_at_altitude', ['mach', 'altitude'], 'value'],
  ['machFromCasAtAltitude', 'mach_from_cas_at_altitude', ['cas', 'altitude'], 'value'],
  ['tasFromMachAtAltitude', 'tas_from_mach_at_altitude', ['mach', 'altitude'], 'value'],
  ['tasFromCasAtAltitude', 'tas_from_cas_at_altitude', ['cas', 'altitude'], 'value'],
  ['casFromTasAtAltitude', 'cas_from_tas_at_altitude', ['tas', 'altitude'], 'value'],
  ['easFromCasAtAltitude', 'eas_from_cas_at_altitude', ['cas', 'altitude'], 'value'],
  ['dynamicPressureAtAltitude', 'dynamic_pressure_at_altitude', ['mach', 'altitude'], 'value'],
  ['sutherlandViscosity', 'sutherland_viscosity', ['t', 'mu_ref', 't_ref', 's'], 'value'],
  ['kinematicViscosity', 'kinematic_viscosity', ['mu', 'density'], 'value'],
  ['reynoldsNumber', 'reynolds_number', ['density', 'speed', 'length', 'mu'], 'value'],
  ['reynoldsPerLength', 'reynolds_per_length', ['mach', 'static_pressure', 'temperature', 'mu'], 'value'],
];

const DECODER = new TextDecoder();

/**
 * Reads a zero-terminated text at `at`, at most `max` bytes (a new view: the memory can grow).
 * @param {Raw} raw
 * @param {number} at
 * @param {number} [max]
 */
function text(raw, at, max) {
  const bytes = new Uint8Array(raw.memory.buffer, at, max ?? raw.memory.buffer.byteLength - at);
  const end = bytes.indexOf(0);
  return DECODER.decode(bytes.subarray(0, end < 0 ? bytes.length : end));
}

/**
 * Appends the numbers of `value` to `out` in order.
 * @param {Arg} value
 * @param {number[]} out
 */
function flatten(value, out) {
  if (typeof value === 'number') out.push(value);
  else if (value !== null && typeof value === 'object' && typeof value.length === 'number') {
    for (const item of Array.from(value)) flatten(item, out);
  } else throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', 'an argument is not a number or a list');
}

/**
 * The error of the last call, made from the detail record of the module.
 * @param {Raw} raw
 * @param {number} status
 */
function failure(raw, status) {
  const at = raw.rm_aerobasic_wasm_error_ptr();
  return new AeroBasicError(status, text(raw, raw.rm_aerobasic_wasm_status_name(status)), text(raw, at + 48, 32), text(raw, at + 80, 128));
}

/**
 * Gives the result list a shape: one value, the frozen list, x, y pairs, the panel result or an
 * object with the field names.
 * @param {readonly number[]} values
 * @param {Shape} shape
 * @returns {unknown}
 */
function shaped(values, shape) {
  if (shape === 'value') return values[0];
  if (shape === 'list') return values;
  if (shape === 'pairs') {
    return Object.freeze(Array.from({ length: values.length / 2 }, (_, i) => Object.freeze([values[2 * i], values[2 * i + 1]])));
  }
  if (shape === 'panel') {
    const [cl_circulation, cl_pressure, cm_origin] = values;
    return Object.freeze({ cl_circulation, cl_pressure, cm_origin, cp: Object.freeze(values.slice(3)) });
  }
  return Object.freeze(Object.fromEntries(shape.map((field, i) => [field, values[i]])));
}

/** The exact (never measured) arguments of the measured forms. */
const EXACT = new Set(['te', 'n', 'designation']);

/**
 * True for a measured record: a non-null object that is not a list.
 * @param {unknown} v
 * @returns {v is Record<string, unknown>}
 */
function isRecord(v) {
  return v !== null && typeof v === 'object' && typeof (/** @type {{ length?: unknown }} */ (v).length) !== 'number';
}

/**
 * True for a RiceMath `Uncertain` object (by its class name or tag): its correlations would be lost.
 * @param {Record<string, unknown>} v
 */
function isRiceMath(v) {
  const tag = Reflect.get(v, Symbol.toStringTag);
  return tag === 'Uncertain' || v.constructor?.name === 'Uncertain';
}

/**
 * The measured call of a member, or `undefined` when the call is plain (the plain path then
 * runs and reports its own errors). Called only after a nonnumeric argument was found.
 * @param {Raw} raw
 * @param {number} fn
 * @param {string} member
 * @param {readonly string[]} params
 * @param {Shape} shape
 * @param {(fn: number) => number} runMeasured
 * @param {Arg[]} args
 * @returns {unknown}
 */
function measuredCall(raw, fn, member, params, shape, runMeasured, args) {
  const info = raw.rm_aerobasic_wasm_measured_info(fn);
  if (info === 0 || args.length !== params.length || !args.some(isRecord)) return undefined;
  const [lead, n, tail, outputs] = [info & 255, (info >>> 8) & 255, (info >>> 16) & 255, info >>> 24];
  /** @type {number[]} */
  const exact = [];
  /** @type {number[]} */
  const values = [];
  /** @type {number[]} */
  const sds = [];
  /** @type {string[]} */
  const names = [];
  params.forEach((param, i) => {
    const arg = /** @type {unknown} */ (args[i]);
    if (EXACT.has(param)) {
      if (typeof arg !== 'number') throw new AeroBasicError(STATUS.INVALID_INPUT, 'invalid_input', param, 'an exact argument must be a plain number');
      exact.push(arg);
      return;
    }
    names.push(param);
    if (typeof arg === 'number') {
      values.push(arg);
      sds.push(0);
    } else if (isRecord(arg) && isRiceMath(arg)) {
      throw new AeroBasicError(STATUS.BAD_CORRELATION, 'bad_correlation', param, 'a RiceMath Uncertain object loses its correlations: pass { value, stdDev } records');
    } else if (isRecord(arg) && typeof arg.value === 'number') {
      const sd = arg.stdDev === undefined ? 0 : arg.stdDev;
      if (typeof sd !== 'number' || !Number.isFinite(sd) || sd < 0) {
        throw new AeroBasicError(STATUS.BAD_STD_DEV, 'bad_std_dev', 'stdDev', 'the standard deviation is negative or not finite');
      }
      values.push(arg.value);
      sds.push(sd);
    } else throw new AeroBasicError(STATUS.INVALID_INPUT, 'invalid_input', param, 'an argument is a number or a { value, stdDev } record');
  });
  const flat = [...exact.slice(0, lead), ...values, ...sds, ...exact.slice(lead, lead + tail)];
  const at = raw.rm_aerobasic_wasm_args(flat.length);
  new Float64Array(raw.memory.buffer, at, flat.length).set(flat);
  const status = runMeasured(fn);
  if (status !== STATUS.OK) throw failure(raw, status);
  const result = new Float64Array(raw.memory.buffer, raw.rm_aerobasic_wasm_result_ptr(), raw.rm_aerobasic_wasm_result_len());
  const fields = Array.isArray(shape) ? shape : ['value'];
  /** @type {Array<{ kind: string, input: string, output: string }>} */
  const warnings = [];
  /** @type {Record<string, string>} */
  const unavailable = {};
  /** @type {Record<string, unknown>} */
  const out = {};
  for (let k = 0; k < outputs; k += 1) {
    const base = k * (3 + n);
    const note = /** @type {number} */ (result[base + 2]);
    const field = fields[k] ?? `output${k}`;
    const kind = note & 255;
    const gone = kind === 2;
    if (gone) unavailable[field] = text(raw, raw.rm_aerobasic_wasm_note_text(note));
    if (kind === 1) {
      const input = names[((note >>> 8) & 255) - 1] ?? '';
      warnings.push({ kind: 'near_limit', input, output: field });
    }
    out[field] = Object.freeze({
      value: gone ? null : result[base],
      stdDev: gone ? null : result[base + 1],
      gradient: Object.freeze(gone ? null : Array.from(result.subarray(base + 3, base + 3 + n))),
    });
  }
  if (Object.keys(unavailable).length === outputs) {
    throw new AeroBasicError(STATUS.UNAVAILABLE, 'unavailable', '', Object.values(unavailable)[0] ?? 'no standard deviation is available');
  }
  const seen = new Set();
  for (const w of warnings) {
    const key = w.input;
    if (!seen.has(key)) {
      seen.add(key);
      console.warn(`near_limit: ${key} is within 2 standard deviations of a limit or a seam (${member})`);
    }
  }
  const frozen = Object.freeze(warnings.map((w) => Object.freeze({ ...w })));
  if (!Array.isArray(shape)) return Object.freeze({ ...(/** @type {object} */ (out.value)), warnings: frozen, unavailable: Object.freeze(unavailable) });
  return Object.freeze({ ...out, warnings: frozen, unavailable: Object.freeze(unavailable) });
}

/**
 * The functions of one precision: `call(name, args)` and one member per row of the member table.
 * @param {Raw} raw
 * @param {readonly string[]} names
 * @param {(fn: number) => number} run
 * @param {(fn: number) => number} runMeasured
 * @returns {Readonly<Record<string, (...args: Arg[]) => unknown>>}
 */
function precision(raw, names, run, runMeasured) {
  /**
   * Calls the function `name` on the flattened `args`; gives the frozen result list.
   * @param {string} name
   * @param {ArrayLike<Arg>} args
   * @returns {readonly number[]}
   */
  const call = (name, args) => {
    const fn = names.indexOf(name);
    if (fn < 0) throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', `unknown function name: ${name}`);
    /** @type {number[]} */
    const flat = [];
    flatten(args, flat);
    const at = raw.rm_aerobasic_wasm_args(flat.length);
    if (at === 0) throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', 'a list is above 16777216 values');
    new Float64Array(raw.memory.buffer, at, flat.length).set(flat);
    const status = run(fn);
    if (status !== STATUS.OK) throw failure(raw, status);
    const values = new Float64Array(raw.memory.buffer, raw.rm_aerobasic_wasm_result_ptr(), raw.rm_aerobasic_wasm_result_len());
    return Object.freeze(Array.from(values));
  };
  /** @type {Record<string, (...args: Arg[]) => unknown>} */
  const members = { call: (...args) => call(String(args[0]), /** @type {ArrayLike<Arg>} */ (args[1] ?? [])) };
  for (const [member, name, params, shape] of MEMBERS) {
    members[member] = (...args) => {
      if (!args.every((a) => typeof a === 'number')) {
        const measured = measuredCall(raw, names.indexOf(name), member, params, shape, runMeasured, args);
        if (measured !== undefined) return measured;
      }
      if (name === 'vlm_general' && args.length >= 6 && args.length <= 11) {
        while (args.length < 10) args.push(0);
        if (args.length === 10) args.push([]);
      }
      if (args.length !== params.length) {
        throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', `${member} takes ${params.length} arguments (${params.join(', ')})`);
      }
      if (name === 'thwaites_theta') {
        /** @type {number[]} */
        const x = [];
        /** @type {number[]} */
        const u = [];
        flatten(args[1] ?? [], x);
        flatten(args[2] ?? [], u);
        if (x.length !== u.length) {
          throw new AeroBasicError(STATUS.INVALID_INPUT, 'invalid_input', 'x', 'x and u need the same length, at least 2');
        }
      }
      return shaped(call(name, args), shape);
    };
  }
  return Object.freeze(members);
}

/**
 * Makes the whole-number list of a ratio or integer call. A real argument is a `bigint` (or a
 * `{ num, den }` with `bigint` parts in a ratio call); it must fit in 64 bits. Other arguments
 * (codes and counts) are whole numbers.
 * @param {string} member
 * @param {string} kinds one letter for each parameter: `r` a real, `n` a code or a count
 * @param {boolean} ratio true for the ratio form, false for the integer form
 * @param {readonly unknown[]} args
 * @returns {bigint[]}
 */
function wholes(member, kinds, ratio, args) {
  if (args.length !== kinds.length) {
    throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', `${member} takes ${kinds.length} arguments`);
  }
  /** @type {bigint[]} */
  const list = [];
  /** @param {unknown} v */
  const fit = (v) => {
    if (typeof v !== 'bigint') throw new AeroBasicError(STATUS.INVALID_INPUT, 'invalid_input', member, 'a number of this form is a bigint');
    if (BigInt.asIntN(64, v) !== v) throw new AeroBasicError(STATUS.INVALID_INPUT, 'invalid_input', member, 'a bigint must be in the range of a 64-bit integer');
    return v;
  };
  args.forEach((arg, i) => {
    if (kinds[i] === 'n') {
      if (typeof arg === 'number' && Number.isSafeInteger(arg)) list.push(BigInt(arg));
      else list.push(fit(arg));
    } else if (ratio && arg !== null && typeof arg === 'object') {
      const { num, den } = /** @type {{ num?: unknown, den?: unknown }} */ (arg);
      list.push(fit(num), fit(den));
    } else list.push(fit(arg), ...(ratio ? [1n] : []));
  });
  return list;
}

/**
 * The members `nameF32`, `nameRatio` and `nameI64` (names from number-forms.js). The module does
 * the work: `F32` is the `f32` member (each argument rounded with `Math.fround` first).
 * @param {Raw} raw
 * @param {readonly string[]} names
 * @param {Readonly<Record<string, (...args: Arg[]) => unknown>>} single
 * @returns {Record<string, (...args: any[]) => unknown>}
 */
function numberForms(raw, names, single) {
  /** @type {Record<string, (...args: any[]) => unknown>} */
  const out = {};
  for (const [member, name, f32, ratioName, intName, kinds, count, exact] of /** @type {ReadonlyArray<[string, string, string | null, string | null, string | null, string, number, boolean]>} */ (FORMS)) {
    const fn = names.indexOf(name);
    if (f32 !== null) {
      out[f32] = (...args) => {
        if (!args.every((a) => typeof a === 'number' || (a !== null && typeof a === 'object' && typeof a.length === 'number'))) {
          throw new AeroBasicError(STATUS.BAD_CALL, 'bad_call', '', `${f32} takes numbers`);
        }
        const rounded = args.map(function round(a) { return typeof a === 'number' ? Math.fround(a) : Array.from(a, round); });
        return /** @type {(...a: unknown[]) => unknown} */ (single[member])(...rounded);
      };
    }
    for (const [form, run] of /** @type {Array<[string | null, (fn: number) => number]>} */ ([[ratioName, raw.rm_aerobasic_wasm_call_ratio], [intName, raw.rm_aerobasic_wasm_call_i64]])) {
      if (form === null) continue;
      out[form] = (...args) => {
        const list = wholes(form, kinds, form === ratioName, args);
        const at = raw.rm_aerobasic_wasm_args_i64(list.length);
        new BigInt64Array(raw.memory.buffer, at, list.length).set(list);
        const status = run(fn);
        if (status !== STATUS.OK) throw failure(raw, status);
        if (exact) {
          const [num, den] = new BigInt64Array(raw.memory.buffer, raw.rm_aerobasic_wasm_exact_ptr(), raw.rm_aerobasic_wasm_exact_len());
          return Object.freeze({ num, den });
        }
        const values = Array.from(new Float64Array(raw.memory.buffer, raw.rm_aerobasic_wasm_result_ptr(), count));
        const shape = MEMBERS.find((m) => m[0] === member)?.[3] ?? 'value';
        return shaped(values, shape);
      };
    }
  }
  return out;
}

/** The file name of the module in the npm package, next to this file. */
const WASM_FILE = 'aero-basic.wasm';

/**
 * Reads the bytes of the packaged module `aero-basic.wasm` next to this file: in Node with
 * `node:fs/promises` `readFile` and `node:url` `fileURLToPath`, in a browser with `fetch`.
 * @returns {Promise<ArrayBuffer | ArrayBufferView>}
 */
async function packaged() {
  const url = new URL(WASM_FILE, import.meta.url);
  const proc = /** @type {{ versions?: { node?: string } } | undefined} */ (Reflect.get(globalThis, 'process'));
  if (url.protocol === 'file:' && proc?.versions?.node !== undefined) {
    // Variables as specifiers: the type check of this file has no Node declarations.
    const fsName = 'node:fs/promises';
    const urlName = 'node:url';
    const fs = /** @type {{ readFile: (path: string) => Promise<ArrayBufferView> }} */ (await import(fsName));
    const nodeUrl = /** @type {{ fileURLToPath: (url: URL) => string }} */ (await import(urlName));
    return fs.readFile(nodeUrl.fileURLToPath(url));
  }
  const response = await fetch(url);
  if (!response.ok) throw new Error(`cannot load ${url.href}: HTTP ${response.status}`);
  return response.arrayBuffer();
}

/**
 * Instantiates the module (no import) and gives its version, exports, function names and the
 * functions in `f64` and in `f32` (each float argument rounded to `f32` by the module).
 * With no argument, loads the packaged module `aero-basic.wasm` next to this file.
 * @param {ArrayBuffer | ArrayBufferView | WebAssembly.Module} [source] the bytes or the compiled module
 */
export async function load(source) {
  const input = source === undefined ? await packaged() : source;
  const module = input instanceof WebAssembly.Module ? input : await WebAssembly.compile(/** @type {BufferSource} */ (input));
  const instance = await WebAssembly.instantiate(module, {});
  const raw = /** @type {Raw} */ (/** @type {unknown} */ (instance.exports));
  const count = raw.rm_aerobasic_wasm_function_count();
  const functionNames = Object.freeze(Array.from({ length: count }, (_, i) => text(raw, raw.rm_aerobasic_wasm_function_name(i))));
  const f32 = precision(raw, functionNames, raw.rm_aerobasic_wasm_call_f32, raw.rm_aerobasic_wasm_measured_f32);
  const f64 = precision(raw, functionNames, raw.rm_aerobasic_wasm_call, raw.rm_aerobasic_wasm_measured);
  return Object.freeze({
    version: text(raw, raw.rm_aerobasic_wasm_version()),
    exports: instance.exports,
    functionNames,
    f64: Object.freeze({ ...f64, ...numberForms(raw, functionNames, f32) }),
    f32,
  });
}
