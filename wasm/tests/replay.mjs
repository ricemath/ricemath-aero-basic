// Replays the native results of every fixture row (wasm/examples/fixture_results.rs) through the
// WebAssembly module under Node and compares the bits. Node standard library only.
// Usage: node wasm/tests/replay.mjs <module.wasm> <fixture_results.tsv>
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from '../js/aero-basic.js';

const [wasmPath, resultsPath] = process.argv.slice(2);
if (!wasmPath || !resultsPath) {
  console.error('usage: node wasm/tests/replay.mjs <module.wasm> <fixture_results.tsv>');
  process.exit(2);
}

const view = new DataView(new ArrayBuffer(8));
/** @param {string} h 16 hex digits of the bits */
const fromHex = (h) => { view.setBigUint64(0, BigInt(`0x${h}`)); return view.getFloat64(0); };
/** @param {number} v */
const toHex = (v) => { view.setFloat64(0, v); return view.getBigUint64(0).toString(16).padStart(16, '0'); };
/** @param {string} field */
const list = (field) => (field === '-' ? [] : field.split(','));

const module = await WebAssembly.compile(await readFile(wasmPath));
const imports = WebAssembly.Module.imports(module);
if (imports.length !== 0) {
  console.error(`wasm replay: the module has imports: ${imports.map((i) => `${i.module}.${i.name}`).join(', ')}`);
  process.exit(1);
}
const m = await load(module);

const lines = (await readFile(resultsPath, 'utf8')).split('\n').filter((l) => l !== '');
const differences = [];
/** @param {string} text */
const differ = (text) => { differences.push(text); };
let rows = 0;
let end = -1;
const seen = { f64: new Set(), f32: new Set() };
for (const line of lines) {
  const f = line.split('\t');
  if (line.startsWith('END ')) { end = Number(line.slice(4)); continue; }
  if (f[0] !== 'R' || f.length !== 8) { differ(`bad line: ${line}`); continue; }
  const [, type, number, label, args, want, status, field] = f;
  const fn = Number(number);
  const name = m.functionNames[fn];
  rows += 1;
  if (type !== 'f64' && type !== 'f32') { differ(`bad type: ${line}`); continue; }
  seen[type].add(fn);
  let gotStatus = 0;
  let gotField = '-';
  let got = [];
  try {
    got = m[type].call(name, list(args).map(fromHex)).map(toHex);
  } catch (e) {
    if (!(e instanceof AeroBasicError)) throw e;
    gotStatus = e.status;
    gotField = e.input === '' ? '-' : e.input;
  }
  const where = `${type} ${name} ${label}`;
  if (String(gotStatus) !== status || gotField !== field) {
    differ(`${where}: status ${gotStatus} ${gotField}, native ${status} ${field}`);
  } else if (got.join(',') !== list(want).join(',')) {
    differ(`${where}: bits ${got.join(',') || '-'}, native ${want}`);
  }
}
if (end !== rows) differ(`END ${end}, but ${rows} R lines`);
for (const type of /** @type {const} */ (['f64', 'f32'])) {
  for (let fn = 0; fn < m.functionNames.length; fn += 1) {
    if (!seen[type].has(fn)) differ(`${type}: function ${fn} (${m.functionNames[fn]}) has no line`);
  }
}

// Three named members give the bits of `call`.
const bits = (/** @type {readonly number[]} */ v) => v.map(toHex).join(',');
const thin = m.f64.thinNaca4(0.02, 0.4, 0.1);
if (bits([thin.alpha_l0, thin.cl, thin.cm_le, thin.cm_c4]) !== bits(m.f64.call('thin_naca4', [0.02, 0.4, 0.1]))) {
  differ('member thinNaca4 differs from call');
}
const nodes = m.f32.naca4Nodes(0.02, 0.4, 0.12, 1, 8);
if (bits(nodes.flat()) !== bits(m.f32.call('naca4_nodes', [0.02, 0.4, 0.12, 1, 8]))) {
  differ('member naca4Nodes differs from call');
}
const flat = m.f64.call('naca4_nodes', [0.02, 0.4, 0.12, 1, 8]);
const panel = m.f64.hessSmith(0.05, nodes.map((_, i) => [flat[2 * i], flat[2 * i + 1]]));
if (bits([panel.cl_circulation, panel.cl_pressure, panel.cm_origin, ...panel.cp]) !== bits(m.f64.call('hess_smith', [0.05, flat]))) {
  differ('member hessSmith differs from call');
}

// Given unequal station vectors, both named precision members reject them before flattening.
for (const type of /** @type {const} */ (['f64', 'f32'])) {
  for (const [x, u] of [[[0, 1], [1]], [[0, 1, 2], [1]], [[], []]]) {
    try {
      m[type].thwaitesTheta(1e-5, x, u);
      differ(`${type}: thwaitesTheta accepted invalid station vectors`);
    } catch (e) {
      if (!(e instanceof AeroBasicError) || (e.status & 255) !== 1 || e.input !== 'x') {
        differ(`${type}: thwaitesTheta did not report the station error`);
      }
    }
  }
}

if (differences.length > 0) {
  for (const d of differences.slice(0, 20)) console.error(`wasm replay: ${d}`);
  console.error(`wasm replay: ${differences.length} differences`);
  process.exit(1);
}
console.log(`wasm replay: ${rows} fixture rows with equal bits`);
