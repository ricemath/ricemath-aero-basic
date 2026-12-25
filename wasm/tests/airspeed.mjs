// Replays tests/fixtures/airspeed.tsv (read in place) through the WebAssembly module under Node
// with the bound of tests/airspeed.rs (relative 1e-12), and tests invalid inputs. Node standard library only.
// Usage: node wasm/tests/airspeed.mjs <module.wasm>
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from '../js/aero-basic.js';

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) {
  console.error('usage: node wasm/tests/airspeed.mjs <module.wasm>');
  process.exit(2);
}
const m = await load(await readFile(wasmPath));
const text = await readFile(new URL('../../tests/fixtures/airspeed.tsv', import.meta.url), 'utf8');
/** @param {string} name */
const camel = (name) => name.replace(/_([a-z])/g, (_, c) => c.toUpperCase());
const bad = [];
let rows = 0;
for (const line of text.split('\n')) {
  if (line === '' || line.startsWith('#') || line.startsWith('function')) continue;
  const [fn, , argText, valueText] = line.split('\t');
  const a = argText.split(',').map(Number);
  const want = Number(valueText);
  rows += 1;
  /** @type {Record<string, (...x: number[]) => number>} */
  const table = /** @type {any} */ (m.f64);
  const f = table[camel(fn)];
  if (typeof f !== 'function') { bad.push(`unknown function ${fn}`); continue; }
  const got = f(...a);
  if (!(Math.abs(got - want) <= 1e-12 * Math.abs(want) + 1e-300)) bad.push(line);
}
if (rows <= 1000) bad.push(`only ${rows} rows`);
/** @param {() => unknown} call */
const code = (call) => {
  try { call(); } catch (e) { return e instanceof AeroBasicError ? e.code : String(e); }
  return '';
};
const invalid = [
  ['impactPressure', () => m.f64.impactPressure(-1, 101325)],
  ['machFromImpactPressure', () => m.f64.machFromImpactPressure(1e9, 101325)],
  ['sutherlandViscosity', () => m.f64.sutherlandViscosity(-1, 1.716e-5, 273.15, 110.4)],
  ['reynoldsNumber', () => m.f64.reynoldsNumber(1.2, 10, 0, 1.8e-5)],
];
for (const [name, call] of invalid) {
  const c = code(call);
  if (c !== 'invalid_input') bad.push(`${name}: invalid input gave '${c}'`);
}
// Every listed function exists (smoke): knots and feet.
if (Math.abs(m.f64.knotsToMs(1) - 1852 / 3600) > 1e-15) bad.push('knotsToMs');
if (Math.abs(m.f64.feetToM(1) - 0.3048) > 1e-15) bad.push('feetToM');
console.log(`airspeed: ${rows} rows, ${bad.length} differences`);
for (const b of bad.slice(0, 10)) console.log(b);
process.exit(bad.length === 0 ? 0 : 1);
