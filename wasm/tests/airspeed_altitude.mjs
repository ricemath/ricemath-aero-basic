// Tests the seven airspeed functions at a standard altitude through the WebAssembly module under Node:
// each result equals the same function of the airspeed fixture (tests/fixtures/airspeed.tsv, read in place)
// fed with the pressure and temperature of standard_atmosphere, and one invalid input gives invalid_input.
// Node standard library only. Usage: node wasm/tests/airspeed_altitude.mjs <module.wasm>
import { readFile } from 'node:fs/promises';
import { load, AeroBasicError } from '../js/aero-basic.js';

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) {
  console.error('usage: node wasm/tests/airspeed_altitude.mjs <module.wasm>');
  process.exit(2);
}
const m = await load(await readFile(wasmPath));
const text = await readFile(new URL('../../tests/fixtures/airspeed.tsv', import.meta.url), 'utf8');
/** @param {number} got @param {number} want */
const close = (got, want) => Math.abs(got - want) <= 1e-12 * Math.abs(want) + 1e-300;
const bad = [];
let checks = 0;
// The standard air at 11000 m: the same point as the Rust test at_altitude_forms_use_the_atmosphere.
const h = 11000;
const air = m.f64.standardAtmosphere(h);
/** @param {string} name @param {number} got @param {number} want */
const expect = (name, got, want) => {
  checks += 1;
  if (!close(got, want)) bad.push(`${name}: got ${got} want ${want}`);
};
// The reference file gives the fixture rows of the functions with a measured pressure.
const rows = text.split('\n').filter((l) => l !== '' && !l.startsWith('#') && !l.startsWith('function')).map((l) => l.split('\t'));
if (rows.length < 1000) bad.push(`only ${rows.length} rows`);
// A fixture row with the pressure p equals the at-altitude function at the pressure altitude of p
// (the pressure altitude is exact to 1e-7 m, so the bound here is relative 1e-8).
const atAltitude = {
  cas_from_mach: (a, alt) => m.f64.casFromMachAtAltitude(a[0], alt),
  mach_from_cas: (a, alt) => m.f64.machFromCasAtAltitude(a[0], alt),
  eas_from_cas: (a, alt) => m.f64.easFromCasAtAltitude(a[0], alt),
  dynamic_pressure: (a, alt) => m.f64.dynamicPressureAtAltitude(a[0], alt),
};
let replayed = 0;
for (const r of rows) {
  const f = atAltitude[r[0]];
  if (!f) continue;
  const a = r[2].split(',').map(Number);
  if (!(a[1] >= 1000 && a[1] <= 177000)) continue;
  const alt = m.f64.pressureAltitude(a[1]);
  const want = Number(r[3]);
  replayed += 1;
  if (Math.abs(f(a, alt) - want) > 1e-8 * Math.abs(want) + 1e-12) bad.push(r.join(' '));
}
if (replayed < 50) bad.push(`only ${replayed} fixture rows replayed`);
const cas = m.f64.casFromMachAtAltitude(0.8, h);
expect('mach_from_cas_at_altitude round trip', m.f64.machFromCasAtAltitude(cas, h), 0.8);
expect('tas_from_mach_at_altitude', m.f64.tasFromMachAtAltitude(0.8, h), 0.8 * air.a);
const tas = m.f64.tasFromCasAtAltitude(cas, h);
expect('tas_from_cas_at_altitude', tas, 0.8 * air.a);
expect('cas_from_tas_at_altitude', m.f64.casFromTasAtAltitude(tas, h), cas);
expect('eas_from_cas_at_altitude', m.f64.easFromCasAtAltitude(cas, h), 0.8 * air.a * Math.sqrt(air.rho / (101325 / ((8.31432 / 0.0289644) * 288.15))));
expect('dynamic_pressure_at_altitude', m.f64.dynamicPressureAtAltitude(0.8, h), 0.7 * air.P * 0.64);
for (const call of [() => m.f64.casFromMachAtAltitude(0.8, 90000), () => m.f64.machFromCasAtAltitude(-1, 0), () => m.f64.casFromTasAtAltitude(Number.NaN, 0)]) {
  let code = '';
  try { call(); } catch (e) { code = e instanceof AeroBasicError ? e.code : String(e); }
  if (code !== 'invalid_input') bad.push(`invalid input gave '${code}'`);
}
console.log(`airspeed at altitude: ${checks} checks, ${bad.length} differences`);
for (const b of bad.slice(0, 10)) console.log(b);
process.exit(bad.length === 0 ? 0 : 1);
