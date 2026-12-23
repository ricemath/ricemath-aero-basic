// @ts-check
/**
 * JavaScript wrapper of the WebAssembly module of `ricemath-aero-basic` (see docs/wasm.md).
 * The wrapper computes nothing: it finds each function number by its name, copies the
 * arguments into the module memory, calls the module and gives the result list a shape.
 * ES module for Node 22 and browsers. `load()` with no argument reads the packaged module
 * `aero-basic.wasm` next to this file (Node: `node:fs/promises`; browser: `fetch`).
 * @module
 */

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

/**
 * The functions of one precision: `call(name, args)` and one member per row of the member table.
 * @param {Raw} raw
 * @param {readonly string[]} names
 * @param {(fn: number) => number} run
 * @returns {Readonly<Record<string, (...args: Arg[]) => unknown>>}
 */
function precision(raw, names, run) {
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
  return Object.freeze({
    version: text(raw, raw.rm_aerobasic_wasm_version()),
    exports: instance.exports,
    functionNames,
    f64: precision(raw, functionNames, raw.rm_aerobasic_wasm_call),
    f32: precision(raw, functionNames, raw.rm_aerobasic_wasm_call_f32),
  });
}
