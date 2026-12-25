// Replays tests/fixtures/atmosphere.tsv (read in place) through the WebAssembly module under Node
// with the bounds of tests/atmosphere.rs, and tests one invalid input. Node standard library only.
// Usage: node wasm/tests/atmosphere.mjs <module.wasm>
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from '../js/aero-basic.js';

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) {
  console.error('usage: node wasm/tests/atmosphere.mjs <module.wasm>');
  process.exit(2);
}
const m = await load(await readFile(wasmPath));
const text = await readFile(new URL('../../tests/fixtures/atmosphere.tsv', import.meta.url), 'utf8');
/** @param {number} got @param {number} want @param {number} rel */
const close = (got, want, rel) => Math.abs(got - want) <= rel * Math.max(Math.abs(want), 1e-300);
const bad = [];
let rows = 0;
for (const line of text.split('\n')) {
  if (line === '' || line.startsWith('#') || line.startsWith('function')) continue;
  const [fn, kase, argText, valueText] = line.split('\t');
  const a = argText.split(',').map(Number);
  const want = Number(valueText);
  rows += 1;
  let ok;
  if (fn === 'standard_atmosphere') ok = close(m.f64.standardAtmosphere(a[0])[kase], want, 1e-12);
  else if (fn === 'geopotential_altitude') { const g = m.f64.geopotentialAltitude(a[0], a[1]); ok = close(g, want, 1e-14) || Math.abs(g - want) < 1e-9; }
  else if (fn === 'geometric_altitude') { const g = m.f64.geometricAltitude(a[0], a[1]); ok = close(g, want, 1e-14) || Math.abs(g - want) < 1e-9; }
  else if (fn === 'pressure_altitude') ok = Math.abs(m.f64.pressureAltitude(a[0]) - want) < 1e-7;
  else if (fn === 'density_altitude') ok = Math.abs(m.f64.densityAltitude(a[0]) - want) < 1e-7;
  else if (fn === 'prandtl_glauert') ok = close(m.f64.prandtlGlauert(a[0], a[1]), want, 1e-14);
  else { bad.push(`unknown function ${fn}`); continue; }
  if (!ok) bad.push(line);
}
if (rows <= 100) bad.push(`only ${rows} rows`);
let code = '';
try { m.f64.standardAtmosphere(84852.1); } catch (e) { code = e instanceof AeroBasicError ? e.code : String(e); }
if (code !== 'invalid_input') bad.push(`invalid input gave '${code}'`);
console.log(`atmosphere: ${rows} rows, ${bad.length} differences`);
for (const b of bad.slice(0, 10)) console.log(b);
process.exit(bad.length === 0 ? 0 : 1);
