// Replays tests/data/naca6_thickness.tsv (read in place) through the module and checks one invalid input.
// Usage: node wasm/tests/naca6.mjs <module.wasm>
import { readFile } from 'node:fs/promises';
import assert from 'node:assert/strict';
import { load, AeroBasicError } from '../js/aero-basic.js';

const [wasmPath] = process.argv.slice(2);
const m = await load(await readFile(wasmPath));
const text = await readFile(new URL('../../tests/data/naca6_thickness.tsv', import.meta.url), 'utf8');
let rows = 0;
for (const line of text.split('\n')) {
  if (line === '' || line.startsWith('#') || line.startsWith('function')) continue;
  const f = line.split('\t');
  const [family, t, x] = f[2].split(',').map(Number);
  const want = Number(f[4]);
  const bound = Number(f[5]) * 1e-5;
  const got = m.f64.naca6Thickness(family, t / 100, x / 100).y;
  assert.ok(Math.abs(got - want) <= bound, `${line}: got ${got}`);
  rows += 1;
}
assert.equal(rows, 650);
const x64 = m.f64.naca6ThicknessMax(64);
assert.ok(x64 > 0.3 && x64 < 0.45);
const radius = m.f32.naca6LeadingEdgeRadius(63, 0.09);
assert.ok(radius > 0.001 && radius < 0.02);
const s = m.f64.naca6Surface(64, 0.12, 1, 0.4, 0.3);
assert.ok(s.yu > s.yl && s.xu < s.xl);
for (const call of [() => m.f64.naca6Thickness(67, 0.12, 0.4), () => m.f64.naca6Thickness(64, 0.5, 0.4)]) {
  assert.throws(call, (e) => e instanceof AeroBasicError && e.status === 257);
}
assert.throws(() => m.f64.naca6Thickness(64, 0.5, 0.4), (e) => e instanceof AeroBasicError && e.input === 't');
console.log(`naca6 thickness: ${rows} rows ok`);
